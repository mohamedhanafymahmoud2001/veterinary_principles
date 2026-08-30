import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';

class AboutUsSectionScreen extends StatefulWidget {
  final VoidCallback onBack;
  const AboutUsSectionScreen({super.key, required this.onBack});

  @override
  State<AboutUsSectionScreen> createState() => _AboutUsSectionScreenState();
}

class _AboutUsSectionScreenState extends State<AboutUsSectionScreen> {
  // Section data
  String _sectionTitle = 'قصة بدايتنا';
  String _description =
      'بدأت رحلتنا في عام 2017 بافتتاح أول عيادة بيطرية في حفر الباطن. وبناءً على هذا الأساس، توسعنا في عام 2019 بعيادة مخصصة للحيوانات الكبيرة، بما في ذلك الإبل والخيول. في عام 2020، أطلقنا بفخر عيادتنا للحيوانات الصغيرة لتلبية الاحتياجات المتزايدة لأصحاب الحيوانات الأليفة. بحلول عام 2022، أنشأنا أول مختبر بيطري في حفر الباطن، مما رفع مستوى الرعاية التشخيصية في المنطقة. ومؤخراً، في عام 2024، افتتحنا مركزاً متميزاً لرياء الإبل، مواصلين التزامنا بتطوير الخدمات البيطرية ورعاية الحيوانات في المنطقة الشرقية.';
  String _imageAsset = 'assets/images/center.png';

  void _showEditDialog() {
    final titleCtrl = TextEditingController(text: _sectionTitle);
    final descCtrl = TextEditingController(text: _description);
    String currentImage = _imageAsset;

    final List<String> mockImages = [
      'assets/images/center.png',
      'assets/images/center2.png',
      'assets/images/Article.png',
    ];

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
                maxWidth: 560,
                maxHeight: MediaQuery.of(context).size.height * 0.9,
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
                          'فقرة تعرف علينا :',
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
                            setState(() {
                              _sectionTitle = titleCtrl.text.trim();
                              _description = descCtrl.text.trim();
                              _imageAsset = currentImage;
                            });
                            Navigator.of(ctx).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F6224),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('تعديل',
                              style: TextStyle(fontFamily: 'TajawalM', fontSize: 13)),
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
                          // Title field
                          _buildLabel('عنوان الفقرة :'),
                          const SizedBox(height: 8),
                          _buildTextField(titleCtrl, 'مثال: قصة بدايتنا'),
                          const SizedBox(height: 18),

                          // Image section
                          _buildLabel('صور الفقرة :'),
                          const SizedBox(height: 10),
                          // Display current image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              currentImage,
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                height: 180,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE5E7EB),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.image, size: 48, color: AppColors.textGray),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Image picker row
                          Wrap(
                            spacing: 8,
                            children: mockImages.map((img) {
                              final isSelected = img == currentImage;
                              return GestureDetector(
                                onTap: () => setDlgState(() => currentImage = img),
                                child: Container(
                                  width: 56,
                                  height: 56,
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
                          const SizedBox(height: 18),

                          // Description field
                          _buildLabel('وصف الفقرة :'),
                          const SizedBox(height: 8),
                          _buildTextField(descCtrl, 'أدخل وصف الفقرة هنا...', maxLines: 6),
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

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'TajawalM',
        fontSize: 12.5,
        color: Colors.red[800] ?? AppColors.primary,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint,
      {int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9FB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: TextField(
        controller: ctrl,
        textDirection: TextDirection.rtl,
        maxLines: maxLines,
        style: const TextStyle(
            fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textDark),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
              fontFamily: 'TajawalR', fontSize: 12, color: AppColors.textGray),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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

          // ── Content Preview ──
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
                              onTap: _showEditDialog,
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
                                    Text(
                                      'تعديل',
                                      style: TextStyle(
                                          fontFamily: 'TajawalM',
                                          fontSize: 13,
                                          color: Colors.white),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Section title
                            const Text(
                              'فقرة تعرف علينا :',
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

                        // Section title preview
                        Text(
                          _sectionTitle,
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 14,
                            color: Colors.red[800] ?? AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.right,
                        ),
                        const SizedBox(height: 14),

                        // Image preview
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            _imageAsset,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 200,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5E7EB),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.image,
                                  size: 48, color: AppColors.textGray),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Description preview
                        Text(
                          _description,
                          style: const TextStyle(
                            fontFamily: 'TajawalR',
                            fontSize: 12.5,
                            color: AppColors.textDark,
                            height: 1.8,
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
            'فقرة تعرف علينا',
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
