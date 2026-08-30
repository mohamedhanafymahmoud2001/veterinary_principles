import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';

class BranchesScreen extends StatefulWidget {
  final VoidCallback onAddBranch;
  const BranchesScreen({super.key, required this.onAddBranch});

  @override
  State<BranchesScreen> createState() => _BranchesScreenState();
}

class _BranchesScreenState extends State<BranchesScreen> {
  String _filter = 'active';

  final List<Map<String, dynamic>> _branches = [
    {
      'name': 'مختبر المبادئ البيطري',
      'address': 'حفر الباطن - حي الصناعية',
      'phone': '0593347161',
      'lat': 28.3835,
      'lng': 45.9638,
      'active': true,
    },
    {
      'name': 'مختبر المبادئ البيطري',
      'address': 'حفر الباطن - حي الصناعية',
      'phone': '0593347161',
      'lat': 28.3835,
      'lng': 45.9638,
      'active': true,
    },
    {
      'name': 'مختبر المبادئ البيطري',
      'address': 'حفر الباطن - حي الصناعية',
      'phone': '0593347161',
      'lat': 28.3835,
      'lng': 45.9638,
      'active': true,
    },
    {
      'name': 'مختبر المبادئ البيطري',
      'address': 'حفر الباطن - حي الصناعية',
      'phone': '0593347161',
      'lat': 28.3835,
      'lng': 45.9638,
      'active': true,
    },
    {
      'name': 'مختبر المبادئ البيطري',
      'address': 'حفر الباطن - حي الصناعية',
      'phone': '0593347161',
      'lat': 28.3835,
      'lng': 45.9638,
      'active': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _branches.where((b) {
      if (_filter == 'active') return b['active'] == true;
      if (_filter == 'inactive') return b['active'] == false;
      return true;
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          // Breadcrumb + top actions
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            color: Colors.white,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isMobile = constraints.maxWidth < 750;
                
                final Widget breadcrumb = _Breadcrumb(
                  items: const ['الرئيسية', 'إدارة الأفرع والأقسام'],
                );

                final Widget filterDropdown = Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F8),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _filter,
                      isExpanded: isMobile,
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12,
                        color: AppColors.textDark,
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'all', child: Text('جميع الفروع')),
                        DropdownMenuItem(
                            value: 'active', child: Text('الأفرع النشطة')),
                        DropdownMenuItem(
                            value: 'inactive',
                            child: Text('الأفرع المعطلة')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _filter = v);
                      },
                    ),
                  ),
                );

                final Widget searchField = Container(
                  width: isMobile ? null : 180,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F8),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: const TextField(
                    textDirection: TextDirection.rtl,
                    style: TextStyle(fontFamily: 'TajawalR', fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'بحث...',
                      hintStyle: TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 12,
                          color: AppColors.textGray),
                      prefixIcon: Icon(Icons.search,
                          size: 18, color: AppColors.textGray),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                );

                final Widget addButton = ElevatedButton.icon(
                  onPressed: widget.onAddBranch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text(
                    'إضافة فرع جديد',
                    style: TextStyle(fontFamily: 'TajawalM', fontSize: 13),
                  ),
                );

                if (isMobile) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      breadcrumb,
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: searchField),
                          const SizedBox(width: 8),
                          Expanded(child: filterDropdown),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: addButton,
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    breadcrumb,
                    const Spacer(),
                    filterDropdown,
                    const SizedBox(width: 10),
                    searchField,
                    const SizedBox(width: 10),
                    addButton,
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          // Grid
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'لا توجد فروع',
                      style: TextStyle(
                          fontFamily: 'TajawalR',
                          color: AppColors.textGray,
                          fontSize: 14),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(20),
                    child: GridView.builder(
                      itemCount: filtered.length,
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 280,
                        mainAxisExtent: 290,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemBuilder: (context, index) {
                        return _BranchCard(
                          branch: filtered[index],
                          onViewDetails: () {},
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── BRANCH CARD ───────────────────────────
class _BranchCard extends StatefulWidget {
  final Map<String, dynamic> branch;
  final VoidCallback onViewDetails;

  const _BranchCard({
    required this.branch,
    required this.onViewDetails,
  });

  @override
  State<_BranchCard> createState() => _BranchCardState();
}

class _BranchCardState extends State<_BranchCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withValues(alpha: _hovered ? 0.1 : 0.05),
              blurRadius: _hovered ? 12 : 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            // Map placeholder
            Expanded(
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(12)),
                      color: Color(0xFFE8EFF6),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12)),
                      child: _MapWidget(
                        lat: widget.branch['lat'],
                        lng: widget.branch['lng'],
                      ),
                    ),
                  ),
                  // Delete icon
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.delete_outline,
                          color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.branch['name'],
                    style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 13, color: AppColors.textGray),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          widget.branch['address'],
                          style: const TextStyle(
                            fontFamily: 'TajawalR',
                            fontSize: 11,
                            color: AppColors.textGray,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.phone_outlined,
                          size: 13, color: AppColors.textGray),
                      const SizedBox(width: 4),
                      Text(
                        widget.branch['phone'],
                        style: const TextStyle(
                          fontFamily: 'TajawalR',
                          fontSize: 11,
                          color: AppColors.textGray,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: widget.onViewDetails,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: const Text(
                        'عرض تفاصيل الفرع',
                        style:
                            TextStyle(fontFamily: 'TajawalM', fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────── MAP WIDGET ───────────────────────────
class _MapWidget extends StatelessWidget {
  final double lat;
  final double lng;
  const _MapWidget({required this.lat, required this.lng});

  @override
  Widget build(BuildContext context) {
    // Fake map with colored background and a pin icon
    return Container(
      color: const Color(0xFFDDE8D0),
      child: Stack(
        children: [
          // Grid lines
          CustomPaint(
            painter: _MapGridPainter(),
            size: Size.infinite,
          ),
          // Pin
          const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.location_pin,
                    color: AppColors.primary, size: 36),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFBDD4B0)
      ..strokeWidth = 1;

    const step = 30.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────── BREADCRUMB ───────────────────────────
class _Breadcrumb extends StatelessWidget {
  final List<String> items;
  const _Breadcrumb({required this.items});

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = [];
    for (int i = 0; i < items.length; i++) {
      children.add(
        Text(
          items[i],
          style: TextStyle(
            fontFamily: 'TajawalR',
            fontSize: 12,
            color:
                i == items.length - 1 ? AppColors.textDark : AppColors.textGray,
            fontWeight:
                i == items.length - 1 ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      );
      if (i < items.length - 1) {
        children.add(const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Icon(Icons.chevron_left,
              size: 14, color: AppColors.textGray),
        ));
      }
    }
    return Row(children: children);
  }
}
