import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';

class AboutCompanyDialog extends StatefulWidget {
  final String title;
  final String description;
  final int animalsCount;
  final int yearsExperience;
  final List<String> images;
  final Function(String title, String description, int animalsCount, int yearsExperience, List<String> images) onSave;

  const AboutCompanyDialog({
    super.key,
    required this.title,
    required this.description,
    required this.animalsCount,
    required this.yearsExperience,
    required this.images,
    required this.onSave,
  });

  @override
  State<AboutCompanyDialog> createState() => _AboutCompanyDialogState();
}

class _AboutCompanyDialogState extends State<AboutCompanyDialog> {
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _animalsCtrl;
  late TextEditingController _yearsCtrl;
  late List<String> _currentImages;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.title);
    _descCtrl = TextEditingController(text: widget.description);
    _animalsCtrl = TextEditingController(text: widget.animalsCount.toString());
    _yearsCtrl = TextEditingController(text: widget.yearsExperience.toString());
    _currentImages = List.from(widget.images);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _animalsCtrl.dispose();
    _yearsCtrl.dispose();
    super.dispose();
  }

  void _addMockImage() {
    final mockAssets = [
      'assets/images/center.png',
      'assets/images/center2.png',
      'assets/images/logo.png',
    ];
    for (var asset in mockAssets) {
      if (!_currentImages.contains(asset)) {
        setState(() {
          _currentImages.add(asset);
        });
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: Colors.white,
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          constraints: const BoxConstraints(maxWidth: 550, maxHeight: 680),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Dialog Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    // Close button
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textGray, size: 22),
                      onPressed: () => Navigator.of(context).pop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 8),
                    // Title
                    Text(
                      'نبذة عن الشركة :',
                      style: TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 14.5,
                        color: Colors.red[800] ?? AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    // Save Button
                    ElevatedButton(
                      onPressed: () {
                        widget.onSave(
                          _titleCtrl.text,
                          _descCtrl.text,
                          int.tryParse(_animalsCtrl.text) ?? widget.animalsCount,
                          int.tryParse(_yearsCtrl.text) ?? widget.yearsExperience,
                          _currentImages,
                        );
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F6224),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      ),
                      child: const Text(
                        'تعديل',
                        style: TextStyle(
                          fontFamily: 'TajawalM',
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),

              // Dialog Body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      _buildLabel('عنوان الفقرة :'),
                      const SizedBox(height: 8),
                      _buildTextField(_titleCtrl, 'عنوان الفقرة'),
                      const SizedBox(height: 18),

                      // Description
                      _buildLabel('وصف الفقرة :'),
                      const SizedBox(height: 8),
                      _buildTextField(_descCtrl, 'وصف الفقرة', maxLines: 5),
                      const SizedBox(height: 18),

                      // Images
                      _buildLabel('صور الفقرة :'),
                      const SizedBox(height: 10),
                      _buildImagesSection(),
                      const SizedBox(height: 18),

                      // Registered Animals Count
                      _buildLabel('عدد الحيوانات المسجلة :'),
                      const SizedBox(height: 8),
                      _buildTextField(
                        _animalsCtrl,
                        'العدد',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 18),

                      // Years of Experience
                      _buildLabel('سنوات الخبرة :'),
                      const SizedBox(height: 8),
                      _buildTextField(
                        _yearsCtrl,
                        'السنوات',
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
              ),
            ],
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

  Widget _buildTextField(
    TextEditingController ctrl,
    String hint, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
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
        keyboardType: keyboardType,
        style: const TextStyle(
          fontFamily: 'TajawalR',
          fontSize: 13,
          color: AppColors.textDark,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: 'TajawalR',
            fontSize: 12,
            color: AppColors.textGray,
          ),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildImagesSection() {
    return SizedBox(
      height: 90,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ..._currentImages.map(
            (img) => Container(
              margin: const EdgeInsets.only(left: 10),
              width: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.asset(
                      img,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.image_outlined,
                        color: AppColors.textGray,
                        size: 28,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    left: 4,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _currentImages.remove(img);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white, size: 10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: _addMockImage,
            child: Container(
              width: 100,
              decoration: BoxDecoration(
                color: const Color(0xFFF9F9FB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: (Colors.red[800] ?? AppColors.primary).withValues(alpha: 0.3),
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    color: Colors.red[800] ?? AppColors.primary,
                    size: 24,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'إضافة صورة',
                    style: TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 10,
                      color: Colors.red[800] ?? AppColors.primary,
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
}
