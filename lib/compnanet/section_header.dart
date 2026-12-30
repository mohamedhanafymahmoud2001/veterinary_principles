import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/clinic_identity.dart';
import 'app_colors.dart';
import 'animated_section.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Color titleColor;
  final Color subtitleColor;
  final Duration animationDelay;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.titleColor = AppColors.textDark,
    this.subtitleColor = AppColors.textGray,
    this.animationDelay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSection(
      delay: animationDelay,
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: titleColor,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 15,
                color: subtitleColor,
                height: 1.6,
              ),
            ),
          ],
          const SizedBox(height: 8),
          // Decorative underline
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
    );
  }
}

/// A section with colored background for CTA banners.
class CtaBanner extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String backgroundImage;
  final List<CtaContactItem> contacts;

  const CtaBanner({
    super.key,
    required this.title,
    this.subtitle,
    required this.backgroundImage,
    required this.contacts,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primary,
        image: DecorationImage(
          image: AssetImage(backgroundImage),
          fit: BoxFit.cover,
          onError: (_, __) {},
          colorFilter: ColorFilter.mode(
            AppColors.primary.withValues(alpha: 0.75),
            BlendMode.multiply,
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 32),
        child: Column(
          children: [
            AnimatedSection(
              child: Column(
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      subtitle!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 24,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: contacts.asMap().entries.map((entry) {
                return AnimatedSection(
                  delay: Duration(milliseconds: 100 * entry.key),
                  child: _CtaContactCard(item: entry.value),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class CtaContactItem {
  final String label;
  final String value;
  final IconData icon;
  CtaContactItem({required this.label, required this.value, required this.icon});
}

class _CtaContactCard extends StatelessWidget {
  final CtaContactItem item;
  const _CtaContactCard({required this.item});

  Future<void> _onTap(BuildContext context) async {
    final trimmed = item.value.trim();
    final Uri uri = trimmed.contains('@')
        ? Uri(scheme: 'mailto', path: trimmed)
        : Uri(scheme: 'tel', path: trimmed.replaceAll(RegExp(r'[^0-9+]'), ''));
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.label}: $trimmed', style: const TextStyle(fontFamily: 'TajawalM')),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.label}: $trimmed', style: const TextStyle(fontFamily: 'TajawalM')),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: InkWell(
        onTap: () => _onTap(context),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24),
          ),
          child: Column(
            children: [
              Icon(item.icon, color: Colors.white, size: 22),
              const SizedBox(height: 6),
              Text(
                item.label,
                style: const TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
              Text(
                item.value,
                style: const TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

List<CtaContactItem> buildCtaContacts({List<Map<String, String>>? liveContacts}) {
  if (liveContacts != null && liveContacts.isNotEmpty) {
    return liveContacts.map((c) {
      final type = (c['type'] ?? '').toLowerCase();
      final label = (c['label'] ?? c['title'] ?? c['type'] ?? 'تواصل معنا').trim();
      final value = (c['value'] ?? c['url'] ?? '').trim();
      final icon = type.contains('mail') || value.contains('@')
          ? Icons.email_outlined
          : (type.contains('web') || value.startsWith('http')
              ? Icons.language_outlined
              : Icons.phone);
      return CtaContactItem(label: label, value: value, icon: icon);
    }).where((item) => item.value.isNotEmpty).toList();
  }
  return [
    for (final branch in ClinicIdentity.branchDirectory)
      CtaContactItem(
        label: branch['name'] ?? ClinicIdentity.mainBranchName,
        value: branch['phone'] ?? ClinicIdentity.phone,
        icon: Icons.phone,
      ),
    CtaContactItem(
      label: 'البريد الإلكتروني الرسمي',
      value: ClinicIdentity.email,
      icon: Icons.email_outlined,
    ),
  ];
}
