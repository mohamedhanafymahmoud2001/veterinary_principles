import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:veterinary_principles/models/lab_models.dart';
import 'package:veterinary_principles/prov/lab_provider.dart';
import 'package:veterinary_principles/prov/veterinary_provider.dart';
import 'package:veterinary_principles/prov/accounting_provider.dart';
import 'package:veterinary_principles/prov/analytic_provider.dart';
import 'package:veterinary_principles/prov/currency_provider.dart';
import 'package:veterinary_principles/prov/financial_provider.dart';
import 'package:veterinary_principles/prov/website_settings_provider.dart';
import 'package:veterinary_principles/services/analyzer_protocol.dart';
import 'package:veterinary_principles/services/lan_workspace.dart';
import 'package:veterinary_principles/services/app_storage_service.dart';

const hostIp = '127.0.0.1';
const hl7 =
    'MSH|^~\\&|CBC|VET|LIS|TEST|20260811083000||ORU^R01|R123|P|2.5\r'
    'OBR|1|ACCESSION|SAMPLE-99|CBC\rOBX|1|NM|WBC^Leukocytes||8.75|10^9/L|4-12|N|||F\r';
const astm =
    'H|\\^&|||Vet\rP|1\rO|1|SAMPLE-99||^^^CHEM\rR|1|^^^ALT|27|U/L|10-70|N||F\rL|1|N\r';

class Peer {
  final data = {for (final key in LanWorkspace.keys) key: '{}'};
  final changes = StreamController<Set<String>>.broadcast(sync: true);
  late final session = LanWorkspace(
    prepare: () async {},
    settle: () async {},
    changes: changes.stream,
    read: (keys) => {for (final k in keys) k: data[k]!},
    apply: (update, backup) async {
      data.addAll(update);
    },
  );
  void edit(String k, int v) {
    data[k] = jsonEncode({'value': v});
    changes.add({k});
  }

  Future<void> dispose() async {
    await session.stop();
    session.dispose();
    await changes.close();
  }
}

