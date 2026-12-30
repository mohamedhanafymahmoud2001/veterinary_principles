part of 'lab_provider.dart';

extension AnalyzerConnection on LabProvider {
  bool analyzerActive(String id) => _connections.containsKey(id);
  bool analyzerOpening(String id) => _opening.contains(id);
  int? listeningPort(String id) => _connections[id]?.port;

  Future<void> disconnectAnalyzer(String id) async {
    _opening.remove(id);
    final link = _connections.remove(id);
    if (link == null) return;
    final device = _devices.where((d) => d.id == id).firstOrNull;
    if (device != null) device.status = DeviceStatus.disconnected;
    _signalAnalyzer();
    await link.close();
  }

  Future<void> connectAnalyzer(String id) async {
    if (!socketsAvailable)
      throw Exception('استخدم نسخة سطح المكتب أو الهاتف لاتصال TCP');
    if (analyzerActive(id) || analyzerOpening(id)) return;
    final device = _devices.firstWhere((d) => d.id == id);
    if (![
      ConnectionProtocol.hl7,
      ConnectionProtocol.astm,
    ].contains(device.protocol)) {
      throw Exception(
        'حدد HL7 أو ASTM. يتطلب المنفذ التسلسلي محول Serial إلى TCP',
      );
    }
    final parts = device.address.trim().split(':');
    final port = int.tryParse(parts.last);
    if (parts.length != 2 ||
        port == null ||
        port < 1 ||
        port > 65535 ||
        !LocalSocket.validAddress(parts.first)) {
      throw Exception('أدخل عنوان الجهاز المحلي والمنفذ بصيغة IP:Port');
    }
    final listen = device.listenOn != null;
    _opening.add(id);
    _signalAnalyzer();
    try {
      final link = await LocalSocket.open(
        device.listenOn ?? parts.first,
        port,
        listen: listen,
        peer: parts.first,
        onState: (connected) {
          if (_disposedLab) return;
          final current = _devices.where((d) => d.id == id).firstOrNull;
          if (current != null)
            current.status = connected
                ? DeviceStatus.connected
                : (listen ? DeviceStatus.syncing : DeviceStatus.disconnected);
          _signalAnalyzer();
        },
        onDone: () {
          _opening.remove(id);
          _connections.remove(id);
          if (!_disposedLab) {
            final current = _devices.where((d) => d.id == id).firstOrNull;
            if (current != null) current.status = DeviceStatus.disconnected;
            _signalAnalyzer();
          }
        },
        onStream: (stream, send) async {
          final wire = AnalyzerWire(device.protocol, (message) async {
            try {
              await importAnalyzerMessage(id, message);
            } catch (e) {
              if (!_disposedLab) {
                _appendLog(
                  '[LIS] ${device.name} • رُفضت الرسالة: ${e is FormatException ? e.message : "تعذر حفظ القراءة"}',
                );
                _signalAnalyzer();
              }
              rethrow;
            }
          });
          await for (final bytes in stream) {
            await wire.feed(bytes, send);
          }
        },
      );
      if (_disposedLab || !_opening.contains(id)) {
        await link.close();
        return;
      }
      _connections[id] = link;
      if (listen) device.status = DeviceStatus.syncing;
      _appendLog(
        '[LIS] ${device.name} • ${listen ? "بانتظار اتصال الجهاز" : "اتصال TCP قائم"}',
      );
    } finally {
      _opening.remove(id);
      if (!_disposedLab) _signalAnalyzer();
    }
  }

  Future<bool> importAnalyzerMessage(String id, String raw) async {
    final digest = (await Sha256().hash(utf8.encode(raw.trim()))).bytes;
    if (_disposedLab) throw StateError('المختبر مغلق');
    final device = _devices.firstWhere((d) => d.id == id);
    final reading = AnalyzerReading.parse(raw, device.protocol);
    final orders = _orders
        .where((o) => o.barcode.trim() == reading.barcode)
        .toList();
    if (orders.length != 1)
      throw const FormatException('الباركود لا يطابق عينة واحدة');
    final order = orders.single;
    final details = order.intakeDetails;
    final fingerprint = base64Url.encode(digest);
    final history = Map<String, dynamic>.from(
      details['analyzerMessages'] as Map? ?? {},
    );
    final key =
        '$id:${reading.messageId.isEmpty ? fingerprint : reading.messageId}';
    if (history.containsKey(key)) {
      if (history[key] != fingerprint)
        throw const FormatException('رسالتان مختلفتان بنفس المعرف');
      saveWorkspace();
      await AppStorageService.instance.verifySaved('lab');
      return false;
    }
    // A training preview can be superseded, never a measured or structured report.
    final waitingForReading = order.status == SampleStatus.pendingDevice ||
        (order.status == SampleStatus.pendingApproval && order.simulatedResults);
    if (!order.readyForAnalysis ||
        !waitingForReading ||
        (order.results.isNotEmpty && !order.simulatedResults) ||
        (order.structuredData?.isNotEmpty ?? false) ||
        (_veterinary?.findInvoiceById(order.invoiceId)?['paymentStatus'] ??
                _invoiceMetadata[order.invoiceId]?.paymentStatus) ==
            'ملغاة') {
      throw const FormatException('العينة غير متاحة لاستقبال قراءة جديدة');
    }
    final assigned = _devices
        .where((d) => d.name == order.deviceName)
        .firstOrNull;
    if (assigned != null && assigned.id != id)
      throw const FormatException('العينة مرتبطة بجهاز آخر');
    final supported = device.supportedParameters
        .map((s) => s.trim().toUpperCase())
        .where((s) => s.isNotEmpty && s != 'AUTOMAPPED')
        .toSet();
    if (supported.isNotEmpty &&
        reading.results.any((r) => !supported.contains(r.code.toUpperCase()))) {
      throw const FormatException('الرسالة تحتوي رمز فحص غير معرّف للجهاز');
    }
    final now = DateTime.now();
    history[key] = fingerprint;
    order.intakeDetails = {
      ...details,
      'analyzerMessages': history,
      'analyzerId': id,
      'readingReceivedAt': now.toIso8601String(),
      'protocol': device.protocol.name,
    };
    order.deviceName = device.name;
    order.results = reading.results;
    order.simulatedResults = false;
    order.status = SampleStatus.pendingApproval;
    device.lastSync = now;
    _appendAudit(
      action: 'RECEIVE',
      entityType: 'AnalyzerReading',
      entityId: order.id,
      newValues: {
        'barcode': order.barcode,
        'messageId': reading.messageId,
        'parameters': reading.results.map((r) => r.code).toList(),
      },
      userName: device.name,
      deviceInfo: id,
    );
    _appendLog(
      '[${device.protocol.name.toUpperCase()}] ${order.barcode} • ${device.name} • ${reading.results.length} قراءة بانتظار المراجعة',
    );
    _saveAnalyzer();
    await AppStorageService.instance.verifySaved('lab');
    return true;
  }
}
