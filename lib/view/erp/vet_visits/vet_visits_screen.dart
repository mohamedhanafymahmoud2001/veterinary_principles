import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/veterinary_provider.dart';

class VetVisitsScreen extends StatefulWidget {
  final void Function(Map<String, dynamic>)? onOpenVisit;
  const VetVisitsScreen({super.key, this.onOpenVisit});

  @override
  State<VetVisitsScreen> createState() => _VetVisitsScreenState();
}

class _VetVisitsScreenState extends State<VetVisitsScreen> {
  String _statusFilter = 'all';
  String _searchQuery = '';
  int _currentPage = 1;
  final int _perPage = 15;
  final TextEditingController _searchCtrl = TextEditingController();

  bool _requiresVetClinic(Map<String, dynamic> r) {
    final rawServices = (r['services'] as List?)?.map((e) => e.toString()).toList() ?? const <String>[];
    final singleService = (r['service'] ?? '').toString();
    if (rawServices.isEmpty && singleService.trim().isEmpty) return true;
    final all = [...rawServices, if (singleService.trim().isNotEmpty) singleService];
    return all.any((s) =>
        s.contains('عيادة') ||
        s.contains('كشف') ||
        s.contains('استشارة') ||
        s.contains('جراح') ||
        s.contains('عملي') ||
        s.contains('ولاد') ||
        s.contains('تطعيم') ||
        s.contains('شامل') ||
        s.contains('حقل'));
  }

  List<Map<String, dynamic>> _mergedVisits(VeterinaryProvider vetProv) {
    return vetProv.reservationsVisitsList.where(_requiresVetClinic).map((r) {
      final services = (r['services'] as List?)?.map((e) => e.toString()).toList() ?? const ['خدمة العيادة'];
      final profile = VeterinaryProvider.resolveVisitPatientProfile(r, vetProv: vetProv);
      return {
        ...r,
        'customerName': r['customerName'] ?? r['client'] ?? r['clientName'] ?? 'عميل',
        'animalName': profile['animalName'],
        'animalType': profile['species'],
        'species': profile['species'],
        'animalCount': profile['headCount'],
        'selectionMode': profile['animalScope'],
        'breed': profile['breed'],
        'gender': profile['gender'],
        'service': services.join(' - '),
        'date': r['date'] ?? 'اليوم',
      };
    }).toList();
  }

  List<Map<String, dynamic>> _filteredFor(List<Map<String, dynamic>> visits) {
    final q = _searchQuery.trim().toLowerCase();
    return visits.where((v) {
      final matchStatus = _statusFilter == 'all' ||
          (_statusFilter == 'pending' && v['status'] == 'معلق') ||
          (_statusFilter == 'attended' && v['status'] == 'تم الحضور') ||
          (_statusFilter == 'absent' && v['status'] == 'لم يتم الحضور');
      final matchSearch = q.isEmpty ||
          v['customerName'].toString().toLowerCase().contains(q) ||
          v['id'].toString().toLowerCase().contains(q) ||
          (v['phone']?.toString() ?? '').toLowerCase().contains(q) ||
          (v['animalName']?.toString() ?? '').toLowerCase().contains(q) ||
          (v['animalType']?.toString() ?? '').toLowerCase().contains(q) ||
          (v['service']?.toString() ?? '').toLowerCase().contains(q) ||
          (v['linkedInvoiceId']?.toString() ?? '').toLowerCase().contains(q);
      return matchStatus && matchSearch;
    }).toList();
  }

  List<Map<String, dynamic>> _pagedFor(List<Map<String, dynamic>> list) {
    final total = _totalPagesFor(list);
    final safePage = total > 0 ? _currentPage.clamp(1, total) : 1;
    final start = (safePage - 1) * _perPage;
    final end = (start + _perPage).clamp(0, list.length);
    if (start >= list.length) return [];
    return list.sublist(start, end);
  }

