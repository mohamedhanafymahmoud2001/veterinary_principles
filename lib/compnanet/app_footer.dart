import 'package:flutter/material.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1A0000),
      child: Column(
        children: [
          // Main footer content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isWide = constraints.maxWidth >= 700;
                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Logo + Description
                      Expanded(flex: 3, child: _buildBrandColumn()),
                      const SizedBox(width: 40),
                      // Quick Links
                      Expanded(flex: 2, child: _buildLinksColumn('روابط سريعة', [
                        'الرئيسية', 'عروض', 'أطباء', 'الخدمات',
                        'شروط الاستخدام', 'طلبات طبية', 'الخصومات',
                      ])),
                      const SizedBox(width: 24),
                      // Policies
                      Expanded(flex: 2, child: _buildLinksColumn('السياسات والشروط', [
                        'سياسة الخصوصية',
                        'سياسة وشروط الاستخدام',
                      ])),
                    ],
                  );
                } else {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBrandColumn(),
                      const SizedBox(height: 32),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildLinksColumn('روابط سريعة', [
                            'الرئيسية', 'عروض', 'أطباء', 'الخدمات',
                            'شروط الاستخدام', 'طلبات طبية',
                          ])),
                          Expanded(child: _buildLinksColumn('السياسات والشروط', [
                            'سياسة الخصوصية',
                            'سياسة وشروط الاستخدام',
                          ])),
                        ],
                      ),
                    ],
                  );
                }
              },
            ),
          ),
          // Divider
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.1),
          ),
          // Copyright
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            child: Text(
              'جميع الحقوق محفوظة © 2025 لشركة AL - MABADI VETERINARY LAP تقنية المعلومات | +966 (0)5487785 | تم تطويره بواسطة شركة CODO SOFT',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 11,
                color: Colors.white38,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مختبر المبادئ البيطري',
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'AL - MABADI VETERINARY LAP',
                  style: TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 10,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'نقدم خدمات بيطرية متكاملة وعالية الجودة\nلحيوانات المزرعة والحيوانات الأليفة.',
          style: TextStyle(
            fontFamily: 'TajawalR',
            fontSize: 13,
            color: Colors.white54,
            height: 1.8,
          ),
        ),
      ],
    );
  }

  Widget _buildLinksColumn(String title, List<String> links) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'TajawalM',
            fontSize: 14,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...links.map(
          (link) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _FooterLink(label: link),
          ),
        ),
      ],
    );
  }
}

class _FooterLink extends StatefulWidget {
  final String label;
  const _FooterLink({required this.label});

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 200),
        style: TextStyle(
          fontFamily: 'TajawalR',
          fontSize: 13,
          color: _hovered ? Colors.white : Colors.white54,
        ),
        child: Text(widget.label),
      ),
    );
  }
}
