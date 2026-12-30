import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../models/lab_models.dart';
import '../../../prov/lab_provider.dart';
import '../../../services/lab_export_service.dart';

import '../erp_shared_widgets.dart';

/// HL7/ASTM Message Viewer & Parser Screen
/// Displays live device communication logs with real segment/field parsing capabilities
class LabHL7ASTMViewerScreen extends StatefulWidget {
  const LabHL7ASTMViewerScreen({super.key});

  @override
  State<LabHL7ASTMViewerScreen> createState() => _LabHL7ASTMViewerScreenState();
}

class _LabHL7ASTMViewerScreenState extends State<LabHL7ASTMViewerScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedDeviceId = 'ALL';
  String _searchQuery = '';
  bool _showRawOnly = false;
  bool _autoScroll = true;
  int _lastLogCount = 0;
  final ScrollController _scrollController = ScrollController();

  void _addSystemLog(LabProvider provider) {
    final count=provider.devices.where((d)=>d.status==DeviceStatus.connected).length;
    provider.addLog('[SYSTEM] الاتصالات الفعلية $count من ${provider.devices.length}');
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToNewestIfNeeded(int currentCount) {
    if (_autoScroll && currentCount != _lastLogCount) {
      _lastLogCount = currentCount;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            0.0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        }
      });
    } else {
      _lastLogCount = currentCount;
    }
  }

  Future<void> _exportLogs(List<String> filteredLogs) async {
    try {
      final nowStr = DateTime.now().toIso8601String().split('T').first;
      final path = await LabExportService.exportOfficialDocumentHtml(
        filePrefix: 'lis_hl7_astm_logs_$nowStr',
        docTitle: 'سجل رسائل بوابة HL7/ASTM',
        bannerTitle: 'سجل رسائل بوابة أجهزة المختبر (HL7 / ASTM Console Log)',
        docNumber: 'LIS-LOG-$nowStr',
        rightColumnPairs: [
          MapEntry('تصفية الجهاز', _selectedDeviceId),
          MapEntry('عدد الرسائل', '${filteredLogs.length}'),
        ],
        leftColumnPairs: [
          MapEntry('البحث', _searchQuery.isEmpty ? 'الكل' : _searchQuery),
          MapEntry('التاريخ', nowStr),
        ],
        sections: [
          OfficialDocumentSection(
            title: 'سجل الرسائل (الأحدث أولاً)',
            headers: const ['#', 'البروتوكول', 'الرسالة الخام'],
            rows: List.generate(filteredLogs.length, (i) {
              final line = filteredLogs[i];
              final proto = _isHl7Log(line)
                  ? 'HL7'
                  : (_isAstmLog(line) ? 'ASTM' : 'SYSTEM');
              return ['${i + 1}', proto, line];
            }),
          ),
        ],
        directorLabel: 'مسؤول بوابة ربط الأجهزة (LIS)',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم تصدير سجل الرسائل: $path'), backgroundColor: const Color(0xFF0F6224)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تصدير السجل: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LabProvider>(
      builder: (context, provider, child) {
        final devices = provider.devices;
        final allLogs = provider.consoleLogs;

        // Filter logs by device and search (consoleLogs is newest-first at index 0)
        final filteredLogs = _filterLogs(allLogs, devices, _selectedDeviceId, _searchQuery);
        _scrollToNewestIfNeeded(filteredLogs.length);

        return Scaffold(
          backgroundColor: AppColors.inputBackground,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: const Text(
              'عارض رسائل HL7/ASTM - بوابة الأجهزة',
              overflow: TextOverflow.ellipsis,
            ),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              tabs: const [
                Tab(text: 'السجل المباشر', icon: Icon(Icons.terminal, size: 18)),
                Tab(text: 'رسائل HL7', icon: Icon(Icons.code, size: 18)),
                Tab(text: 'رسائل ASTM', icon: Icon(Icons.bluetooth, size: 18)),
              ],
            ),
            actions: [
              // Export filtered logs
              IconButton(
                icon: const Icon(Icons.download_outlined),
                onPressed: filteredLogs.isEmpty ? null : () => _exportLogs(filteredLogs),
                tooltip: 'تصدير السجل',
              ),
              // Device filter
              PopupMenuButton<String>(
                initialValue: _selectedDeviceId,
                tooltip: 'تصفية حسب الجهاز',
                icon: const Icon(Icons.filter_list),
                onSelected: (value) => setState(() => _selectedDeviceId = value),
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'ALL', child: Text('جميع الأجهزة')),
                  ...devices.map((d) => PopupMenuItem(
                    value: d.id,
                    child: Row(
                      children: [
                        Icon(_getDeviceTypeIcon(d.type), size: 16, color: _getDeviceTypeColor(d.type)),
                        const SizedBox(width: 8),
                        Flexible(child: Text(d.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                  )),
                ],
              ),
              // Search
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () => _showSearchDialog(context),
                tooltip: 'بحث في السجلات',
              ),
              // Settings
              PopupMenuButton<String>(
                icon: const Icon(Icons.settings),
                onSelected: (value) {
                  setState(() {
                    switch (value) {
                    case 'raw': _showRawOnly = !_showRawOnly; break;
                    case 'auto': _autoScroll = !_autoScroll; break;
                    case 'add_log': _addSystemLog(provider); break;
                    case 'clear': provider.clearLogs(); break;
                  }
                });
              },
              itemBuilder: (context) => [
                CheckedPopupMenuItem(
                  value: 'raw',
                  checked: _showRawOnly,
                  child: const Text('إظهار الخام فقط'),
                ),
                CheckedPopupMenuItem(
                  value: 'auto',
                  checked: _autoScroll,
                  child: const Text('التمرير التلقائي'),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(value: 'add_log', child: Text('إضافة إدخال نظام')),
                const PopupMenuItem(value: 'clear', child: Text('مسح السجل')),
              ],
              ),
            ],
          ),
          body: Column(
            children: [
              // Status bar
              _buildStatusBar(provider, devices),
              // Active filter indicator bar
              if (_selectedDeviceId != 'ALL' || _searchQuery.isNotEmpty || _showRawOnly)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  color: Colors.white,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (_selectedDeviceId != 'ALL')
                        InputChip(
                          label: Text('جهاز: $_selectedDeviceId', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                          onDeleted: () => setState(() => _selectedDeviceId = 'ALL'),
                        ),
                      if (_searchQuery.isNotEmpty)
                        InputChip(
                          label: Text('بحث: $_searchQuery', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                          onDeleted: () => setState(() => _searchQuery = ''),
                        ),
                      if (_showRawOnly)
                        InputChip(
                          label: const Text('عرض الخام فقط', style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                          onDeleted: () => setState(() => _showRawOnly = false),
                        ),
                    ],
                  ),
                ),
              // Main content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildLiveLogTab(filteredLogs),
                    _buildHL7MessagesTab(filteredLogs),
                    _buildASTMMessagesTab(filteredLogs),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  
  Widget _buildStatusBar(LabProvider provider, List<LabDevice> devices) {
    final connectedCount = devices.where((d) => d.status == DeviceStatus.connected).length;
    final totalMessages = provider.consoleLogs.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppColors.primary.withValues(alpha: 0.1),
      child: Wrap(
        spacing: 14,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ...devices.map((device) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: device.status == DeviceStatus.connected
                          ? Colors.green
                          : device.status == DeviceStatus.syncing
                              ? Colors.orange
                              : Colors.red,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      device.name.split('(').first.trim(),
                      style: const TextStyle(fontSize: 11, fontFamily: 'TajawalM'),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              )),
          Text(
            'الأجهزة المتصلة: $connectedCount/${devices.length}  |  إجمالي الرسائل: $totalMessages',
            style: TextStyle(fontSize: 11, color: AppColors.textGray, fontFamily: 'TajawalM'),
          ),
          if (_autoScroll)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.keyboard_arrow_down, size: 14, color: Colors.green),
                  const SizedBox(width: 4),
                  const Text('تلقائي', style: TextStyle(fontSize: 10, color: Colors.green, fontFamily: 'TajawalM')),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static bool _isHl7Log(String log) =>
      log.contains('[HL7]') || log.contains('MSH|') || log.contains('PID|') || log.contains('OBR|') || log.contains('OBX|') || log.contains('ORU^');

  static bool _isAstmLog(String log) {
    if (log.contains('ASTM') || log.contains('|^^^') || log.contains('Record Type')) return true;
    return RegExp(r'(?:^|[\r\n\s])[HPORLCQ]\|').hasMatch(log);
  }

  Widget _buildLiveLogTab(List<String> logs) {
    if (logs.isEmpty) {
      return _buildEmptyState('لا توجد سجلات متاحة', Icons.terminal);
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: logs.length,
      itemBuilder: (context, index) {
        return _buildLogEntry(logs[index]);
      },
    );
  }

  Widget _buildHL7MessagesTab(List<String> logs) {
    final hl7Logs = logs.where(_isHl7Log).toList();

    if (hl7Logs.isEmpty) {
      return _buildEmptyState('لا توجد رسائل HL7 في السجل الحالي', Icons.code);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: hl7Logs.length,
      itemBuilder: (context, index) {
        return _buildHL7MessageCard(hl7Logs[index]);
      },
    );
  }

  Widget _buildASTMMessagesTab(List<String> logs) {
    final astmLogs = logs.where(_isAstmLog).toList();

    if (astmLogs.isEmpty) {
      return _buildEmptyState('لا توجد رسائل ASTM في السجل الحالي', Icons.bluetooth);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: astmLogs.length,
      itemBuilder: (context, index) {
        return _buildASTMMessageCard(astmLogs[index]);
      },
    );
  }

  Widget _buildLogEntry(String log) {
    if (_showRawOnly) {
      return Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(6),
        ),
        child: SelectableText(
          log,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5, color: Colors.greenAccent, height: 1.4),
        ),
      );
    }
    final isHL7 = _isHl7Log(log);
    final isASTM = _isAstmLog(log);
    final isError = log.contains('ERROR') || log.contains('خطأ');
    final isWarning = log.contains('WARNING') || log.contains('تحذير');
    final isSystem = log.contains('SYSTEM') || log.contains('LIS-Bridge') || log.contains('Router');

    Color borderColor = AppColors.primary;
    if (isError) {
      borderColor = Colors.red;
    } else if (isWarning) {
      borderColor = Colors.orange;
    } else if (isHL7) {
      borderColor = Colors.blue;
    } else if (isASTM) {
      borderColor = Colors.purple;
    } else if (isSystem) {
      borderColor = Colors.green;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: borderColor, width: 4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SelectableText(
        log,
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 12,
          height: 1.4,
          color: Color(0xFF2E0000),
        ),
      ),
    );
  }

  Widget _buildHL7MessageCard(String log) {
    if (_showRawOnly) {
      return _buildLogEntry(log);
    }
    final parsed = _parseHL7Preview(log);
    final observations = (parsed['observations'] as List<String>?) ?? const [];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.code, color: Colors.blue, size: 20),
        ),
        title: Text(
          parsed['type'] ?? 'رسالة HL7',
          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14),
        ),
        subtitle: Text(
          parsed['summary'] ?? log.substring(0, log.length.clamp(0, 80)),
          style: const TextStyle(fontSize: 11, color: AppColors.textGray),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ((parsed['patient'] ?? '').toString().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('المريض (PID): ${parsed['patient']}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12)),
                  ),
                // Parsed segments
                if (parsed['segments'] != null) ...[
                  const Text('الأجزاء المفككة (Segments):', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...((parsed['segments'] as List<String>).map((seg) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: SelectableText(
                      seg,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                    ),
                  ))),
                  const SizedBox(height: 8),
                ],
                if (observations.isNotEmpty) ...[
                  const Text('المعامل المستخرجة (OBX Observations):', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  ...observations.map((ob) => Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text('• $ob', style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5, color: Color(0xFF0F6224))),
                  )),
                  const SizedBox(height: 10),
                ],
                // Raw message
                const Text('الرسالة الخام:', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SelectableText(
                    log,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.greenAccent),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildASTMMessageCard(String log) {
    if (_showRawOnly) {
      return _buildLogEntry(log);
    }
    final parsed = _parseASTMPreview(log);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.purple.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.bluetooth, color: Colors.purple, size: 20),
        ),
        title: Text(
          parsed['type'] ?? 'رسالة ASTM',
          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14),
        ),
        subtitle: Text(
          parsed['summary'] ?? log.substring(0, log.length.clamp(0, 80)),
          style: const TextStyle(fontSize: 11, color: AppColors.textGray),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (parsed['records'] != null) ...[
                  const Text('السجلات المفككة (Records):', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...((parsed['records'] as List<String>).map((rec) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: SelectableText(
                      rec,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                    ),
                  ))),
                  const SizedBox(height: 12),
                ],
                const Text('الرسالة الخام:', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SelectableText(
                    log,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.purpleAccent),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppColors.textLightGray),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(fontSize: 16, color: AppColors.textGray, fontFamily: 'TajawalM'),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _parseHL7Preview(String log) {
    final rawLines = log
        .split(RegExp(r'[\r\n]+|(?=(?:MSH|PID|PV1|ORC|OBR|OBX|NTE)\|)'))
        .map((e) => e.trim())
        .where((e) => e.contains('|'))
        .toList();

    final segments = <String>[];
    final observations = <String>[];
    String patientInfo = '';
    String msgType = _getHL7MessageType(log);

    for (final seg in rawLines) {
      final fields = seg.split('|');
      final tag = fields.first.toUpperCase();
      if (tag.contains('MSH') && fields.length > 8) {
        final msh9 = fields.length > 8 ? fields[8] : '';
        if (msh9.isNotEmpty) msgType = '$msgType ($msh9)';
        segments.add('MSH | Sender: ${fields.length > 2 ? fields[2] : '-'} | Type: $msh9');
      } else if (tag.endsWith('PID')) {
        final id = fields.length > 3 ? fields[3] : '';
        final name = fields.length > 5 ? fields[5].replaceAll('^', ' ') : '';
        patientInfo = [name, id].where((s) => s.trim().isNotEmpty).join(' • ');
        segments.add('PID | ID: $id | Patient: $name');
      } else if (tag.endsWith('OBR')) {
        final orderNo = fields.length > 2 ? fields[2] : '';
        final panel = fields.length > 4 ? fields[4].replaceAll('^', ' ') : '';
        segments.add('OBR | Order: $orderNo | Assay: $panel');
      } else if (tag.endsWith('OBX')) {
        final valType = fields.length > 2 ? fields[2] : '';
        final testName = fields.length > 3 ? fields[3].replaceAll('^', ' ') : '-';
        final val = fields.length > 5 ? fields[5] : '-';
        final unit = fields.length > 6 ? fields[6] : '';
        final flag = fields.length > 8 ? fields[8] : '';
        final obLine = '$testName: $val $unit${flag.isNotEmpty ? ' [$flag]' : ''} ($valType)'.trim();
        observations.add(obLine);
        segments.add('OBX | $obLine');
      } else if (tag.endsWith('NTE')) {
        final note = fields.length > 3 ? fields[3] : fields.last;
        segments.add('NTE | $note');
      } else {
        segments.add(seg);
      }
    }

    return {
      'type': msgType,
      'patient': patientInfo,
      'summary': '${segments.length} أجزاء • ${observations.length} نتائج (${patientInfo.isNotEmpty ? patientInfo : msgType})',
      'segments': segments,
      'observations': observations,
    };
  }

  String _getHL7MessageType(String log) {
    if (log.contains('ORU^R01')) return 'ORU^R01 - Observation Result (نتائج الفحص)';
    if (log.contains('ORM^O01')) return 'ORM^O01 - Order Message (طلب فحص)';
    if (log.contains('ACK')) return 'ACK - Acknowledgment (تأكيد الاستلام)';
    if (log.contains('ADT')) return 'ADT - Patient Administration';
    return 'HL7 Message';
  }

  Map<String, dynamic> _parseASTMPreview(String log) {
    final lines = log
        .split(RegExp(r'[\r\n]+'))
        .map((e) => e.trim())
        .where((e) => e.contains('|'))
        .toList();
    final records = <String>[];

    for (final rawLine in lines) {
      // إزالة بادئة الوقت/الجهاز وبادئة ASTM مثل [12:00:00] [VetScan] Received ASTM: قبل قراءة سجل ASTM
      final cleaned = rawLine
          .replaceFirst(RegExp(r'^(?:\[[^\]]*\]\s*)+'), '')
          .replaceFirst(RegExp(r'^(?:->|<-|RX:?|TX:?)\s*', caseSensitive: false), '')
          .replaceFirst(RegExp(r'^(?:Received\s+|Sent\s+)?ASTM:?\s*', caseSensitive: false), '')
          .trim();
      final fields = cleaned.split('|');
      // دعم أرقام الإطار في ASTM مثل 1H| أو 2P| أو 3O| أو 4R|
      final rawTag = fields.first.trim().toUpperCase();
      final tag = rawTag.replaceFirst(RegExp(r'^\d+'), '');
      if (tag == 'H') {
        records.add('H (Header) | Sender: ${fields.length > 4 ? fields[4] : '-'}');
      } else if (tag == 'P') {
        records.add('P (Patient) | ${fields.length > 5 ? fields[5] : fields.skip(1).take(3).join(' ')}');
      } else if (tag == 'O') {
        records.add('O (Order) | Sample: ${fields.length > 2 ? fields[2] : '-'} | Test: ${fields.length > 4 ? fields[4] : '-'}');
      } else if (tag == 'R') {
        final code = fields.length > 2 ? fields[2].replaceAll('^', '') : '-';
        final val = fields.length > 3 ? fields[3] : '-';
        final unit = fields.length > 4 ? fields[4] : '';
        final flag = fields.length > 6 ? fields[6] : '';
        records.add('R (Result) | $code = $val $unit${flag.isNotEmpty ? ' [$flag]' : ''}');
      } else if (tag == 'C') {
        records.add('C (Comment) | ${fields.length > 3 ? fields[3] : ''}');
      } else if (tag == 'Q') {
        records.add('Q (Query/QC) | ${fields.skip(1).take(2).join(' ')}');
      } else if (tag == 'L') {
        records.add('L (Terminator)');
      } else {
        records.add(cleaned);
      }
    }

    return {
      'type': 'ASTM E1394 Message',
      'summary': '${records.length} سجل مفكك • ${records.isNotEmpty ? records.first : log}',
      'records': records,
    };
  }

  List<String> _filterLogs(List<String> logs, List<LabDevice> devices, String deviceId, String query) {
    final selectedDev = deviceId == 'ALL'
        ? null
        : devices.cast<LabDevice?>().firstWhere((d) => d?.id == deviceId, orElse: () => null);
    final shortDevName = selectedDev?.name.split('(').first.trim().toLowerCase() ?? '';

    return logs.where((log) {
      final lower = log.toLowerCase();
      final matchesDevice = deviceId == 'ALL' ||
          lower.contains(deviceId.toLowerCase()) ||
          (shortDevName.isNotEmpty && lower.contains(shortDevName)) ||
          (deviceId == 'DEV-CPC-01' && (lower.contains('cbc') || lower.contains('mindray'))) ||
          (deviceId == 'DEV-CHEM-02' && (lower.contains('chem') || lower.contains('vetscan'))) ||
          (deviceId == 'DEV-URINE-03' && (lower.contains('urine') || lower.contains('clinitek'))) ||
          (deviceId == 'DEV-HORM-04' && (lower.contains('hormone') || lower.contains('immulite'))) ||
          (deviceId == 'DEV-ELISA-05' && (lower.contains('elisa') || lower.contains('humareader'))) ||
          (deviceId == 'DEV-CASA-06' && (lower.contains('androscope') || lower.contains('casa'))) ||
          (deviceId == 'DEV-MIC-07' && (lower.contains('culture') || lower.contains('microbiology')));
      final matchesQuery = query.isEmpty || lower.contains(query.toLowerCase());
      return matchesDevice && matchesQuery;
    }).toList();
  }

  void _showSearchDialog(BuildContext context) {
    final ctrl = TextEditingController(text: _searchQuery);
    showDialog(
      context: context,
      builder: (context) => ErpManagedControllers(controllers: [ctrl], child: Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('بحث في السجلات', style: TextStyle(fontFamily: 'TajawalM')),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'أدخل نص للبحث...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => _searchQuery = value.trim()),
            onSubmitted: (_) => Navigator.pop(context),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق')),
            TextButton(
              onPressed: () {
                setState(() => _searchQuery = '');
                Navigator.pop(context);
              },
              child: const Text('مسح'),
            ),
          ],
        ),
      )),
    );
  }

  IconData _getDeviceTypeIcon(LabDeviceType type) {
    switch (type) {
      case LabDeviceType.cpc:
        return Icons.bloodtype;
      case LabDeviceType.chemistry:
        return Icons.science;
      case LabDeviceType.hormone:
        return Icons.timer;
      case LabDeviceType.urine:
        return Icons.water_drop;
      case LabDeviceType.elisa:
        return Icons.grid_on_rounded;
      case LabDeviceType.androscope:
        return Icons.biotech_rounded;
      case LabDeviceType.microbiology:
        return Icons.coronavirus_outlined;
    }
  }

  Color _getDeviceTypeColor(LabDeviceType type) {
    switch (type) {
      case LabDeviceType.cpc:
        return Colors.red;
      case LabDeviceType.chemistry:
        return Colors.blue;
      case LabDeviceType.hormone:
        return Colors.purple;
      case LabDeviceType.urine:
        return Colors.amber;
      case LabDeviceType.elisa:
        return Colors.teal;
      case LabDeviceType.androscope:
        return Colors.indigo;
      case LabDeviceType.microbiology:
        return Colors.deepPurple;
    }
  }
}