void main() {
  test(
    'LAN handshake, bidirectional changes and concurrent edits on actual TCP',
    () async {
      final a = Peer(), b = Peer(), bad = Peer();
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      addTearDown(bad.dispose);
      a.edit('clinic', 1);
      await a.session.host(hostIp, 0);
      final port = a.session.port;
      await expectLater(
        bad.session.join(hostIp, port, base64Url.encode(List.filled(32, 0))),
        throwsException,
      );
      expect(bad.data['clinic'], '{}');
      await b.session.join(hostIp, port, a.session.pairingKey);
      expect(b.data, a.data);
      b.edit('clinic', 2);
      b.edit('lab', 2);
      a.edit('currency', 3);
      await b.session.syncNow();
      expect(a.data, b.data);
      expect(a.data['lab'], '{"value":2}');
      expect(b.data['currency'], '{"value":3}');
      a.edit('accounting', 4);
      b.edit('accounting', 5);
      b.edit('lab', 5);
      await b.session.syncNow();
      expect(b.session.mode, WorkspaceMode.conflict);
      expect(a.data['accounting'], '{"value":4}');
      expect(b.data['accounting'], '{"value":5}');
      expect(a.data['lab'], '{"value":2}');
      expect(b.session.hasPending, isTrue);
    },
  );

  test(
    'real socket MLLP split frame, durable read, replay and negative ACK',
    () async {
      final directory = await Directory.systemTemp.createTemp('vet-inbound');
      final storage = AppStorageService.instance;
      await storage.initForTest(directory.path);
      final lab = LabProvider();
      final server = await ServerSocket.bind(hostIp, 0);
      final port = server.port;
      await server.close();
      lab.addDevice(
        LabDevice(
          id: 'CBC-IN',
          name: 'LabTest CBC',
          type: LabDeviceType.cpc,
          protocol: ConnectionProtocol.hl7,
          address: '$hostIp:$port',
          listenOn: hostIp,
          supportedParameters: ['WBC'],
        ),
      );
      final order = LabSampleOrder(
        id: 'S1',
        barcode: 'SAMPLE-99',
        invoiceId: 'I1',
        patientName: 'test',
        speciesOrType: 'test',
        doctorName: 'test',
        testCategory: 'CBC',
        deviceName: 'LabTest CBC',
        orderDate: DateTime.now(),
        results: [],
      );
      lab.addOrder(order);
      addTearDown(() async {
        await lab.disconnectAnalyzer('CBC-IN');
        lab.dispose();
        await storage.close();
        await directory.delete(recursive: true);
      });
      await lab.connectAnalyzer('CBC-IN');
      final socket = await Socket.connect(hostIp, port);
      addTearDown(socket.destroy);
      final replies = StreamIterator(
        socket
            .cast<List<int>>()
            .transform(utf8.decoder)
            .transform(const LineSplitter()),
      );
      Future<String> transmit(String text) async {
        socket.add([11, ...utf8.encode(text.substring(0, 12))]);
        await socket.flush();
        socket.add([...utf8.encode(text.substring(12)), 28, 13]);
        await socket.flush();
        while (await replies.moveNext().timeout(const Duration(seconds: 5))) {
          if (replies.current.startsWith('MSA|')) return replies.current;
        }
        throw StateError('missing ACK');
      }

      expect(
        await transmit(hl7.replaceAll('SAMPLE-99', 'UNKNOWN')),
        contains('MSA|AE|R123'),
      );
      expect(order.results, isEmpty);
      expect(lab.simulateDeviceBatchForInvoice(order.invoiceId), 1);
      expect(order.simulatedResults, isTrue);
      expect(order.hasReportableResults, isFalse);
      expect(await transmit(hl7.replaceFirst('WBC', 'UNKNOWN')), contains('MSA|AE|R123'));
      expect(order.simulatedResults, isTrue);
      expect(await transmit(hl7), contains('MSA|AA|R123'));
      expect(order.simulatedResults, isFalse);
      expect(order.hasReportableResults, isTrue);
      expect(await transmit(hl7.replaceFirst('R123', 'R124')), contains('MSA|AE|R124'));
      expect(order.status, SampleStatus.pendingApproval);
      expect(order.results.single.value, 8.75);
      expect(order.results.single.maxRef, 12);
      expect(await transmit(hl7), contains('MSA|AA|R123'));
      expect(
        await transmit(hl7.replaceFirst('8.75', '15.25')),
        contains('MSA|AE|R123'),
      );
      expect(order.results.single.value, 8.75);
      final restored = LabProvider();
      addTearDown(restored.dispose);
      expect(restored.getOrder('S1').results.single.value, 8.75);
      expect(restored.getOrder('S1').simulatedResults, isFalse);
      expect(
        restored.devices.firstWhere((d) => d.id == 'CBC-IN').status,
        DeviceStatus.disconnected,
      );
      expect(await restored.importAnalyzerMessage('CBC-IN', hl7), isFalse);
    },
  );

  test(
    'ASTM accepts ordered frames, rejects damaged frames and deduplicates repeats',
    () async {
      final messages = <String>[];
      final acks = <int>[];
      final wire = AnalyzerWire(ConnectionProtocol.astm, (m) async {
        messages.add(m);
      });
      List<int> frame(String text, int n, int end) {
        final bytes = [48 + n, ...utf8.encode(text), end];
        final hex = (bytes.fold<int>(0, (sum, v) => sum + v) & 255)
            .toRadixString(16)
            .padLeft(2, '0');
        return [2, ...bytes, ...ascii.encode(hex), 13, 10];
      }

      final bytes = frame(astm.substring(0, 17), 1, 23);
      final damaged = bytes.toList()..[4] = 95;
      final last = frame(astm.substring(17), 2, 3);
      await wire.feed([
        5,
        ...damaged,
        ...bytes,
        ...bytes,
        ...last,
        ...last,
        4,
      ], acks.addAll);
      expect(acks, [6, 21, 6, 6, 6, 6]);
      final reading = AnalyzerReading.parse(
        messages.single,
        ConnectionProtocol.astm,
      );
      expect(reading.barcode, 'SAMPLE-99');
      expect(reading.results.single.code, 'ALT');
      expect(reading.results.single.value, 27);
      for (final raw in [
        hl7.replaceFirst('|||F', '|||P'),
        hl7.replaceFirst('8.75', 'NaN'),
        '${hl7}OBR|2||other\r',
        hl7.replaceFirst('|P|2.5', '|T|2.5'),
      ]) {
        expect(
          () => AnalyzerReading.parse(raw, ConnectionProtocol.hl7),
          throwsFormatException,
        );
      }
    },
  );

  test(
    'Hive import reloads live provider and stores a reversible pre-join copy',
    () async {
      final directory = await Directory.systemTemp.createTemp('vet-sharing');
      final storage = AppStorageService.instance;
      await storage.initForTest(directory.path);
      final vet = VeterinaryProvider();
      addTearDown(() async {
        vet.dispose();
        await storage.close();
        await directory.delete(recursive: true);
      });
      final lab = LabProvider(veterinary: vet);
      final accounting = AccountingProvider();
      final analytics = AnalyticProvider();
      final currency = CurrencyProvider();
      final financial = FinancialProvider();
      final website = WebsiteSettingsProvider();
      lab.saveWorkspace();
      accounting.saveWorkspace();
      analytics.saveWorkspace();
      currency.saveWorkspace();
      financial.saveWorkspace();
      website.saveWorkspace();
      vet.saveWorkspace();
      await storage.flushNow();
      final initial = storage.snapshot(LanWorkspace.keys);
      expect(initial.length, 7);
      await storage.applyWorkspace(initial, (_) {
        lab.reloadWorkspace();
        vet.reloadWorkspace();
        accounting.reloadWorkspace();
        analytics.reloadWorkspace();
        currency.reloadWorkspace();
        financial.reloadWorkspace();
        website.reloadWorkspace();
      });
      expect(lab.devices, isNotEmpty);
      expect(accounting.getAccountByCode('430'), isNotNull);
      expect(vet.invoicesList, isNotEmpty);
      expect(financial.hrEmployees, isNotEmpty);
      final original = vet.reservationsVisitsList.length;
      final data = storage.readMap('clinic')!..['reservationsVisitsList'] = [];
      await storage.applyWorkspace(
        {'clinic': jsonEncode(data)},
        (_) => vet.reloadWorkspace(),
        backupFirst: true,
      );
      expect(vet.reservationsVisitsList, isEmpty);
      expect(storage.backup.containsKey('auth'), isFalse);
      await storage.applyWorkspace(
        storage.backup,
        (_) => vet.reloadWorkspace(),
      );
      expect(vet.reservationsVisitsList.length, original);
      expect(
        () => storage.applyWorkspace({'auth': '{}'}, (_) {}),
        throwsStateError,
      );
    },
  );
}
