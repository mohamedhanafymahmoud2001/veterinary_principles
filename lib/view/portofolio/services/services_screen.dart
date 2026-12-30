import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:veterinary_principles/compnanet/animated_section.dart';
import 'package:veterinary_principles/compnanet/app_colors.dart';
import 'package:veterinary_principles/compnanet/app_footer.dart';
import 'package:veterinary_principles/compnanet/app_navbar.dart';
import 'package:veterinary_principles/prov/website_settings_provider.dart';

// ─────────────────────────────────────────────
// Data model
// ─────────────────────────────────────────────
class _ServiceData {
  final String title;
  final int price;
  final String description;

  const _ServiceData({
    required this.title,
    required this.price,
    required this.description,
  });
}

const List<_ServiceData> _services = [
  _ServiceData(
    title: 'خدمة الفحص الشامل',
    price: 3000,
    description:
        'تجربة متكاملة تشمل جميع المزايا المتقدمة والأفضل قيمة للرعاية المستمرة',
  ),
  _ServiceData(
    title: 'خدمة تحليل المالطية',
    price: 2388,
    description:
        'تحليل متخصص للكشف عن مرض المالطية (البروسيلا) أحد أهم أسباب الإجهاض المعدي في المواشي',
  ),
  _ServiceData(
    title: 'خدمة الفحص الدوري للقطيع',
    price: 2500,
    description:
        'برنامج متابعة دوري للقطيع يشمل الفحوصات الأساسية والتقارير الصحية المعتمدة',
  ),
  _ServiceData(
    title: 'تحليل التزريع البكتيري وحساسية المضادات الحيوية',
    price: 3000,
    description: 'تجربة متكاملة تشمل جميع المزايا المتقدمة',
  ),
];

const List<String> _features = [
  'فحص صورة دم شاملة',
  'كيمياء الدم الكلي والكبد',
  'فحص نقص العناصر والمعادن',
  'فحص طفيليات الدم',
  'فحص الطفيليات المعوية',
];

// ─────────────────────────────────────────────
// Screen
// ─────────────────────────────────────────────
class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _headerAnimController;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;
  Timer? _headerTimer;

  @override
  void initState() {
    super.initState();
    _headerAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _headerFade = CurvedAnimation(
      parent: _headerAnimController,
      curve: Curves.easeOut,
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _headerAnimController,
      curve: Curves.easeOut,
    ));
    _headerTimer = Timer(const Duration(milliseconds: 100), () {
      if (mounted) _headerAnimController.forward();
    });
  }

  @override
  void dispose() {
    _headerTimer?.cancel();
    _scrollController.dispose();
    _headerAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.inputBackground,
      body: Column(
        children: [
          const AppNavbar(currentIndex: 2),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  _buildPageHeader(),
                  _buildServicesSection(context),
                  const AppFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Page Header ──────────────────────────────
  Widget _buildPageHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.darkBackground,
            AppColors.secondary,
            AppColors.primary,
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 72, horizontal: 24),
      child: FadeTransition(
        opacity: _headerFade,
        child: SlideTransition(
          position: _headerSlide,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'نقدم لك افضل الخدمات',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'رعاية بيطرية شاملة لجميع الاحتياجات',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 17,
                  color: Colors.white70,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 70,
                height: 3,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Services Grid Section ────────────────────
  Widget _buildServicesSection(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    WebsiteSettingsProvider? webProv;
    try {
      webProv = context.watch<WebsiteSettingsProvider>();
    } on ProviderNotFoundException {
      webProv = null;
    }

    final List<_ServiceData> allServices =
        (webProv != null && webProv.servicePackages.isNotEmpty)
            ? webProv.servicePackages
                .map(
                  (s) => _ServiceData(
                    title: (s['title'] ?? '').toString(),
                    price: (s['price'] as num?)?.toInt() ?? 0,
                    description: (s['description'] ?? '').toString(),
                  ),
                )
                .toList()
            : _services;

    int crossAxisCount;
    if (screenWidth >= 1100) {
      crossAxisCount = 4;
    } else if (screenWidth >= 700) {
      crossAxisCount = 2;
    } else {
      crossAxisCount = 1;
    }

    // Build rows for staggered animation — each "row" is a list of cards
    final List<Widget> cardWidgets = allServices.asMap().entries.map((entry) {
      final int index = entry.key;
      final _ServiceData data = entry.value;
      return AnimatedSection(
        delay: Duration(milliseconds: 80 * index),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: HoverCard(
            borderRadius: BorderRadius.circular(14),
            child: _ServiceCard(data: data),
          ),
        ),
      );
    }).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 20),
      child: Column(
        children: [
          AnimatedSection(
            child: Column(
              children: [
                Text(
                  'خدماتنا البيطرية',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'نوفر لك مجموعة متنوعة من الخدمات البيطرية المتكاملة',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 15,
                    color: AppColors.textGray,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Container(
                    width: 60,
                    height: 3,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),
          // Responsive Wrap grid
          _buildResponsiveGrid(cardWidgets, crossAxisCount),
        ],
      ),
    );
  }

  Widget _buildResponsiveGrid(List<Widget> cards, int columns) {
    // Chunk cards into rows of `columns`
    final List<Widget> rows = [];
    for (int i = 0; i < cards.length; i += columns) {
      final rowCards = cards.sublist(
        i,
        (i + columns) > cards.length ? cards.length : i + columns,
      );
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rowCards.map((card) => Expanded(child: card)).toList(),
        ),
      );
    }
    return Column(children: rows);
  }
}

// ─────────────────────────────────────────────
// Individual Service Card
// ─────────────────────────────────────────────
class _ServiceCard extends StatefulWidget {
  final _ServiceData data;
  const _ServiceCard({required this.data});

  @override
  State<_ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<_ServiceCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: _isHovered
                  ? AppColors.primary.withValues(alpha: 0.18)
                  : Colors.black.withValues(alpha: 0.07),
              blurRadius: _isHovered ? 22 : 10,
              spreadRadius: _isHovered ? 2 : 0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Dark-red header
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [AppColors.secondary, AppColors.primary],
                  ),
                ),
                child: Text(
                  widget.data.title,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.5,
                  ),
                ),
              ),

              // Body
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Price
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'ريال ${widget.data.price}',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Description
                    Text(
                      widget.data.description,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 13,
                        color: AppColors.textGray,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // CTA Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pushNamed(
                            '/contact',
                            arguments: {'service': widget.data.title},
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF27AE60),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'اطلب الخدمة الآن',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),
                    const Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE)),
                    const SizedBox(height: 12),

                    // Features list
                    ..._features.map(
                      (feature) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            // Checkmark icon
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: const Color(0xFF27AE60)
                                    .withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Color(0xFF27AE60),
                                size: 14,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                feature,
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontFamily: 'TajawalR',
                                  fontSize: 13,
                                  color: AppColors.textDark,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