  int _totalPagesFor(List<Map<String, dynamic>> list) =>
      list.isEmpty ? 1 : (list.length / _perPage).ceil();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vetProv = context.watch<VeterinaryProvider>();
    final filtered = _filteredFor(_mergedVisits(vetProv));
    final paged = _pagedFor(filtered);
    final totalPages = _totalPagesFor(filtered);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: paged.isEmpty
                ? const Center(
                    child: Text('لا توجد زيارات',
                        style: TextStyle(
                            fontFamily: 'TajawalR',
                            fontSize: 14,
                            color: AppColors.textGray)))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildGrid(paged),
                        const SizedBox(height: 16),
                        _buildPagination(totalPages),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ─── HEADER ──────────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: LayoutBuilder(builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        if (isMobile) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(child: _buildBreadcrumb()),
                const SizedBox(width: 8),
                Flexible(child: _buildSearchField(compact: true)),
              ]),
              const SizedBox(height: 8),
              _buildStatusFilter(),
            ],
          );
        }
        return Row(
          children: [
            _buildStatusFilter(),
            const SizedBox(width: 12),
            const Spacer(),
            _buildSearchField(),
          ],
        );
      }),
    );
  }

  Widget _buildBreadcrumb() {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 2,
      runSpacing: 2,
      children: [
        const Text('العيادة البيطرية',
            style: TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 12,
                color: AppColors.textGray)),
        const Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
        const Text('الزيارات',
            style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 12,
                color: AppColors.textDark,
                fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildStatusFilter() {
    final options = {
      'pending': 'حجوزات قيد الإنتظار',
      'attended': 'تم الحضور',
      'absent': 'لم يتم الحضور',
      'all': 'جميع الزيارات',
    };
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _statusFilter,
          isDense: true,
          icon: const Icon(Icons.keyboard_arrow_down,
              size: 18, color: AppColors.textGray),
          style: const TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 12,
              color: AppColors.textDark),
          dropdownColor: Colors.white,
          items: options.entries
              .map((e) => DropdownMenuItem<String>(
                    value: e.key,
                    child: Text(e.value,
                        style: const TextStyle(
                            fontFamily: 'TajawalR', fontSize: 12)),
                  ))
              .toList(),
          onChanged: (v) => setState(() {
            _statusFilter = v!;
            _currentPage = 1;
          }),
        ),
      ),
    );
  }

  Widget _buildSearchField({bool compact = false}) {
    return Container(
      constraints: BoxConstraints(maxWidth: compact ? 180 : 200),
      width: compact ? null : 180,
      height: 36,
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: TextField(
        controller: _searchCtrl,
        textDirection: TextDirection.rtl,
        onChanged: (v) => setState(() {
          _searchQuery = v;
          _currentPage = 1;
        }),
        style: const TextStyle(fontFamily: 'TajawalR', fontSize: 12),
        decoration: InputDecoration(
          hintText: 'بحث...',
          hintStyle: const TextStyle(
              fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
          prefixIcon:
              const Icon(Icons.search, size: 16, color: AppColors.textGray),
          suffixIcon: _searchQuery.isNotEmpty
              ? GestureDetector(
                  onTap: () => setState(() {
                    _searchCtrl.clear();
                    _searchQuery = '';
                  }),
                  child: const Icon(Icons.clear,
                      size: 14, color: AppColors.textGray),
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        ),
      ),
    );
  }

  // ─── GRID ─────────────────────────────────────────────────

  Widget _buildGrid(List<Map<String, dynamic>> visits) {
    return LayoutBuilder(builder: (context, constraints) {
      int cols;
      if (constraints.maxWidth >= 1100) {
        cols = 5;
      } else if (constraints.maxWidth >= 850) {
        cols = 4;
      } else if (constraints.maxWidth >= 600) {
        cols = 3;
      } else if (constraints.maxWidth >= 400) {
        cols = 2;
      } else {
        cols = 1;
      }

      final double spacing = 12;
      final double cardWidth =
          (constraints.maxWidth - (cols - 1) * spacing) / cols;

      final List<Widget> rows = [];

      for (int i = 0; i < visits.length; i += cols) {
        final rowVisits =
            visits.sublist(i, (i + cols).clamp(0, visits.length));
        rows.add(Row(
          children: [
            ...rowVisits.map((v) => SizedBox(
                  width: cardWidth,
                  child: _VisitCard(
                    visit: v,
                    onTap: () => widget.onOpenVisit?.call(v),
                  ),
                )),
            if (rowVisits.length < cols)
              ...List.generate(
                cols - rowVisits.length,
                (_) => SizedBox(width: cardWidth),
              ),
          ].expand((w) sync* {
            yield w;
            yield SizedBox(width: spacing);
          }).toList()
            ..removeLast(),
        ));
        if (i + cols < visits.length) rows.add(SizedBox(height: spacing));
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rows,
      );
    });
  }

  // ─── PAGINATION ───────────────────────────────────────────

  Widget _buildPagination(int totalPages) {
    if (totalPages <= 1) return const SizedBox.shrink();

    final pages = _buildPageNumbers(totalPages);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      width: double.infinity,
      child: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
          // Next button
          _paginationBtn(
            label: 'التالي',
            onTap: _currentPage < totalPages
                ? () => setState(() => _currentPage++)
                : null,
          ),
          const SizedBox(width: 8),
          // Page numbers
          ...pages.map((p) {
            if (p == -1) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('...',
                    style: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12,
                        color: AppColors.textGray)),
              );
            }
            final isActive = p == _currentPage;
            return GestureDetector(
              onTap: () => setState(() => _currentPage = p),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive
                      ? AppColors.primary
                      : Colors.transparent,
                  border: Border.all(
                    color: isActive
                        ? AppColors.primary
                        : const Color(0xFFDDDDDD),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    '$p',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 12,
                      color: isActive ? Colors.white : AppColors.textDark,
                      fontWeight: isActive
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(width: 8),
          // Previous button
          _paginationBtn(
            label: 'السابق',
            onTap: _currentPage > 1
                ? () => setState(() => _currentPage--)
                : null,
          ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _paginationBtn(
      {required String label, required VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: onTap != null ? AppColors.primary : const Color(0xFFF4F6F8),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'TajawalM',
            fontSize: 12,
            color: onTap != null ? Colors.white : AppColors.textGray,
          ),
        ),
      ),
    );
  }

  List<int> _buildPageNumbers(int totalPages) {
    // Show: first, ..., current-1, current, current+1, ..., last
    final Set<int> pages = {1, totalPages};
    for (int i = _currentPage - 1; i <= _currentPage + 1; i++) {
      if (i >= 1 && i <= totalPages) pages.add(i);
    }
    final sorted = pages.toList()..sort();
    final List<int> result = [];
    for (int i = 0; i < sorted.length; i++) {
      result.add(sorted[i]);
      if (i < sorted.length - 1 && sorted[i + 1] - sorted[i] > 1) {
        result.add(-1); // ellipsis
      }
    }
    return result;
  }
}

// ─── VISIT CARD ───────────────────────────────────────────────

class _VisitCard extends StatefulWidget {
  final Map<String, dynamic> visit;
  final VoidCallback onTap;

  const _VisitCard({required this.visit, required this.onTap});

  @override
  State<_VisitCard> createState() => _VisitCardState();
}

class _VisitCardState extends State<_VisitCard> {
  bool _hovered = false;

  Color _statusColor(String status) {
    switch (status) {
      case 'تم الحضور':
        return const Color(0xFF0F6224);
      case 'معلق':
        return Colors.orange[800]!;
      case 'لم يتم الحضور':
        return Colors.red[700]!;
      default:
        return AppColors.textGray;
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.visit;
    final String service = v['service'] ?? 'عيادة';

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.only(bottom: 0),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _hovered
                  ? AppColors.primary.withValues(alpha: 0.4)
                  : const Color(0xFFE8E8E8),
              width: _hovered ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _hovered ? 0.08 : 0.03),
                blurRadius: _hovered ? 12 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar + Name + Phone
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withValues(alpha: 0.08),
                      border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.2)),
                    ),
                    child: const Icon(Icons.person,
                        size: 20, color: AppColors.primary),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          v['customerName'],
                          style: const TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 11,
                              color: AppColors.textDark,
                              fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          v['phone'],
                          style: const TextStyle(
                              fontFamily: 'TajawalR',
                              fontSize: 10,
                              color: AppColors.textGray),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),
              const Divider(height: 1, color: Color(0xFFF0F0F0)),
              const SizedBox(height: 8),

              // Reservation number + linked invoice
              Row(
                children: [
                  const Text(
                    'رقم الحجز : ',
                    style: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 10,
                        color: AppColors.textGray),
                  ),
                  Expanded(
                    child: Text(
                      '${v['id']}',
                      style: const TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 11,
                          color: AppColors.textDark,
                          fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if ((v['linkedInvoiceId'] ?? '').toString().isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          v['linkedInvoiceId'].toString(),
                          style: const TextStyle(
                            fontFamily: 'TajawalB',
                            fontSize: 9.5,
                            color: Color(0xFF15803D),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),

              // Animal name
              Row(
                children: [
                  const Icon(Icons.pets,
                      size: 11, color: AppColors.textGray),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      v['animalName'] ?? '',
                      style: const TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 10,
                          color: AppColors.textGray),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Service badge + status dot (Wrap prevents overflow on narrow grid cards)
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 165),
                    child: Tooltip(
                      message: service,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          service,
                          style: const TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 10,
                              color: AppColors.primary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _statusColor(v['status']),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        v['status'],
                        style: TextStyle(
                            fontFamily: 'TajawalR',
                            fontSize: 9.5,
                            color: _statusColor(v['status'])),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
