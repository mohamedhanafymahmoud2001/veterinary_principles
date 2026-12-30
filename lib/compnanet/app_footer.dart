import 'package:flutter/material.dart';
import '../core/clinic_identity.dart';
import 'app_colors.dart';
import 'app_localizations.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  void _openRoute(BuildContext context, String route) {
    final currentName = ModalRoute.of(context)?.settings.name;
    if (currentName == route) return;
    Navigator.of(context).pushReplacementNamed(route);
  }

  void _showPolicyDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: Directionality.of(context),
        child: AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            title,
            style: const TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          content: SingleChildScrollView(
            child: Text(
              content,
              style: const TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 13.5,
                height: 1.7,
                color: AppColors.textDark,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(
                'إغلاق',
                style: TextStyle(fontFamily: 'TajawalM', color: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quickLinks = <MapEntry<String, VoidCallback>>[
      MapEntry(context.translate('nav_home'), () => _openRoute(context, '/home')),
      MapEntry(context.translate('nav_about'), () => _openRoute(context, '/about')),
      MapEntry(context.translate('nav_services'), () => _openRoute(context, '/services')),
      MapEntry(context.translate('nav_blog'), () => _openRoute(context, '/blog')),
      MapEntry(context.translate('nav_contact'), () => _openRoute(context, '/contact')),
    ];

    final policyLinks = <MapEntry<String, VoidCallback>>[
      MapEntry(
        context.translate('footer_privacy'),
        () => _showPolicyDialog(
          context,
          context.translate('footer_privacy'),
          'تلتزم ${ClinicIdentity.companyLegalNameAr} (${ClinicIdentity.nameAr}) بحماية سرية بيانات الملاك والسجلات الطبية ونتائج التحاليل المخبرية وفق أعلى معايير الخصوصية المعتمدة في المملكة العربية السعودية.\n\nللاستفسار: ${ClinicIdentity.email} | ${ClinicIdentity.phone}',
        ),
      ),
      MapEntry(
        context.translate('footer_terms'),
        () => _showPolicyDialog(
          context,
          context.translate('footer_terms'),
          'تخضع جميع خدمات الفحص السريري، الجراحة، الصيدلية، والتحاليل المخبرية المعتمدة (${ClinicIdentity.accreditations}) للضوابط التشغيلية المعتمدة لدى ${ClinicIdentity.companyLegalNameAr}.',
        ),
      ),
    ];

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
                      Expanded(flex: 3, child: _buildBrandColumn(context)),
                      const SizedBox(width: 40),
                      Expanded(
                        flex: 2,
                        child: _buildLinksColumn(
                          context.translate('footer_quick_links'),
                          quickLinks,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 2,
                        child: _buildLinksColumn(
                          context.translate('footer_policies'),
                          policyLinks,
                        ),
                      ),
                    ],
                  );
                } else {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBrandColumn(context),
                      const SizedBox(height: 32),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildLinksColumn(
                              context.translate('footer_quick_links'),
                              quickLinks,
                            ),
                          ),
                          Expanded(
                            child: _buildLinksColumn(
                              context.translate('footer_policies'),
                              policyLinks,
                            ),
                          ),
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
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            child: Text(
              'جميع الحقوق محفوظة © 2026 لشركة ${ClinicIdentity.nameEn} | ${ClinicIdentity.phone} | ${ClinicIdentity.email}',
              textAlign: TextAlign.center,
              style: TextStyle(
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

  Widget _buildBrandColumn(BuildContext context) {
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
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.pets_rounded,
                    color: Colors.white70,
                    size: 28,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ClinicIdentity.nameAr,
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 14,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    ClinicIdentity.nameEn,
                    style: TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 10,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          context.translate('footer_tagline'),
          style: const TextStyle(
            fontFamily: 'TajawalR',
            fontSize: 13,
            color: Colors.white54,
            height: 1.8,
          ),
        ),
      ],
    );
  }

  Widget _buildLinksColumn(
    String title,
    List<MapEntry<String, VoidCallback>> links,
  ) {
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
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _FooterLink(label: entry.key, onTap: entry.value),
          ),
        ),
      ],
    );
  }
}

class _FooterLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _FooterLink({required this.label, required this.onTap});

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            fontFamily: 'TajawalR',
            fontSize: 13,
            color: _hovered ? Colors.white : Colors.white54,
            decoration: _hovered ? TextDecoration.underline : TextDecoration.none,
          ),
          child: Text(widget.label),
        ),
      ),
    );
  }
}
