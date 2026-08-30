import 'package:flutter/material.dart';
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
        image: DecorationImage(
          image: AssetImage(backgroundImage),
          fit: BoxFit.cover,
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

  @override
  Widget build(BuildContext context) {
    return Container(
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
    );
  }
}

List<CtaContactItem> buildCtaContacts() => [
  CtaContactItem(label: 'العيادة البيطرية', value: '+966 056021750', icon: Icons.phone),
  CtaContactItem(label: 'العيادة البيطرية - سامح الجنوب', value: '+966 094292070', icon: Icons.phone),
  CtaContactItem(label: 'العيادة البيطرية', value: '+966 0560217508', icon: Icons.phone),
  CtaContactItem(label: 'العيادة البيطرية - أبو آريز', value: '+966 056451847', icon: Icons.phone),
];
