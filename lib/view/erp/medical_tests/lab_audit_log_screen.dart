import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models_enhanced.dart';
import '../../../prov/lab_provider.dart';
import '../../../services/lab_export_service.dart';

/// Lab Audit Log Screen - Compliance and audit trail viewer
/// Responsive design for mobile, tablet, and desktop
class LabAuditLogScreen extends StatefulWidget {
  const LabAuditLogScreen({super.key});

  @override
  State<LabAuditLogScreen> createState() => _LabAuditLogScreenState();
}

class _LabAuditLogScreenState extends State<LabAuditLogScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _selectedActionFilter = 'all';
  String _selectedEntityFilter = 'all';
  DateTimeRange? _dateRange;
  final _searchController = TextEditingController();
  String _selectedExportFormat = 'CSV';

  // Mock audit log data - in production would come from provider/backend
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAuditLogList(),
                _buildAuditSummary(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showExportDialog(),
        icon: const Icon(Icons.download),
        label: const Text('تصدير', style: TextStyle(fontFamily: 'TajawalM')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      title: const Text(
      'سجل التدقيق',
      style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w700),
    ),
      backgroundColor: AppColors.surface,
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.filter_list, color: AppColors.textPrimary),
          onPressed: _showFilterBottomSheet,
          tooltip: 'تصفية السجل',
        ),
        IconButton(
          icon: const Icon(Icons.download, color: AppColors.primary),
          onPressed: _exportAuditLog,
          tooltip: 'تصدير السجل',
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 900;
          final isTablet = constraints.maxWidth > 600;

          if (isDesktop) {
            return Row(
              children: [
                Expanded(flex: 3, child: _buildSearchField()),
                const SizedBox(width: 16),
                _buildActionFilterDropdown(),
                const SizedBox(width: 16),
                _buildEntityFilterDropdown(),
                const SizedBox(width: 16),
                _buildDateRangePicker(),
              ],
            );
          } else if (isTablet) {
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(width: 300, child: _buildSearchField()),
                _buildActionFilterDropdown(),
                _buildEntityFilterDropdown(),
                _buildDateRangePicker(),
              ],
            );
          } else {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchField(),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  _buildActionFilterDropdown(),
                  _buildEntityFilterDropdown(),
                  _buildDateRangePicker(),
                ]),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'البحث في السجل...',
        hintStyle: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray, fontSize: 14),
        prefixIcon: const Icon(Icons.search, color: AppColors.textGray),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
          icon: const Icon(Icons.clear, color: AppColors.textGray),
          onPressed: () {
            _searchController.clear();
            setState(() => _searchQuery = '');
          },
        )
            : null,
        filled: true,
        fillColor: AppColors.inputBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      onChanged: (value) => setState(() => _searchQuery = value),
    );
  }

  Widget _buildActionFilterDropdown() {
    return SizedBox(
      width: 170,
      child: DropdownButtonFormField<String>(
        initialValue: _selectedActionFilter,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'نوع الإجراء',
          labelStyle: TextStyle(fontFamily: 'TajawalR', color: AppColors.textSecondary, fontSize: 13),
          filled: true,
          fillColor: AppColors.inputBackground,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        items: const [
          DropdownMenuItem(value: 'all', child: Text('الكل', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'create', child: Text('إنشاء', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'update', child: Text('تحديث', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'delete', child: Text('حذف', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'approve', child: Text('موافقة', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'reject', child: Text('رفض', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'verify', child: Text('تحقق', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'print', child: Text('طباعة', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'system', child: Text('نظام', style: TextStyle(fontFamily: 'TajawalR'))),
        ],
        onChanged: (value) => setState(() => _selectedActionFilter = value ?? 'all'),
      ),
    );
  }

  Widget _buildEntityFilterDropdown() {
    return SizedBox(
      width: 170,
      child: DropdownButtonFormField<String>(
        initialValue: _selectedEntityFilter,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'نوع الكيان',
          labelStyle: TextStyle(fontFamily: 'TajawalR', color: AppColors.textSecondary, fontSize: 13),
          filled: true,
          fillColor: AppColors.inputBackground,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        items: const [
          DropdownMenuItem(value: 'all', child: Text('الكل', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'sample_order', child: Text('طلب عينة', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'test_result', child: Text('نتيجة اختبار', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'qc_result', child: Text('نتيجة ضبط جودة', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'device', child: Text('جهاز', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'test_def', child: Text('تعريف تحليل', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'reagent', child: Text('كاشف / مستهلك', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'branch', child: Text('فرع', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'report', child: Text('تقرير / فاتورة', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'user', child: Text('مستخدم', style: TextStyle(fontFamily: 'TajawalR'))),
        ],
        onChanged: (value) => setState(() => _selectedEntityFilter = value ?? 'all'),
      ),
    );
  }

  Widget _buildDateRangePicker() {
    return SizedBox(
      width: 200,
      child: Tooltip(
        message: 'اختر نطاق التاريخ',
        child: InkWell(
          onTap: _selectDateRange,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'فترة التاريخ',
              labelStyle: TextStyle(fontFamily: 'TajawalR', color: AppColors.textSecondary, fontSize: 13),
              filled: true,
              fillColor: AppColors.inputBackground,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              suffixIcon: _dateRange != null
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 17, color: AppColors.textGray),
                      tooltip: 'مسح التاريخ',
                      onPressed: () => setState(() => _dateRange = null),
                    )
                  : const Icon(Icons.calendar_today, color: AppColors.textGray),
            ),
            child: Text(
              _dateRange != null
                  ? '${_dateRange!.start.toLocal().day}/${_dateRange!.start.toLocal().month}/${_dateRange!.start.toLocal().year} - ${_dateRange!.end.toLocal().day}/${_dateRange!.end.toLocal().month}/${_dateRange!.end.toLocal().year}'
                  : 'حدد نطاق التاريخ',
              style: TextStyle(fontFamily: 'TajawalR', color: _dateRange != null ? AppColors.primary : AppColors.textGray, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange ?? DateTimeRange(
        start: DateTime.now().subtract(const Duration(days: 30)),
        end: DateTime.now(),
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onSurface: AppColors.textPrimary,
            ),
            dialogTheme: DialogThemeData(backgroundColor: AppColors.surface),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _dateRange) {
      setState(() => _dateRange = picked);
    }
  }

  Widget _buildTabBar() {
    return Container(
      color: AppColors.surface,
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textGray,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        labelStyle: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w600, fontSize: 14),
        unselectedLabelStyle: const TextStyle(fontFamily: 'TajawalR', fontSize: 14),
        tabs: const [
          Tab(text: 'سجل التدقيق'),
          Tab(text: 'ملخص'),
        ],
      ),
    );
  }

  Widget _buildAuditLogList() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 900;
        final isTablet = constraints.maxWidth > 600;

        // Filter mock data
        final filteredLogs = _filterAuditLogs();

        if (filteredLogs.isEmpty) {
          return _buildEmptyState(
            icon: Icons.description,
            title: 'لا توجد سجلات',
            subtitle: _searchQuery.isNotEmpty
                ? 'جرب البحث بكلمات مختلفة'
                : 'لا توجد أنشطة مسجلة حتى الآن',
            action: null,
          );
        }

        if (isDesktop) {
          return _buildDesktopTable(filteredLogs);
        } else if (isTablet) {
          return _buildTabletGrid(filteredLogs);
        } else {
          return _buildMobileList(filteredLogs);
        }
      },
    );
  }

  List<LabAuditLog> _filterAuditLogs({bool listen = true}) {
    final allLogs = listen
        ? context.watch<LabProvider>().auditLogs
        : context.read<LabProvider>().auditLogs;

    return allLogs.where((log) {
      // Filter by action
      if (_selectedActionFilter != 'all') {
        final actionUpper = log.action.toUpperCase();
        final matchesAction = switch (_selectedActionFilter) {
          'create' => actionUpper == 'CREATE' || actionUpper == 'CREATE_BATCH',
          'update' => actionUpper == 'UPDATE' || actionUpper == 'UPDATE_PRICE',
          'delete' => actionUpper == 'DELETE',
          'approve' => actionUpper == 'APPROVE' || actionUpper == 'APPROVE_BATCH',
          'reject' => actionUpper == 'REJECT',
          'verify' => actionUpper == 'VERIFY',
          'print' => actionUpper == 'PRINT',
          'system' => actionUpper == 'SYSTEM',
          _ => true,
        };
        if (!matchesAction) return false;
      }

      // Filter by entity type
      if (_selectedEntityFilter != 'all') {
        final entityMatches = switch (_selectedEntityFilter) {
          'sample_order' => log.entityType == 'SampleOrder' || log.entityType == 'HerdSampleBatch',
          'test_result' => log.entityType == 'TestResult',
          'qc_result' => log.entityType == 'QCResult' || log.entityType == 'QCMaterial',
          'device' => log.entityType == 'Device' || log.entityType == 'LabDevice',
          'test_def' => log.entityType == 'LabTestDefinition',
          'reagent' => log.entityType == 'LabReagent' || log.entityType == 'LabConsumable',
          'branch' => log.entityType == 'LabBranch',
          'report' => log.entityType == 'LabReport' || log.entityType == 'LabInvoice' || log.entityType == 'InvoiceHerdBatch' || log.entityType == 'InvoicePayment',
          'user' => log.entityType == 'User',
          _ => true,
        };
        if (!entityMatches) {
          return false;
        }
      }

      // Filter by search query
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesSearch = log.userName.toLowerCase().contains(query) ||
            log.action.toLowerCase().contains(query) ||
            log.entityType.toLowerCase().contains(query) ||
            log.entityId.toLowerCase().contains(query) ||
            log.oldValues.toString().toLowerCase().contains(query) ||
            log.newValues.toString().toLowerCase().contains(query) ||
            (log.deviceInfo ?? '').toLowerCase().contains(query) ||
            (log.ipAddress ?? '').toLowerCase().contains(query);
        if (!matchesSearch) {
          return false;
        }
      }

      // Filter by date range (inclusive of end day)
      if (_dateRange != null) {
        final startOfDay = DateTime(_dateRange!.start.year, _dateRange!.start.month, _dateRange!.start.day);
        final endOfDay = DateTime(_dateRange!.end.year, _dateRange!.end.month, _dateRange!.end.day, 23, 59, 59, 999);
        if (log.timestamp.isBefore(startOfDay) || log.timestamp.isAfter(endOfDay)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  Widget _buildDesktopTable(List<LabAuditLog> logs) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(AppColors.primary.withValues(alpha: 0.05)),
        headingTextStyle: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontSize: 12),
        dataTextStyle: const TextStyle(fontFamily: 'TajawalR', color: AppColors.textPrimary, fontSize: 12),
        columns: const [
          DataColumn(label: Text('التاريخ')),
          DataColumn(label: Text('المستخدم')),
          DataColumn(label: Text('الإجراء')),
          DataColumn(label: Text('الكائن')),
          DataColumn(label: Text('الكائن ID')),
          DataColumn(label: Text('الوصف')),
          DataColumn(label: Text('IP')),
          DataColumn(label: Text('التفاصيل')),
        ],
        rows: logs.map((log) => DataRow(
          color: WidgetStateProperty.resolveWith((states) {
            // Light color based on action type
            switch (log.action) {
              case 'CREATE':
                return AppColors.success.withValues(alpha: 0.03);
              case 'UPDATE':
                return AppColors.primary.withValues(alpha: 0.03);
              case 'DELETE':
                return AppColors.error.withValues(alpha: 0.03);
              case 'APPROVE':
                return AppColors.warning.withValues(alpha: 0.03);
              case 'VERIFY':
                return AppColors.success.withValues(alpha: 0.03);
              case 'PRINT':
                return AppColors.info.withValues(alpha: 0.03);
              case 'SYSTEM':
                return AppColors.textGray.withValues(alpha: 0.03);
              default:
                return null;
            }
          }),
          cells: [
            DataCell(Text(_formatDate(log.timestamp))),
            DataCell(Text(log.userName)),
            DataCell(_buildActionBadge(log.action)),
            DataCell(Text(_getEntityDisplayName(log.entityType))),
            DataCell(Text(log.entityId)),
            DataCell(Text(_getActionDescription(log))),
            DataCell(Text(log.ipAddress ?? '-')),
            DataCell(IconButton(
              icon: const Icon(Icons.remove_circle_outline, size: 18, color: AppColors.textGray),
              tooltip: 'عرض التفاصيل',
              onPressed: () => _showLogDetails(log),
            )),
          ],
        )).toList(),
      ),
    );
  }

  Widget _buildTabletGrid(List<LabAuditLog> logs) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 200,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: logs.length,
      itemBuilder: (context, index) => _buildAuditLogCard(logs[index]),
    );
  }

  Widget _buildMobileList(List<LabAuditLog> logs) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: logs.length,
      itemBuilder: (context, index) => _buildAuditLogCard(logs[index]),
    );
  }

  Widget _buildAuditLogCard(LabAuditLog log) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showLogDetails(log),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getActionColor(log.action).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getActionIcon(log.action),
                      color: _getActionColor(log.action),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                log.userName,
                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _formatDate(log.timestamp),
                              style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          log.action,
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: _getActionColor(log.action), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildChipRow([
                {'label': 'الكائن', 'value': _getEntityDisplayName(log.entityType), 'color': AppColors.primary},
                {'label': 'المعرف', 'value': log.entityId, 'color': AppColors.textSecondary},
                {'label': 'الإجراء', 'value': log.action, 'color': _getActionColor(log.action)},
                {'label': 'IP', 'value': log.ipAddress ?? '-', 'color': AppColors.textSecondary},
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChipRow(List<Map<String, dynamic>> chips) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: chips.map((chip) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: chip['color'].withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: chip['color'].withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${chip['label']}: ',
              style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: chip['color']),
            ),
            Text(
              chip['value'],
              style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: chip['color']),
            ),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildActionBadge(String action) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: _getActionColor(action).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        action,
        style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: _getActionColor(action), fontWeight: FontWeight.w600),
      ),
    );
  }

  Color _getActionColor(String action) {
    switch (action) {
      case 'CREATE': return AppColors.success;
      case 'UPDATE': return AppColors.primary;
      case 'DELETE': return AppColors.error;
      case 'APPROVE': return AppColors.warning;
      case 'VERIFY': return AppColors.success;
      case 'PRINT': return AppColors.info;
      case 'SYSTEM': return AppColors.textGray;
      default: return AppColors.textSecondary;
    }
  }

  IconData _getActionIcon(String action) {
    switch (action) {
      case 'CREATE': return Icons.add;
      case 'UPDATE': return Icons.edit;
      case 'DELETE': return Icons.delete;
      case 'APPROVE': return Icons.check_circle;
      case 'VERIFY': return Icons.verified;
      case 'PRINT': return Icons.print;
      case 'SYSTEM': return Icons.settings;
      default: return Icons.info;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _getEntityDisplayName(String entityType) {
    final map = {
      'SampleOrder': 'طلب عينة',
      'TestResult': 'نتيجة اختبار',
      'QCResult': 'ضبط جودة',
      'QCMaterial': 'مادة ضبط جودة',
      'Device': 'جهاز',
      'LabDevice': 'جهاز مختبر',
      'LabTestDefinition': 'تعريف تحليل',
      'LabReagent': 'مادة كاشفة',
      'LabConsumable': 'مستهلك مختبر',
      'LabBranch': 'فرع مختبر',
      'LabReport': 'تقرير مخبري',
      'LabInvoice': 'فاتورة مختبر',
      'User': 'مستخدم',
    };
    return map[entityType] ?? entityType;
  }

  String _getActionDescription(LabAuditLog log) {
    final entityAr = _getEntityDisplayName(log.entityType);
    switch (log.action) {
      case 'CREATE':
        return 'تم إنشاء $entityAr';
      case 'UPDATE':
        return 'تم تحديث $entityAr';
      case 'DELETE':
        return 'تم حذف $entityAr';
      case 'APPROVE':
        return 'تم اعتماد $entityAr';
      case 'REJECT':
        return 'تم رفض $entityAr';
      case 'VERIFY':
        return 'تم التحقق من $entityAr';
      case 'PRINT':
        return 'تم طباعة/تصدير $entityAr';
      case 'SYSTEM':
        return 'نشاط نظام';
      default:
        return log.newValues.toString();
    }
  }

  Widget _buildAuditSummary() {
    final logs = _filterAuditLogs();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 900;
          final isTablet = constraints.maxWidth > 520;

          final totalLogs = logs.length;
          final createCount = logs.where((l) => l.action.startsWith('CREATE')).length;
          final updateCount = logs.where((l) => l.action.startsWith('UPDATE') || l.action.startsWith('APPROVE')).length;
          final deleteCount = logs.where((l) => l.action == 'DELETE' || l.action == 'REJECT').length;

          final crossAxisCount = isDesktop ? 4 : (isTablet ? 2 : 1);
          final stats = [
            _buildSummaryStat('إجمالي السجلات', totalLogs.toString(), Icons.description, AppColors.primary),
            _buildSummaryStat('عمليات إنشاء', createCount.toString(), Icons.add, AppColors.success),
            _buildSummaryStat('عمليات تحديث', updateCount.toString(), Icons.edit, AppColors.primary),
            _buildSummaryStat('عمليات حذف', deleteCount.toString(), Icons.delete, AppColors.error),
          ];

          return GridView.builder(
            itemCount: stats.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisExtent: 132,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemBuilder: (_, i) => stats[i],
          );
        },
      ),
    );
  }

  Widget _buildSummaryStat(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, color: color, size: 28),
                ),
                const Spacer(),
                Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: 32, fontWeight: FontWeight.w700, color: color)),
              ],
            ),
            const SizedBox(height: 12),
            Text(title, style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? action,
    String? actionLabel,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: AppColors.textGray.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(title, style: TextStyle(fontFamily: 'TajawalM', fontSize: 20, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text(subtitle, style: TextStyle(fontFamily: 'TajawalR', fontSize: 14, color: AppColors.textGray), textAlign: TextAlign.center),
            if (action != null && actionLabel != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: action,
                icon: const Icon(Icons.add),
                label: Text(actionLabel, style: const TextStyle(fontFamily: 'TajawalM')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showLogDetails(LabAuditLog log) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        minChildSize: 0.6,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text(
                      'تفاصيل السجل: ${log.action}',
                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow('التاريخ', _formatDate(log.timestamp), Icons.calendar_today),
                      _buildDetailRow('المستخدم', log.userName, Icons.person),
                      _buildDetailRow('الإجراء', log.action, _getActionIcon(log.action)),
                      _buildDetailRow('نوع الكيان', _getEntityDisplayName(log.entityType), Icons.folder),
                      _buildDetailRow('رقم الكائن', log.entityId, Icons.insert_drive_file),
                      _buildDetailRow('القيم السابقة', _formatMap(log.oldValues), Icons.history),
                      _buildDetailRow('القيم الجديدة', _formatMap(log.newValues), Icons.edit),
                      _buildDetailRow('عنوان IP', log.ipAddress ?? 'غير متوفر', Icons.web),
                      _buildDetailRow('جهاز', log.deviceInfo ?? 'غير متوفر', Icons.devices),
                      const Divider(height: 32),
                      _buildDetailRow('الوصف التفصيلي', _getActionDescription(log), Icons.info),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, dynamic iconOrColor) {
    IconData? icon;
    Color? color;

    if (iconOrColor is IconData) {
      icon = iconOrColor;
    } else if (iconOrColor is Color) {
      color = iconOrColor;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          icon != null
              ? Icon(icon, size: 20, color: AppColors.textGray)
              : Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textSecondary)),
          ),
          Expanded(child: Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: AppColors.textPrimary))),
        ],
      ),
    );
  }

  String _formatMap(Map<String, dynamic> map) {
    if (map.isEmpty) return 'لا توجد بيانات';
    return map.entries.map((e) => '${e.key}: ${e.value}').join('\n');
  }

  void _showExportDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('تصدير السجل', style: TextStyle(fontFamily: 'TajawalM', fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              _buildExportOption('CSV', setSheetState),
              _buildExportOption('Excel', setSheetState),
              _buildExportOption('PDF', setSheetState),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _exportAuditLog();
                  },
                  child: const Text('تصدير', style: TextStyle(fontFamily: 'TajawalM')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExportOption(String format, StateSetter setSheetState) {
    return RadioListTile<String>(
      title: Text(format, style: const TextStyle(fontFamily: 'TajawalR')),
      value: format,
      groupValue: _selectedExportFormat,
      onChanged: (value) {
        if (value != null) {
          setSheetState(() => _selectedExportFormat = value);
          setState(() => _selectedExportFormat = value);
        }
      },
    );
  }

  String _csvEscape(String raw) {
    final s = raw.replaceAll('\r', ' ').replaceAll('\n', ' ');
    final safe = (s.isNotEmpty && '=+-@\t\r'.contains(s[0])) ? "'$s" : s;
    return '"${safe.replaceAll('"', '""')}"';
  }

  Future<void> _exportAuditLog() async {
    final filtered = _filterAuditLogs(listen: false);
    final nowStr = DateTime.now().toIso8601String().split('T').first;
    try {
      String path;
      if (_selectedExportFormat == 'PDF') {
        path = await LabExportService.exportOfficialDocumentHtml(
          filePrefix: 'lab_audit_log_$nowStr',
          docTitle: 'تقرير سجل التدقيق والامتثال (Audit Trail)',
          bannerTitle: 'تقرير سجل التدقيق والعمليات - Laboratory Audit Trail Report',
          docNumber: 'AUD-$nowStr',
          rightColumnPairs: [
            MapEntry('إجمالي السجلات', '${filtered.length}'),
            MapEntry('تاريخ الإصدار', nowStr),
          ],
          leftColumnPairs: [
            MapEntry('تصفية الإجراء', _selectedActionFilter),
            MapEntry('تصفية الكيان', _selectedEntityFilter),
          ],
          sections: [
            OfficialDocumentSection(
              title: 'سجل الحركات التفصيلي',
              headers: const ['التاريخ', 'المستخدم', 'الإجراء', 'الكيان', 'المرجع', 'الجهاز / IP'],
              rows: filtered
                  .map((l) => [
                        _formatDate(l.timestamp),
                        l.userName,
                        l.action,
                        _getEntityDisplayName(l.entityType),
                        l.entityId,
                        '${l.deviceInfo ?? '-'} (${l.ipAddress ?? '-'})',
                      ])
                  .toList(),
            ),
          ],
          directorLabel: 'مسؤول الجودة والامتثال',
        );
      } else {
        final buf = StringBuffer()
          ..write('\uFEFF')
          ..writeln('ID,Timestamp,User,Action,EntityType,EntityID,OldValues,NewValues,Device,IP');
        for (final l in filtered) {
          buf.writeln([
            _csvEscape(l.id),
            _csvEscape(l.timestamp.toIso8601String()),
            _csvEscape(l.userName),
            _csvEscape(l.action),
            _csvEscape(l.entityType),
            _csvEscape(l.entityId),
            _csvEscape(l.oldValues.toString()),
            _csvEscape(l.newValues.toString()),
            _csvEscape(l.deviceInfo ?? ''),
            _csvEscape(l.ipAddress ?? ''),
          ].join(','));
        }
        path = await LabExportService.saveRawFile(
          fileName: SafeCast.sanitizeFileName('lab_audit_log_$nowStr.csv'),
          content: buf.toString(),
          mimeType: 'text/csv;charset=utf-8',
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تصدير ${filtered.length} سجل (${_selectedExportFormat}): $path', style: const TextStyle(fontFamily: 'TajawalM')),
          backgroundColor: const Color(0xFF0F6224),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تصدير سجل التدقيق: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) => DraggableScrollableSheet(
          initialChildSize: 0.65,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          builder: (context, scrollController) => Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Text(
                        'تصفية السجل',
                        style: TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFilterSection('نوع الإجراء', const [
                          {'value': 'all', 'label': 'الكل'},
                          {'value': 'create', 'label': 'إنشاء'},
                          {'value': 'update', 'label': 'تحديث'},
                          {'value': 'delete', 'label': 'حذف'},
                          {'value': 'approve', 'label': 'موافقة'},
                          {'value': 'reject', 'label': 'رفض'},
                          {'value': 'verify', 'label': 'تحقق'},
                          {'value': 'print', 'label': 'طباعة'},
                          {'value': 'system', 'label': 'نظام'},
                        ], _selectedActionFilter, (v) {
                          setSheetState(() => _selectedActionFilter = v);
                          setState(() => _selectedActionFilter = v);
                        }),
                        const SizedBox(height: 24),
                        _buildFilterSection('نوع الكيان', const [
                          {'value': 'all', 'label': 'الكل'},
                          {'value': 'sample_order', 'label': 'طلب عينة'},
                          {'value': 'test_result', 'label': 'نتيجة اختبار'},
                          {'value': 'qc_result', 'label': 'نتيجة ضبط جودة'},
                          {'value': 'device', 'label': 'جهاز'},
                          {'value': 'test_def', 'label': 'تعريف تحليل'},
                          {'value': 'reagent', 'label': 'كاشف / مستهلك'},
                          {'value': 'branch', 'label': 'فرع'},
                          {'value': 'report', 'label': 'تقرير / فاتورة'},
                          {'value': 'user', 'label': 'مستخدم'},
                        ], _selectedEntityFilter, (v) {
                          setSheetState(() => _selectedEntityFilter = v);
                          setState(() => _selectedEntityFilter = v);
                        }),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              _selectedActionFilter = 'all';
                              _selectedEntityFilter = 'all';
                              _dateRange = null;
                              _searchQuery = '';
                              _searchController.clear();
                            });
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.clear_all),
                          label: const Text('مسح التصفية', style: TextStyle(fontFamily: 'TajawalM')),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error.withValues(alpha: 0.1),
                            foregroundColor: AppColors.error,
                            minimumSize: const Size(double.infinity, 48),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSection(String title, List<Map<String, String>> options, String selectedValue, ValueChanged<String> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontFamily: 'TajawalM', fontSize: 14, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((opt) => FilterChip(
            label: Text(opt['label']!, style: TextStyle(fontFamily: 'TajawalR', color: selectedValue == opt['value'] ? Colors.white : AppColors.textPrimary)),
            selected: selectedValue == opt['value'],
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.surface,
            side: BorderSide(color: AppColors.divider),
            onSelected: (_) => onChanged(opt['value']!),
          )).toList(),
        ),
      ],
    );
  }
}