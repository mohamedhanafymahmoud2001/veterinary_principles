import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';

class ServicesDialog extends StatefulWidget {
  final List<Map<String, String>> services;
  final Function(List<Map<String, String>> updatedServices) onSave;

  const ServicesDialog({
    super.key,
    required this.services,
    required this.onSave,
  });

  @override
  State<ServicesDialog> createState() => _ServicesDialogState();
}

class _ServicesDialogState extends State<ServicesDialog> {
  late List<TextEditingController> _titleControllers;
  late List<TextEditingController> _descControllers;

  @override
  void initState() {
    super.initState();
    _titleControllers = [];
    _descControllers = [];

    // Ensure we have at least 3 items to match the mockup
    for (int i = 0; i < 3; i++) {
      String title = '';
      String desc = '';
      if (i < widget.services.length) {
        title = widget.services[i]['title'] ?? '';
        desc = widget.services[i]['description'] ?? '';
      }
      _titleControllers.add(TextEditingController(text: title));
      _descControllers.add(TextEditingController(text: desc));
    }
  }

  @override
  void dispose() {
    for (var ctrl in _titleControllers) {
      ctrl.dispose();
    }
    for (var ctrl in _descControllers) {
      ctrl.dispose();
    }
    super.dispose();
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
                      'الخدمات المقدمة :',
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
                        final List<Map<String, String>> updated = [];
                        for (int i = 0; i < 3; i++) {
                          updated.add({
                            'title': _titleControllers[i].text,
                            'description': _descControllers[i].text,
                          });
                        }
                        widget.onSave(updated);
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
                      for (int i = 0; i < 3; i++) ...[
                        // Section Header / Label for Service i
                        _buildLabel('عنوان الفقرة ${i + 1} :'),
                        const SizedBox(height: 8),
                        _buildTextField(_titleControllers[i], 'أدخل عنوان الخدمة...'),
                        const SizedBox(height: 14),

                        _buildLabel('وصف الفقرة ${i + 1} :'),
                        const SizedBox(height: 8),
                        _buildTextField(_descControllers[i], 'أدخل وصف الخدمة...', maxLines: 3),
                        
                        if (i < 2) const SizedBox(height: 24),
                      ],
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
}
