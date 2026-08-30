import 'package:flutter/material.dart';
import 'package:veterinary_principles/compnanet/app_colors.dart';
import 'package:veterinary_principles/compnanet/app_footer.dart';
import 'package:veterinary_principles/compnanet/app_navbar.dart';

// ─────────────────────────────────────────────
// Article Detail Data Model
// ─────────────────────────────────────────────
class ArticleDetailData {
  final String image;
  final String title;
  final String date;
  final String body;

  const ArticleDetailData({
    required this.image,
    required this.title,
    required this.date,
    required this.body,
  });
}

// ─────────────────────────────────────────────
// Article Detail Screen
// ─────────────────────────────────────────────
class ArticleDetailScreen extends StatefulWidget {
  final ArticleDetailData article;

  const ArticleDetailScreen({super.key, required this.article});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut));
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            const AppNavbar(currentIndex: 3),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Hero Image
                    _buildHeroImage(),
                    // Article Content
                    _buildContent(),
                    const AppFooter(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroImage() {
    return Stack(
      children: [
        // Full-width image
        SizedBox(
          width: double.infinity,
          height: 380,
          child: Image.asset(
            widget.article.image,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 380,
              color: AppColors.inputBackground,
              child: const Center(
                child: Icon(Icons.image_outlined, size: 80, color: AppColors.textGray),
              ),
            ),
          ),
        ),
        // Dark gradient overlay
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.65),
                ],
              ),
            ),
          ),
        ),
        // Back button
        Positioned(
          top: 16,
          left: 16,
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
              ),
              child: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
            ),
          ),
        ),
        // Title on image
        Positioned(
          bottom: 32,
          right: 32,
          left: 32,
          child: FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      widget.article.date,
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.article.title,
                    style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return FadeTransition(
      opacity: _fadeAnim,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Article body text
              Text(
                widget.article.body,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 15,
                  color: AppColors.textDark,
                  height: 2.0,
                ),
              ),
              const SizedBox(height: 40),
              // Divider
              const Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE)),
              const SizedBox(height: 24),
              // Share / Back Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Share
                  Row(
                    children: [
                      _actionBtn(Icons.share_outlined, 'مشاركة'),
                      const SizedBox(width: 12),
                      _actionBtn(Icons.bookmark_border_outlined, 'حفظ'),
                    ],
                  ),
                  // Back to blog
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_forward_ios, size: 13, color: AppColors.primary),
                    label: const Text(
                      'العودة للمقالات',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionBtn(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.textGray),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 12,
              color: AppColors.textGray,
            ),
          ),
        ],
      ),
    );
  }
}
