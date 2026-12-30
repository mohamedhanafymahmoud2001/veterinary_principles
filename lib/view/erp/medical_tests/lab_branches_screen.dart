import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../models/lab_models.dart';
import '../../../models/lab_models_enhanced.dart';
import '../../../prov/lab_provider.dart';
import '../../../services/lab_export_service.dart';

/// Lab Branches Management Screen - Multi-branch lab management
/// Responsive design for mobile, tablet, and desktop
class LabBranchesScreen extends StatefulWidget {
  final VoidCallback? onOpenMainBranches;
  final VoidCallback? onAddMainBranch;

  const LabBranchesScreen({
    super.key,
    this.onOpenMainBranches,
    this.onAddMainBranch,
  });

  @override
  State<LabBranchesScreen> createState() => _LabBranchesScreenState();
}

class _LabBranchesScreenState extends State<LabBranchesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _selectedFilter = 'all';
  final _searchController = TextEditingController();

  // Form state
  final _formKey = GlobalKey<FormState>();
  final _nameArController = TextEditingController();
  final _nameEnController = TextEditingController();
  final _codeController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _managerNameController = TextEditingController();
  String _selectedTimeZone = 'Asia/Riyadh';
  bool _isMainLab = false;
  bool _isActive = true;

  // Branch being edited
  LabBranch? _editingBranch;
  bool _isLoading = false;

  // Device/Tests assignment
  final Set<String> _selectedDeviceIds = {};
  final Set<String> _selectedTestCodes = {};

  // Global branch settings
  bool _allowMultipleInCity = true;
  bool _autoSyncDevicesWithMain = true;
  bool _enableBranchAccessCodes = false;
  bool _requireMainApprovalForNewBranch = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _nameArController.dispose();
    _nameEnController.dispose();
    _codeController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _managerNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LabProvider>(
      builder: (context, provider, child) {
        final branches = provider.branches;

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
                    _buildBranchesList(branches),
                    _buildBranchAnalytics(branches),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showBranchDialog(),
            icon: const Icon(Icons.add_location_alt),
            label: const Text('إضافة فرع', style: TextStyle(fontFamily: 'TajawalM')),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      title: const Text(
        'إدارة فروع المختبر',
        style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w700),
      ),
      backgroundColor: AppColors.surface,
      elevation: 0,
      actions: [
        if (widget.onOpenMainBranches != null)
          TextButton.icon(
            onPressed: widget.onOpenMainBranches,
            icon: const Icon(Icons.store_mall_directory_outlined, color: AppColors.primary, size: 18),
            label: const Text('صفحة الأفرع', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary)),
          ),
        IconButton(
          icon: const Icon(Icons.download, color: AppColors.primary),
          onPressed: _exportBranches,
          tooltip: 'تصدير الفروع',
        ),
        IconButton(
          icon: const Icon(Icons.settings, color: AppColors.textPrimary),
          onPressed: _showGlobalSettings,
          tooltip: 'إعدادات عامة',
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
                  _buildFilterDropdown(),
                  const SizedBox(width: 16),
                  _buildStatsChips(branchesCount: context.watch<LabProvider>().branches.length),
                ],
              );
            } else if (isTablet) {
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(width: 300, child: _buildSearchField()),
                  _buildFilterDropdown(),
                  _buildStatsChips(branchesCount: context.watch<LabProvider>().branches.length),
                ],
              );
            } else {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSearchField(),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    _buildFilterDropdown(),
                    _buildStatsChips(branchesCount: context.watch<LabProvider>().branches.length),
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
        hintText: 'البحث بالاسم، الكود، المدينة، المدير...',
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

  Widget _buildFilterDropdown() {
    return SizedBox(
      width: 160,
      child: DropdownButtonFormField<String>(
        initialValue: _selectedFilter,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'التصفية',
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
          DropdownMenuItem(value: 'active', child: Text('نشط', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'inactive', child: Text('غير نشط', style: TextStyle(fontFamily: 'TajawalR'))),
          DropdownMenuItem(value: 'main', child: Text('الرئيسي فقط', style: TextStyle(fontFamily: 'TajawalR'))),
        ],
        onChanged: (value) => setState(() => _selectedFilter = value ?? 'all'),
      ),
    );
  }

  Widget _buildStatsChips({required int branchesCount}) {
    final branches = context.watch<LabProvider>().branches;
    final activeCount = branches.where((b) => b.isActive).length;
    final mainCount = branches.where((b) => b.isMainLab).length;
    return Wrap(
      spacing: 8,
      children: [
        _buildStatChip('إجمالي الفروع', branchesCount.toString(), AppColors.primary),
        _buildStatChip('نشط', activeCount.toString(), AppColors.success),
        _buildStatChip('الرئيسي', mainCount.toString(), AppColors.warning),
      ],
    );
  }

  Widget _buildStatChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w700, color: color, fontSize: 14)),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontFamily: 'TajawalR', color: color, fontSize: 12)),
        ],
      ),
    );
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
          Tab(text: 'الفروع'),
          Tab(text: 'تحليلات'),
        ],
      ),
    );
  }

  Widget _buildBranchesList(List<LabBranch> branches) {
    var filteredBranches = branches;

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filteredBranches = branches.where((b) =>
          b.nameAr.toLowerCase().contains(query) ||
          b.nameEn.toLowerCase().contains(query) ||
          b.code.toLowerCase().contains(query) ||
          b.address.toLowerCase().contains(query) ||
          b.managerName.toLowerCase().contains(query)).toList();
    }

    if (_selectedFilter == 'active') {
      filteredBranches = filteredBranches.where((b) => b.isActive).toList();
    } else if (_selectedFilter == 'inactive') {
      filteredBranches = filteredBranches.where((b) => !b.isActive).toList();
    } else if (_selectedFilter == 'main') {
      filteredBranches = filteredBranches.where((b) => b.isMainLab).toList();
    }

    if (filteredBranches.isEmpty) {
      return _buildEmptyState(
        icon: Icons.location_off,
        title: 'لا توجد فروع',
        subtitle: _searchQuery.isNotEmpty
            ? 'جرب البحث بكلمات مختلفة'
            : 'ابدأ بإضافة فرع جديد للمختبر',
        action: _searchQuery.isEmpty ? _showBranchDialog : null,
        actionLabel: 'إضافة فرع',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 900;
        final isTablet = constraints.maxWidth > 600;

        if (isDesktop) {
          return _buildDesktopTable(filteredBranches);
        } else if (isTablet) {
          return _buildTabletGrid(filteredBranches);
        } else {
          return _buildMobileList(filteredBranches);
        }
      },
    );
  }

  Widget _buildDesktopTable(List<LabBranch> branches) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(AppColors.primary.withValues(alpha: 0.05)),
        headingTextStyle: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontSize: 13),
        dataTextStyle: const TextStyle(fontFamily: 'TajawalR', color: AppColors.textPrimary, fontSize: 13),
        columns: const [
          DataColumn(label: Text('الكود')),
          DataColumn(label: Text('الاسم (عربي)')),
          DataColumn(label: Text('الاسم (إنجليزي)')),
          DataColumn(label: Text('المدينة/العنوان')),
          DataColumn(label: Text('المدير')),
          DataColumn(label: Text('الأجهزة')),
          DataColumn(label: Text('الفحوصات')),
          DataColumn(label: Text('الحالة')),
          DataColumn(label: Text('الإجراءات')),
        ],
        rows: branches.map((branch) => DataRow(
          color: WidgetStateProperty.resolveWith((states) {
            if (!branch.isActive) return AppColors.error.withValues(alpha: 0.05);
            if (branch.isMainLab) return AppColors.warning.withValues(alpha: 0.05);
            return null;
          }),
          cells: [
            DataCell(Text(branch.code, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w600))),
            DataCell(Text(branch.nameAr)),
            DataCell(Text(branch.nameEn)),
            DataCell(Text(_getCityFromAddress(branch.address))),
            DataCell(Text(branch.managerName)),
            DataCell(Text('${branch.deviceIds.length} جهاز')),
            DataCell(Text('${branch.testCodes.length} فحص')),
            DataCell(_buildStatusBadge(branch)),
            DataCell(_buildTableActions(branch)),
          ],
        )).toList(),
      ),
    );
  }

  Widget _buildTabletGrid(List<LabBranch> branches) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 350,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: branches.length,
      itemBuilder: (context, index) => _buildBranchCard(branches[index], isTablet: true),
    );
  }

  Widget _buildMobileList(List<LabBranch> branches) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: branches.length,
      itemBuilder: (context, index) => _buildBranchCard(branches[index], isTablet: false),
    );
  }

  Widget _buildBranchCard(LabBranch branch, {required bool isTablet}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _showBranchDetails(branch),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: branch.isMainLab
                          ? AppColors.warning.withValues(alpha: 0.1)
                          : (branch.isActive ? AppColors.primary.withValues(alpha: 0.1) : AppColors.textGray.withValues(alpha: 0.1)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      branch.isMainLab ? Icons.apartment : Icons.location_city,
                      color: branch.isMainLab ? AppColors.warning : (branch.isActive ? AppColors.primary : AppColors.textGray),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                branch.nameAr,
                                style: const TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (branch.isMainLab)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.warning,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text('رئيسي', style: TextStyle(fontFamily: 'TajawalM', fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600)),
                              ),
                          ],
                        ),
                        Text(
                          branch.nameEn,
                          style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(branch, isSmall: true),
                ],
              ),
              const SizedBox(height: 12),
              Divider(color: AppColors.divider),
              const SizedBox(height: 8),
              _buildInfoRow(Icons.code, 'الكود: ${branch.code}'),
              _buildInfoRow(Icons.location_on, _getCityFromAddress(branch.address)),
              _buildInfoRow(Icons.person, 'المدير: ${branch.managerName}'),
              _buildInfoRow(Icons.phone, branch.phone),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _buildSmallChip('${branch.deviceIds.length} أجهزة', Icons.devices, AppColors.info),
                  _buildSmallChip('${branch.testCodes.length} فحوصات', Icons.biotech, AppColors.success),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    TextButton.icon(
                      onPressed: () => _showBranchDetails(branch),
                      icon: const Icon(Icons.visibility, size: 16),
                      label: const Text('تفاصيل', style: TextStyle(fontFamily: 'TajawalM')),
                      style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                    ),
                    TextButton.icon(
                      onPressed: () => _showBranchDevicesTests(branch),
                      icon: const Icon(Icons.assignment, size: 16),
                      label: const Text('الأجهزة', style: TextStyle(fontFamily: 'TajawalM')),
                      style: TextButton.styleFrom(foregroundColor: AppColors.info),
                    ),
                    TextButton.icon(
                      onPressed: () => _showBranchDialog(branch: branch),
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('تعديل', style: TextStyle(fontFamily: 'TajawalM')),
                      style: TextButton.styleFrom(foregroundColor: AppColors.warning),
                    ),
                    if (!branch.isMainLab) ...[
                      TextButton.icon(
                        onPressed: () => _handleBranchAction('duplicate', branch),
                        icon: const Icon(Icons.copy, size: 16),
                        label: const Text('نسخ', style: TextStyle(fontFamily: 'TajawalM')),
                      ),
                      TextButton.icon(
                        onPressed: () => _toggleBranchStatus(branch),
                        icon: Icon(branch.isActive ? Icons.block : Icons.check_circle, size: 16),
                        label: Text(branch.isActive ? 'تعطيل' : 'تفعيل', style: const TextStyle(fontFamily: 'TajawalM')),
                        style: TextButton.styleFrom(foregroundColor: branch.isActive ? Colors.red : AppColors.success),
                      ),
                      TextButton.icon(
                        onPressed: () => _confirmDeleteBranch(branch),
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text('حذف', style: TextStyle(fontFamily: 'TajawalM')),
                        style: TextButton.styleFrom(foregroundColor: Colors.red),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.textGray),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textSecondary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallChip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(LabBranch branch, {bool isSmall = false}) {
    Color color;
    String label;
    IconData icon;

    if (!branch.isActive) {
      color = Colors.red;
      label = isSmall ? 'غير نشط' : 'غير نشط';
      icon = Icons.block;
    } else if (branch.isMainLab) {
      color = AppColors.warning;
      label = isSmall ? 'رئيسي' : 'الفرع الرئيسي';
      icon = Icons.star;
    } else {
      color = AppColors.success;
      label = isSmall ? 'نشط' : 'نشط';
      icon = Icons.check_circle;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isSmall ? 8 : 10, vertical: isSmall ? 4 : 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: isSmall ? 12 : 14, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontFamily: 'TajawalM', fontSize: isSmall ? 11 : 12, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildTableActions(LabBranch branch) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.visibility, color: AppColors.primary, size: 20),
          onPressed: () => _showBranchDetails(branch),
          tooltip: 'عرض التفاصيل',
        ),
        IconButton(
          icon: const Icon(Icons.edit, color: AppColors.warning, size: 20),
          onPressed: () => _showBranchDialog(branch: branch),
          tooltip: 'تعديل',
        ),
        IconButton(
          icon: const Icon(Icons.assignment, color: AppColors.info, size: 20),
          onPressed: () => _showBranchDevicesTests(branch),
          tooltip: 'الأجهزة والفحوصات',
        ),
        if (!branch.isMainLab)
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.textGray),
            onSelected: (value) => _handleBranchAction(value, branch),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: branch.isActive ? 'deactivate' : 'activate',
                child: Row(children: [
                  Icon(branch.isActive ? Icons.block : Icons.check_circle, size: 18),
                  const SizedBox(width: 8),
                  Text(branch.isActive ? 'تعطيل' : 'تفعيل'),
                ]),
              ),
              const PopupMenuItem(
                value: 'duplicate',
                child: Row(children: [Icon(Icons.copy, size: 18), SizedBox(width: 8), Text('نسخ')]),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('حذف', style: TextStyle(color: Colors.red))]),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildBranchAnalytics(List<LabBranch> branches) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('نظرة عامة على الفروع', style: TextStyle(fontFamily: 'TajawalM', fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text('تحليل أداء وتوزيع الفروع', style: TextStyle(fontFamily: 'TajawalR', fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 24),

          // Summary Cards
          _buildAnalyticsSummary(branches),
          const SizedBox(height: 24),

          // Branch Comparison Table
          _buildBranchComparisonTable(branches),
          const SizedBox(height: 24),

          // Devices Distribution
          _buildDevicesDistribution(branches),
          const SizedBox(height: 24),

          // Tests Coverage
          _buildTestsCoverage(branches),
        ],
      ),
    );
  }

  Widget _buildAnalyticsSummary(List<LabBranch> branches) {
    final activeCount = branches.where((b) => b.isActive).length;
    final uniqueDevices = branches.expand((b) => b.deviceIds).toSet().length;
    final uniqueTests = branches.expand((b) => b.testCodes).toSet().length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 900;
        final crossAxisCount = isDesktop ? 4 : (constraints.maxWidth > 520 ? 2 : 1);
        final cards = [
          _buildSummaryCard('إجمالي الفروع', branches.length.toString(), Icons.location_city, AppColors.primary),
          _buildSummaryCard('فروع نشطة', activeCount.toString(), Icons.check_circle, AppColors.success),
          _buildSummaryCard('الأجهزة الموزعة', uniqueDevices.toString(), Icons.devices, AppColors.info),
          _buildSummaryCard('الفحوصات المغطاة', uniqueTests.toString(), Icons.biotech, AppColors.warning),
        ];

        return GridView.builder(
          itemCount: cards.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisExtent: 148,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemBuilder: (_, i) => cards[i],
        );
      },
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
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

  Widget _buildBranchComparisonTable(List<LabBranch> branches) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('مقارنة الفروع', style: TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(AppColors.primary.withValues(alpha: 0.05)),
                columns: const [
                  DataColumn(label: Text('الفرع')),
                  DataColumn(label: Text('النوع')),
                  DataColumn(label: Text('الأجهزة')),
                  DataColumn(label: Text('الفحوصات')),
                  DataColumn(label: Text('العنوان')),
                  DataColumn(label: Text('المدير')),
                  DataColumn(label: Text('الحالة')),
                ],
                rows: branches.map((branch) => DataRow(
                  color: WidgetStateProperty.resolveWith((states) {
                    if (branch.isMainLab) return AppColors.warning.withValues(alpha: 0.05);
                    if (!branch.isActive) return AppColors.error.withValues(alpha: 0.05);
                    return null;
                  }),
                  cells: [
                    DataCell(Text(branch.nameAr, style: const TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w600))),
                    DataCell(Text(branch.isMainLab ? 'رئيسي' : 'فرعي')),
                    DataCell(Text('${branch.deviceIds.length}')),
                    DataCell(Text('${branch.testCodes.length}')),
                    DataCell(Text(_getCityFromAddress(branch.address))),
                    DataCell(Text(branch.managerName)),
                    DataCell(_buildStatusBadge(branch)),
                  ],
                )).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDevicesDistribution(List<LabBranch> branches) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('توزيع الأجهزة على الفروع', style: TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            ...branches.map((branch) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(branch.nameAr, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: branch.isMainLab ? AppColors.warning.withValues(alpha: 0.1) : AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${branch.deviceIds.length} جهاز',
                          style: TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: branch.isMainLab ? AppColors.warning : AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: branch.deviceIds.map((deviceId) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.inputBackground,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Text(deviceId, style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textSecondary)),
                    )).toList(),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildTestsCoverage(List<LabBranch> branches) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('تغطية الفحوصات لكل فرع', style: TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            ...branches.map((branch) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(branch.nameAr, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${branch.testCodes.length} فحص',
                          style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12, color: AppColors.success),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: branch.testCodes.take(8).map((testCode) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.inputBackground,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Text(testCode, style: TextStyle(fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textSecondary)),
                    )).toList(),
                  ),
                  if (branch.testCodes.length > 8)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'و ${branch.testCodes.length - 8} فحوصات أخرى...',
                        style: TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                      ),
                    ),
                ],
              ),
            )),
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

  String _getCityFromAddress(String address) {
    final parts = address.split(RegExp(r'[,،\-]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return parts.isNotEmpty ? parts.first : address;
  }

  void _showBranchDialog({LabBranch? branch}) {
    _editingBranch = branch;
    _isLoading = false;

    if (branch != null) {
      _nameArController.text = branch.nameAr;
      _nameEnController.text = branch.nameEn;
      _codeController.text = branch.code;
      _addressController.text = branch.address;
      _phoneController.text = branch.phone;
      _emailController.text = branch.email;
      _managerNameController.text = branch.managerName;
      _selectedTimeZone = branch.timeZone ?? 'Asia/Riyadh';
      _isMainLab = branch.isMainLab;
      _isActive = branch.isActive;
      _selectedDeviceIds.clear();
      _selectedDeviceIds.addAll(branch.deviceIds);
      _selectedTestCodes.clear();
      _selectedTestCodes.addAll(branch.testCodes);
    } else {
      _clearForm();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) => _buildBranchDialogSheet(setSheetState),
      ),
    );
  }

  Widget _buildBranchDialogSheet([StateSetter? setSheetState]) {
    void updateSheet(VoidCallback fn) {
      fn();
      setSheetState?.call(() {});
      if (mounted) setState(() {});
    }
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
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
                  Text(
                    _editingBranch == null ? 'إضافة فرع جديد' : 'تعديل الفرع: ${_editingBranch!.nameAr}',
                    style: const TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('معلومات أساسية'),
                      const SizedBox(height: 12),
                      _buildTextField(_nameArController, 'الاسم بالعربي *', 'مثال: فرع الرياض', Icons.text_fields, required: true),
                      const SizedBox(height: 12),
                      _buildTextField(_nameEnController, 'الاسم بالإنجليزي *', 'مثال: Riyadh Branch', Icons.text_fields, required: true),
                      const SizedBox(height: 12),
                      _buildTextField(_codeController, 'الكود *', 'مثال: BR-RIY', Icons.code, required: true),
                      const SizedBox(height: 12),
                      _buildTextField(_addressController, 'العنوان الكامل *', 'الشارع، الحي، المدينة، الرمز البريدي', Icons.location_on, required: true, maxLines: 2),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _buildTextField(_phoneController, 'الهاتف *', '+966 XX XXX XXXX', Icons.phone, required: true, keyboardType: TextInputType.phone)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildTextField(_emailController, 'البريد الإلكتروني *', 'branch@domain.com', Icons.email, required: true, keyboardType: TextInputType.emailAddress)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(_managerNameController, 'اسم المدير *', 'مثال: د. أحمد محمد', Icons.person, required: true),

                      const SizedBox(height: 24),
                      _buildSectionTitle('الإعدادات'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Builder(builder: (_) {
                              const baseZones = ['Asia/Riyadh', 'Asia/Dubai', 'Asia/Kuwait', 'Asia/Bahrain', 'Asia/Qatar'];
                              final zones = baseZones.contains(_selectedTimeZone)
                                  ? baseZones
                                  : [_selectedTimeZone, ...baseZones];
                              return DropdownButtonFormField<String>(
                                initialValue: _selectedTimeZone,
                                decoration: InputDecoration(
                                  labelText: 'المنطقة الزمنية',
                                  labelStyle: TextStyle(fontFamily: 'TajawalR', color: AppColors.textSecondary),
                                  filled: true,
                                  fillColor: AppColors.inputBackground,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                items: zones.map((tz) {
                                  return DropdownMenuItem(value: tz, child: Text(tz, style: const TextStyle(fontFamily: 'TajawalR')));
                                }).toList(),
                                onChanged: (v) {
                                  final next = v ?? 'Asia/Riyadh';
                                  updateSheet(() => _selectedTimeZone = next);
                                  setState(() => _selectedTimeZone = next);
                                },
                              );
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Material(
                        type: MaterialType.transparency,
                        child: Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                title: Text('فرع رئيسي', style: TextStyle(fontFamily: 'TajawalM')),
                                value: _isMainLab,
                                onChanged: (v) => updateSheet(() => _isMainLab = v ?? false),
                                activeColor: AppColors.primary,
                                controlAffinity: ListTileControlAffinity.leading,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                            Expanded(
                              child: CheckboxListTile(
                                title: Text('نشط', style: TextStyle(fontFamily: 'TajawalM')),
                                value: _isActive,
                                onChanged: (v) => updateSheet(() => _isActive = v ?? true),
                                activeColor: AppColors.success,
                                controlAffinity: ListTileControlAffinity.leading,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),
                      _buildSectionTitle('الأجهزة المخصصة'),
                      const SizedBox(height: 12),
                      _buildDeviceSelection(updateSheet),
                      const SizedBox(height: 12),
                      _buildSectionTitle('الفحوصات المقدمة'),
                      const SizedBox(height: 12),
                      _buildTestSelection(updateSheet),

                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _isLoading ? null : () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.textPrimary,
                                side: BorderSide(color: AppColors.divider),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16)),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _saveBranch,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: _isLoading
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : Text(_editingBranch == null ? 'إضافة الفرع' : 'حفظ التغييرات', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primary));
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    String hint,
    IconData icon, {
    bool required = false,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontFamily: 'TajawalR', color: AppColors.textSecondary),
        hintText: hint,
        hintStyle: TextStyle(fontFamily: 'TajawalR', color: AppColors.textGray),
        prefixIcon: Icon(icon, color: AppColors.textGray),
        filled: true,
        fillColor: AppColors.inputBackground,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      validator: (value) {
        final v = (value ?? '').trim();
        if (required && v.isEmpty) return 'هذا الحقل مطلوب';
        if (keyboardType == TextInputType.emailAddress && v.isNotEmpty && !v.contains('@')) {
          return 'صيغة البريد الإلكتروني غير صحيحة';
        }
        return null;
      },
    );
  }

  Widget _buildDeviceSelection([void Function(VoidCallback)? updateFn]) {
    final devices = context.watch<LabProvider>().devices;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: devices.map((device) {
        final isSelected = _selectedDeviceIds.contains(device.id);
        final type = device.type;
        return FilterChip(
          selected: isSelected,
          onSelected: (selected) {
            final apply = updateFn ?? setState;
            apply(() {
              if (selected) {
                _selectedDeviceIds.add(device.id);
              } else {
                _selectedDeviceIds.remove(device.id);
              }
            });
          },
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_getDeviceIcon(type), size: 16, color: isSelected ? Colors.white : _getDeviceColor(type)),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  device.name,
                  style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          selectedColor: _getDeviceColor(type).withValues(alpha: 0.2),
          checkmarkColor: _getDeviceColor(type),
          backgroundColor: AppColors.inputBackground,
          side: BorderSide(color: isSelected ? _getDeviceColor(type) : AppColors.divider),
          labelStyle: TextStyle(color: isSelected ? _getDeviceColor(type) : AppColors.textPrimary, fontFamily: 'TajawalR'),
        );
      }).toList(),
    );
  }

  Widget _buildTestSelection([void Function(VoidCallback)? updateFn]) {
    final availableTests = context
        .watch<LabProvider>()
        .testDefinitions
        .map((t) => t.code)
        .toList();

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: availableTests.map((test) {
        final isSelected = _selectedTestCodes.contains(test);
        return FilterChip(
          selected: isSelected,
          onSelected: (selected) {
            final apply = updateFn ?? setState;
            apply(() {
              if (selected) {
                _selectedTestCodes.add(test);
              } else {
                _selectedTestCodes.remove(test);
              }
            });
          },
          label: Text(test, style: TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
          selectedColor: AppColors.success.withValues(alpha: 0.2),
          checkmarkColor: AppColors.success,
          backgroundColor: AppColors.inputBackground,
          side: BorderSide(color: isSelected ? AppColors.success : AppColors.divider),
          labelStyle: TextStyle(color: isSelected ? AppColors.success : AppColors.textPrimary, fontFamily: 'TajawalM'),
        );
      }).toList(),
    );
  }

  IconData _getDeviceIcon(LabDeviceType type) {
    switch (type) {
      case LabDeviceType.cpc: return Icons.bloodtype;
      case LabDeviceType.chemistry: return Icons.science;
      case LabDeviceType.hormone: return Icons.timer;
      case LabDeviceType.urine: return Icons.water_drop;
      case LabDeviceType.elisa: return Icons.grid_on_rounded;
      case LabDeviceType.androscope: return Icons.biotech_rounded;
      case LabDeviceType.microbiology: return Icons.coronavirus_outlined;
    }
  }

  Color _getDeviceColor(LabDeviceType type) {
    switch (type) {
      case LabDeviceType.cpc: return Colors.red;
      case LabDeviceType.chemistry: return Colors.blue;
      case LabDeviceType.hormone: return Colors.orange;
      case LabDeviceType.urine: return Colors.amber;
      case LabDeviceType.elisa: return Colors.teal;
      case LabDeviceType.androscope: return Colors.indigo;
      case LabDeviceType.microbiology: return Colors.purple;
    }
  }

  void _clearForm() {
    _nameArController.clear();
    _nameEnController.clear();
    _codeController.clear();
    _addressController.clear();
    _phoneController.clear();
    _emailController.clear();
    _managerNameController.clear();
    _selectedTimeZone = 'Asia/Riyadh';
    _isMainLab = false;
    _isActive = true;
    _selectedDeviceIds.clear();
    _selectedTestCodes.clear();
  }

  Future<void> _saveBranch() async {
    if (!_formKey.currentState!.validate()) return;

    final prov = context.read<LabProvider>();
    final codeUpper = _codeController.text.trim().toUpperCase();
    final duplicateCode = prov.branches.any(
      (b) => b.code.toUpperCase() == codeUpper && b.id != _editingBranch?.id,
    );
    if (duplicateCode) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('كود الفرع "$codeUpper" مستخدم مسبقاً'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final branch = LabBranch(
        id: _editingBranch?.id ?? UniqueIdGenerator.next('BR'),
        nameAr: _nameArController.text.trim(),
        nameEn: _nameEnController.text.trim().isEmpty
            ? _nameArController.text.trim()
            : _nameEnController.text.trim(),
        code: codeUpper,
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        managerName: _managerNameController.text.trim(),
        deviceIds: _selectedDeviceIds.toList(),
        testCodes: _selectedTestCodes.toList(),
        isMainLab: _isMainLab,
        isActive: _requireMainApprovalForNewBranch && _editingBranch == null ? false : _isActive,
        timeZone: _selectedTimeZone,
      );

      if (_editingBranch == null) {
        prov.addBranch(branch);
      } else {
        prov.updateBranch(branch);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_editingBranch == null ? 'تم إضافة الفرع بنجاح' : 'تم تحديث الفرع بنجاح', style: const TextStyle(fontFamily: 'TajawalM')),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showBranchDetails(LabBranch branch) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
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
                    Text('تفاصيل الفرع: ${branch.nameAr}', style: const TextStyle(fontFamily: 'TajawalM', fontSize: 18, fontWeight: FontWeight.w600)),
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
                      _buildDetailRow('الكود', branch.code, Icons.code),
                      _buildDetailRow('الاسم بالعربي', branch.nameAr, Icons.text_fields),
                      _buildDetailRow('الاسم بالإنجليزي', branch.nameEn, Icons.text_fields),
                      _buildDetailRow('العنوان', branch.address, Icons.location_on),
                      _buildDetailRow('الهاتف', branch.phone, Icons.phone),
                      _buildDetailRow('البريد الإلكتروني', branch.email, Icons.email),
                      _buildDetailRow('المدير', branch.managerName, Icons.person),
                      _buildDetailRow('المنطقة الزمنية', branch.timeZone ?? 'Asia/Riyadh', Icons.access_time),
                      _buildDetailRow('النوع', branch.isMainLab ? 'الفرع الرئيسي' : 'فرع فرعي', Icons.apartment),
                      _buildDetailRow('الحالة', branch.isActive ? 'نشط' : 'غير نشط', branch.isActive ? Icons.check_circle : Icons.block, valueColor: branch.isActive ? AppColors.success : Colors.red),
                      const SizedBox(height: 16),
                      Text('الأجهزة المخصصة (${branch.deviceIds.length})', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primary)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: branch.deviceIds.map((d) => Chip(
                          label: Text(d, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12)),
                          backgroundColor: AppColors.inputBackground,
                          side: BorderSide(color: AppColors.divider),
                        )).toList(),
                      ),
                      const SizedBox(height: 16),
                      Text('الفحوصات المقدمة (${branch.testCodes.length})', style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primary)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: branch.testCodes.map((t) => Chip(
                          label: Text(t, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)),
                          backgroundColor: AppColors.success.withValues(alpha: 0.1),
                          side: BorderSide(color: AppColors.success.withValues(alpha: 0.3)),
                        )).toList(),
                      ),
                      const SizedBox(height: 24),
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

  Widget _buildDetailRow(String label, String value, IconData icon, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.textGray),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textSecondary)),
          ),
          Expanded(child: Text(value, style: TextStyle(fontFamily: 'TajawalM', fontSize: 13, color: valueColor ?? AppColors.textPrimary))),
        ],
      ),
    );
  }

  void _showBranchDevicesTests(LabBranch branch) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('أجهزة وفحوصات: ${branch.nameAr}', style: TextStyle(fontFamily: 'TajawalM')),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('الأجهزة (${branch.deviceIds.length})', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: branch.deviceIds.map((d) => Chip(label: Text(d, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)))).toList()),
              const SizedBox(height: 16),
              Text('الفحوصات (${branch.testCodes.length})', style: TextStyle(fontFamily: 'TajawalM', fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: branch.testCodes.map((t) => Chip(label: Text(t, style: const TextStyle(fontFamily: 'TajawalM', fontSize: 11)), backgroundColor: AppColors.success.withValues(alpha: 0.1))).toList()),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('إغلاق', style: TextStyle(fontFamily: 'TajawalM'))),
        ],
      ),
    );
  }

  void _toggleBranchStatus(LabBranch branch) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(branch.isActive ? 'تعطيل الفرع' : 'تفعيل الفرع', style: TextStyle(fontFamily: 'TajawalM')),
        content: Text(branch.isActive ? 'سيتم تعطيل فرع ${branch.nameAr}. هل تريد المتابعة؟' : 'سيتم تفعيل فرع ${branch.nameAr}. هل تريد المتابعة؟', style: TextStyle(fontFamily: 'TajawalR')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM'))),
          ElevatedButton(
            onPressed: () {
              this.context.read<LabProvider>().toggleBranchStatus(branch.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(this.context).showSnackBar(SnackBar(content: Text('تم ${branch.isActive ? "تعطيل" : "تفعيل"} الفرع', style: TextStyle(fontFamily: 'TajawalM')), backgroundColor: branch.isActive ? Colors.orange : AppColors.success));
            },
            style: ElevatedButton.styleFrom(backgroundColor: branch.isActive ? Colors.orange : AppColors.success),
            child: Text(branch.isActive ? 'تعطيل' : 'تفعيل', style: TextStyle(fontFamily: 'TajawalM')),
          ),
        ],
      ),
    );
  }

  void _handleBranchAction(String action, LabBranch branch) {
    switch (action) {
      case 'activate':
      case 'deactivate':
        _toggleBranchStatus(branch);
        break;
      case 'duplicate':
        final copyCode = UniqueIdGenerator.next('${branch.code}-COPY');
        final copy = LabBranch(
          id: UniqueIdGenerator.next('BR'),
          nameAr: '${branch.nameAr} (نسخة)',
          nameEn: '${branch.nameEn} (Copy)',
          code: copyCode,
          address: branch.address,
          phone: branch.phone,
          email: branch.email,
          managerName: branch.managerName,
          deviceIds: List.from(branch.deviceIds),
          testCodes: List.from(branch.testCodes),
          isMainLab: false,
          isActive: branch.isActive,
          timeZone: branch.timeZone,
        );
        context.read<LabProvider>().addBranch(copy);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم نسخ الفرع: ${branch.nameAr}', style: const TextStyle(fontFamily: 'TajawalM'))));
        break;
      case 'delete':
        _confirmDeleteBranch(branch);
        break;
    }
  }

  void _confirmDeleteBranch(LabBranch branch) {
    if (branch.isMainLab) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا يمكن حذف فرع المختبر الرئيسي المركزي'), backgroundColor: Colors.red),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: const Text('حذف الفرع', style: TextStyle(fontFamily: 'TajawalM', color: Colors.red)),
        content: Text('هل أنت متأكد من حذف فرع "${branch.nameAr}"؟ لا يمكن التراجع عن هذا الإجراء.', style: const TextStyle(fontFamily: 'TajawalR')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dlgCtx), child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM'))),
          ElevatedButton(
            onPressed: () {
              final ok = context.read<LabProvider>().deleteBranch(branch.id);
              Navigator.pop(dlgCtx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(ok ? 'تم حذف الفرع: ${branch.nameAr}' : 'تعذر حذف الفرع', style: const TextStyle(fontFamily: 'TajawalM')),
                  backgroundColor: ok ? const Color(0xFF0F6224) : Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('حذف', style: TextStyle(fontFamily: 'TajawalM')),
          ),
        ],
      ),
    );
  }

  Future<void> _exportBranches() async {
    final allBranches = context.read<LabProvider>().branches;
    final filtered = allBranches.where((b) {
      if (_selectedFilter == 'active' && !b.isActive) return false;
      if (_selectedFilter == 'inactive' && b.isActive) return false;
      if (_selectedFilter == 'main' && !b.isMainLab) return false;
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return b.nameAr.toLowerCase().contains(q) ||
            b.nameEn.toLowerCase().contains(q) ||
            b.code.toLowerCase().contains(q) ||
            b.address.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final nowStr = DateTime.now().toIso8601String().split('T').first;
    try {
      final path = await LabExportService.exportOfficialDocumentHtml(
        filePrefix: 'lab_branches_$nowStr',
        docTitle: 'تقرير فروع المختبر والأجهزة',
        bannerTitle: 'سجل فروع المختبر البيطري وتوزيع الأجهزة - Lab Branches Directory',
        docNumber: 'BR-DIR-$nowStr',
        rightColumnPairs: [
          MapEntry('عدد الفروع', '${filtered.length}'),
          MapEntry('تاريخ الإصدار', nowStr),
        ],
        leftColumnPairs: [
          MapEntry('التصفية', _selectedFilter),
          MapEntry('الأفرع النشطة', '${filtered.where((b) => b.isActive).length}'),
        ],
        sections: [
          OfficialDocumentSection(
            title: 'قائمة فروع المختبر',
            headers: const ['الكود', 'الاسم', 'العنوان', 'الهاتف', 'المدير', 'الأجهزة', 'الحالة'],
            rows: filtered
                .map((b) => [
                      b.code,
                      b.nameAr,
                      b.address,
                      b.phone,
                      b.managerName,
                      '${b.deviceIds.length}',
                      b.isActive ? 'نشط' : 'معطل',
                    ])
                .toList(),
          ),
        ],
        directorLabel: 'إدارة الفروع والمختبرات',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تصدير تقرير ${filtered.length} فرع بنجاح: $path', style: const TextStyle(fontFamily: 'TajawalM')),
          backgroundColor: const Color(0xFF0F6224),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تصدير الفروع: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showGlobalSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'إعدادات الفروع العامة',
                  style: TextStyle(fontFamily: 'TajawalM', fontSize: 20, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                _buildSettingTile(
                  'السماح بفروع متعددة في نفس المدينة',
                  _allowMultipleInCity,
                  (v) {
                    setSheetState(() => _allowMultipleInCity = v);
                    setState(() => _allowMultipleInCity = v);
                  },
                ),
                _buildSettingTile(
                  'مزامنة الأجهزة تلقائياً مع الفرع الرئيسي',
                  _autoSyncDevicesWithMain,
                  (v) {
                    setSheetState(() => _autoSyncDevicesWithMain = v);
                    setState(() => _autoSyncDevicesWithMain = v);
                  },
                ),
                _buildSettingTile(
                  'تفعيل رموز الوصول للفرع',
                  _enableBranchAccessCodes,
                  (v) {
                    setSheetState(() => _enableBranchAccessCodes = v);
                    setState(() => _enableBranchAccessCodes = v);
                  },
                ),
                _buildSettingTile(
                  'تطلب موافقة رئيسية لتفعيل فرع جديد',
                  _requireMainApprovalForNewBranch,
                  (v) {
                    setSheetState(() => _requireMainApprovalForNewBranch = v);
                    setState(() => _requireMainApprovalForNewBranch = v);
                  },
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(sheetCtx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم حفظ إعدادات الفروع العامة', style: TextStyle(fontFamily: 'TajawalM')),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  child: const Text('حفظ', style: TextStyle(fontFamily: 'TajawalM')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingTile(String title, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(title, style: TextStyle(fontFamily: 'TajawalR')),
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.primary,
    );
  }
}