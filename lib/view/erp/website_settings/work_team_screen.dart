import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/website_settings_provider.dart';

class WorkTeamScreen extends StatefulWidget {
  final VoidCallback onBack;
  const WorkTeamScreen({super.key, required this.onBack});

  @override
  State<WorkTeamScreen> createState() => _WorkTeamScreenState();
}

class _WorkTeamScreenState extends State<WorkTeamScreen> {
  final List<String> _mockImages = [
    'assets/images/center.png',
    'assets/images/center2.png',
    'assets/images/Article.png',
  ];

  void _showEditDialog(WebsiteSettingsProvider webProv) {
    String currentImage = webProv.teamImage;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setDlgState) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              constraints: BoxConstraints(
                maxWidth: 520,
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Header ──
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          icon: const Icon(Icons.close, size: 18, color: AppColors.textGray),
                          style: IconButton.styleFrom(
                            backgroundColor: const Color(0xFFF4F6F8),
                            minimumSize: const Size(32, 32),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'صورة فريق العمل :',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 14,
                            color: AppColors.textDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: () {
                            webProv.updateTeamImage(currentImage);
                            Navigator.of(ctx).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F6224),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('تعديل',
                              style:
                                  TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFE5E7EB)),

                  // ── Body ──
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Image label
                          Text(
                            'صور الفقرة :',
                            style: TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 12.5,
                              color: Colors.red[800] ?? AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Main image display
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(
                              currentImage,
                              height: 220,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                height: 220,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE5E7EB),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.groups,
                                    size: 64, color: AppColors.textGray),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Thumbnails picker
                          Wrap(
                            spacing: 8,
                            children: _mockImages.map((img) {
                              final isSelected = img == currentImage;
                              return GestureDetector(
                                onTap: () =>
                                    setDlgState(() => currentImage = img),
                                child: Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isSelected
                                          ? (Colors.red[800] ?? AppColors.primary)
                                          : const Color(0xFFE5E7EB),
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(7),
                                    child: Image.asset(img,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => const Icon(
                                              Icons.image,
                                              size: 24,
                                              color: AppColors.textGray,
                                            )),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final webProv = context.watch<WebsiteSettingsProvider>();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          // ── Top Bar ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            color: Colors.white,
            child: _buildBreadcrumb(),
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),

          // ── Content ──
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Preview Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Header row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Edit button
                            GestureDetector(
                              onTap: () => _showEditDialog(webProv),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.red[800] ?? AppColors.primary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.edit_outlined,
                                        size: 14, color: Colors.white),
                                    SizedBox(width: 4),
                                    Text('تعديل',
                                        style: TextStyle(
                                            fontFamily: 'TajawalM',
                                            fontSize: 13,
                                            color: Colors.white)),
                                  ],
                                ),
                              ),
                            ),
                            // Section title
                            const Text(
                              'صورة فريق العمل :',
                              style: TextStyle(
                                fontFamily: 'TajawalM',
                                fontSize: 15,
                                color: AppColors.textDark,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(color: Color(0xFFE5E7EB)),
                        const SizedBox(height: 16),

                        // Team image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            webProv.teamImage,
                            height: 240,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 240,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5E7EB),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.groups,
                                  size: 64, color: AppColors.textGray),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'انقر على "تعديل" لتغيير صورة فريق العمل',
                          style: TextStyle(
                            fontFamily: 'TajawalR',
                            fontSize: 12,
                            color: AppColors.textGray,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreadcrumb() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: widget.onBack,
            child: const Icon(Icons.home_outlined, size: 15, color: AppColors.textGray),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
          ),
          GestureDetector(
            onTap: widget.onBack,
            child: const Text('الإدارة العامة',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textGray)),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
          ),
          GestureDetector(
            onTap: widget.onBack,
            child: const Text('الموقع التعريفي',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textGray)),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
          ),
          GestureDetector(
            onTap: widget.onBack,
            child: const Text('إعدادات الصفحة التعريفية',
                style: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textGray)),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
          ),
          Text(
            'فريق العمل',
            style: TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 12.5,
              color: Colors.red[800] ?? AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
