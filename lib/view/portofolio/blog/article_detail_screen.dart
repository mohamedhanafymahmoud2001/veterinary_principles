import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:veterinary_principles/compnanet/app_colors.dart';
import 'package:veterinary_principles/compnanet/app_footer.dart';
import 'package:veterinary_principles/compnanet/app_navbar.dart';
import 'package:veterinary_principles/prov/website_settings_provider.dart';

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
  bool _localSaved = false;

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

  WebsiteSettingsProvider? _maybeWebProv(BuildContext context) {
    try {
      return context.watch<WebsiteSettingsProvider>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  void _navigateBack() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      nav.pushReplacementNamed('/blog');
    }
  }

  Future<void> _shareArticle() async {
    final text = '${widget.article.title}\n\n${widget.article.body}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'تم نسخ نص المقالة للمشاركة بنجاح',
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'TajawalM', color: AppColors.white),
        ),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _toggleSave() {
    try {
      final webProv = context.read<WebsiteSettingsProvider>();
      webProv.toggleBookmark(widget.article.title);
      final savedNow = webProv.isBookmarked(widget.article.title);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            savedNow ? 'تم حفظ المقالة في المفضلة' : 'تمت إزالة المقالة من المفضلة',
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'TajawalM', color: AppColors.white),
          ),
          backgroundColor: AppColors.primary,
        ),
      );
    } on ProviderNotFoundException {
      setState(() => _localSaved = !_localSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final webProv = _maybeWebProv(context);
    final isSaved = webProv?.isBookmarked(widget.article.title) ?? _localSaved;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const AppNavbar(currentIndex: 3),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeroImage(),
                  _buildContent(isSaved),
                  const AppFooter(),
                ],
              ),
            ),
          ),
        ],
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
        PositionedDirectional(
          top: 16,
          end: 16,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: _navigateBack,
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

  Widget _buildContent(bool isSaved) {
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
                style: const TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 15,
                  color: AppColors.textDark,
                  height: 2.0,
                ),
              ),
              const SizedBox(height: 40),
              const Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE)),
              const SizedBox(height: 24),
              // Share / Save / Back Row
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _actionBtn(
                        icon: Icons.share_outlined,
                        label: 'مشاركة',
                        onTap: _shareArticle,
                      ),
                      const SizedBox(width: 12),
                      _actionBtn(
                        icon: isSaved ? Icons.bookmark : Icons.bookmark_border_outlined,
                        label: isSaved ? 'تم الحفظ' : 'حفظ',
                        active: isSaved,
                        onTap: _toggleSave,
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: _navigateBack,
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

  Widget _actionBtn({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool active = false,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? AppColors.primary.withValues(alpha: 0.1)
                : AppColors.inputBackground,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: active ? AppColors.primary : const Color(0xFFE0E0E0),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: active ? AppColors.primary : AppColors.textGray,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontFamily: active ? 'TajawalM' : 'TajawalR',
                  fontSize: 12,
                  color: active ? AppColors.primary : AppColors.textGray,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
