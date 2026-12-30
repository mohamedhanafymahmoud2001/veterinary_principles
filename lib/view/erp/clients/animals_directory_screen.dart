import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../core/clinic_identity.dart';
import '../../../prov/veterinary_provider.dart';
import '../erp_shared_widgets.dart';

/// الدليل الموحد للحيوانات والقطعان عبر جميع عملاء النظام
class AnimalsDirectoryScreen extends StatefulWidget {
  final void Function(Map<String, dynamic> clientData)? onSelectClient;

  const AnimalsDirectoryScreen({
    super.key,
    this.onSelectClient,
  });

  @override
  State<AnimalsDirectoryScreen> createState() => _AnimalsDirectoryScreenState();
}

class _AnimalsDirectoryScreenState extends State<AnimalsDirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedSpeciesFilter = 'الكل';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _collectAllAnimals(VeterinaryProvider vetProv) {
    final List<Map<String, dynamic>> items = [];
    for (final client in vetProv.clientsList) {
      final rawAnimals = client['animals'];
      if (rawAnimals is! List) continue;
      for (final a in rawAnimals) {
        if (a is! Map) continue;
        items.add({
          'animal': Map<String, dynamic>.from(a),
          'client': client,
        });
      }
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final vetProv = context.watch<VeterinaryProvider>();
    final allItems = _collectAllAnimals(vetProv);
    final speciesFilters = [
      'الكل',
      ...vetProv.speciesList.where((s) => s.trim().isNotEmpty),
    ];
    if (!speciesFilters.contains(_selectedSpeciesFilter)) {
      _selectedSpeciesFilter = 'الكل';
    }

    final filtered = allItems.where((entry) {
      final animal = entry['animal'] as Map<String, dynamic>;
      final client = entry['client'] as Map<String, dynamic>;
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          (animal['name'] ?? '').toString().toLowerCase().contains(q) ||
          (animal['type'] ?? '').toString().toLowerCase().contains(q) ||
          (animal['breed'] ?? '').toString().toLowerCase().contains(q) ||
          (animal['microchip'] ?? '').toString().toLowerCase().contains(q) ||
          (client['name'] ?? '').toString().toLowerCase().contains(q);
      final matchesSpecies = _selectedSpeciesFilter == 'الكل' ||
          (animal['type'] ?? '').toString().contains(_selectedSpeciesFilter);
      return matchesSearch && matchesSpecies;
    }).toList();

    final int totalHerds = allItems.where((e) => (e['animal'] as Map)['isHerd'] == true).length;
    final int totalHeads = allItems.fold(
      0,
      (sum, e) => sum + SafeCast.toInt((e['animal'] as Map)['headCount'], 1),
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          ErpScreenHeader(
            breadcrumbItems: const ['العيادة والعملاء', 'دليل الحيوانات والقطعان'],
            addButtonLabel: 'دليل العملاء للإضافة',
            searchController: _searchController,
            searchQuery: _searchQuery,
            onSearchChanged: (v) => setState(() => _searchQuery = v),
            onSearchCleared: () => setState(() {
              _searchController.clear();
              _searchQuery = '';
            }),
            onAdd: () {
              if (widget.onSelectClient == null || vetProv.clientsList.isEmpty) return;
              if (vetProv.clientsList.length == 1) {
                widget.onSelectClient!(vetProv.clientsList.first);
                return;
              }
              showDialog(
                context: context,
                builder: (ctx) => Directionality(
                  textDirection: TextDirection.rtl,
                  child: AlertDialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    title: const Text('اختر المالك لإضافة حيوان/قطيع جديد', style: TextStyle(fontFamily: 'TajawalB', fontSize: 15)),
                    content: SizedBox(
                      width: 420,
                      height: 320,
                      child: ListView.separated(
                        itemCount: vetProv.clientsList.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, idx) {
                          final c = vetProv.clientsList[idx];
                          return ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFFDF2F2),
                              child: Icon(Icons.person, color: AppColors.primary, size: 18),
                            ),
                            title: Text(c['name']?.toString() ?? '-', style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13)),
                            subtitle: Text(c['phone']?.toString() ?? '-', style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11)),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                            onTap: () {
                              Navigator.pop(ctx);
                              widget.onSelectClient!(c);
                            },
                          );
                        },
                      ),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                    ],
                  ),
                ),
              );
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _StatChip(
                        title: 'إجمالي السجلات الحيوانية',
                        value: '${allItems.length} سجل',
                        icon: Icons.pets_rounded,
                        color: AppColors.primary,
                      ),
                      _StatChip(
                        title: 'إجمالي عدد الرؤوس',
                        value: '$totalHeads رأس',
                        icon: Icons.groups_rounded,
                        color: const Color(0xFF0F6224),
                      ),
                      _StatChip(
                        title: 'القطعان المسجلة',
                        value: '$totalHerds قطيع',
                        icon: Icons.agriculture_rounded,
                        color: Colors.amber.shade900,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: speciesFilters.map((sp) {
                      final isSel = _selectedSpeciesFilter == sp;
                      return ChoiceChip(
                        label: Text(sp, style: TextStyle(fontFamily: isSel ? 'TajawalB' : 'TajawalR', fontSize: 12)),
                        selected: isSel,
                        selectedColor: AppColors.primary.withValues(alpha: 0.14),
                        onSelected: (_) => setState(() => _selectedSpeciesFilter = sp),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  if (filtered.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                      ),
                      child: const Center(
                        child: Text(
                          'لا توجد حيوانات أو قطعان مطابقة لخيارات البحث الحالية',
                          style: TextStyle(fontFamily: 'TajawalM', color: AppColors.textGray),
                        ),
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = (constraints.maxWidth / 340).floor().clamp(1, 3);
                        final cardW = (constraints.maxWidth - (cols - 1) * 14) / cols;
                        return Wrap(
                          spacing: 14,
                          runSpacing: 14,
                          children: filtered.map((entry) {
                            final animal = entry['animal'] as Map<String, dynamic>;
                            final client = entry['client'] as Map<String, dynamic>;
                            final isHerd = animal['isHerd'] == true;
                            final heads = SafeCast.toInt(animal['headCount'], 1);
                            return SizedBox(
                              width: cardW,
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFE0E0E0)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 18,
                                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                          child: Icon(isHerd ? Icons.groups : Icons.pets, size: 18, color: AppColors.primary),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                (animal['name'] ?? '').toString(),
                                                style: const TextStyle(fontFamily: 'TajawalB', fontSize: 13.5),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                '${animal['type'] ?? '-'} | ${animal['breed'] ?? '-'}',
                                                style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: isHerd ? Colors.green.shade50 : Colors.blue.shade50,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            isHerd ? '$heads رأس' : 'فردي',
                                            style: TextStyle(
                                              fontFamily: 'TajawalB',
                                              fontSize: 10.5,
                                              color: isHerd ? Colors.green.shade900 : Colors.blue.shade900,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 18),
                                    Text(
                                      'المالك: ${client['name']} (${client['id']})',
                                      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 12),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'العمر: ${animal['age'] ?? '-'} | الشريحة: ${animal['microchip'] ?? '-'}',
                                      style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        onPressed: widget.onSelectClient == null
                                            ? null
                                            : () => widget.onSelectClient!(client),
                                        icon: const Icon(Icons.folder_shared_outlined, size: 15),
                                        label: const Text('فتح ملف المالك والحيوان', style: TextStyle(fontFamily: 'TajawalB', fontSize: 11.5)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatChip({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontFamily: 'TajawalR', fontSize: 11, color: AppColors.textGray)),
              Text(value, style: TextStyle(fontFamily: 'TajawalB', fontSize: 14, color: color)),
            ],
          ),
        ],
      ),
    );
  }
}
