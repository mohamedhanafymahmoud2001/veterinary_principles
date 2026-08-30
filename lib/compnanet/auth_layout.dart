import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'branding_card.dart';

class AuthLayout extends StatelessWidget {
  final Widget child;
  final String brandingTitle;
  final String brandingDescription;
  final bool showBackButton;
  final VoidCallback? onBackTap;
  final bool showSmallLogo;

  const AuthLayout({
    super.key,
    required this.child,
    required this.brandingTitle,
    required this.brandingDescription,
    this.showBackButton = true,
    this.onBackTap,
    this.showSmallLogo = true,
  });

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final bool isWide = size.width >= 850;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: isWide
            ? _buildWidescreenLayout(context, size)
            : _buildMobileLayout(context, size),
      ),
    );
  }

  Widget _buildWidescreenLayout(BuildContext context, Size size) {
    return Row(
      children: [
        // Form side (Left side, takes 55%)
        Expanded(
          flex: 55,
          child: Stack(
            children: [
              // Top-left small logo
              if (showSmallLogo)
                Positioned(
                  top: 24,
                  left: 24,
                  child: Container(
                     width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withValues(alpha: 0.05),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.pets, color: AppColors.primary),
                      ),
                    ),
                  ),
                ),
              // Top-right back button
              if (showBackButton)
                Positioned(
                  top: 24,
                  right: 24,
                  child: _buildBackButton(context),
                ),
              // Center Form Content
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
                    child: child,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Branding Card side (Right side, takes 45%)
        Expanded(
          flex: 45,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: BrandingCard(
              title: brandingTitle,
              description: brandingDescription,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context, Size size) {
    return Stack(
      children: [
        // Top Bar containing small logo and back button
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 80,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (showSmallLogo)
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(shape: BoxShape.circle),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.pets, color: AppColors.primary),
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 40),
                if (showBackButton)
                  _buildBackButton(context)
                else
                  const SizedBox(width: 40),
              ],
            ),
          ),
        ),

        // Scrollable content starting below top bar
        Positioned.fill(
          top: 80,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      margin: const EdgeInsets.only(bottom: 24),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.black.withValues(alpha: 0.06),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBackButton(BuildContext context) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    return InkWell(
      onTap: onBackTap ?? () => Navigator.of(context).pop(),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.buttonBackground,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.black.withValues(alpha: 0.03)),
        ),
        child: Icon(
          isRtl ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
          size: 16,
          color: AppColors.textLightGray,
        ),
      ),
    );
  }
}
