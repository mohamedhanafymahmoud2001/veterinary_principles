import 'package:flutter/material.dart';

import '../../../models/lab_models.dart';
import '../erp_shared_widgets.dart';

/// Only metadata may be prefilled. The actual reading must be entered separately.
Future<TestResultParameter?> showMeasuredResultDialog(
  BuildContext context, {
  String? code,
  String? nameAr,
  String? nameEn,
  String? unitLabel,
}) {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(text: code);
  final reading = TextEditingController();
  final unit = TextEditingController(text: unitLabel);
  return showDialog<TestResultParameter>(
    context: context,
    builder: (dialogContext) => ErpManagedControllers(
      controllers: [name, reading, unit],
      child: AlertDialog(
        scrollable: true,
        title: const Text('إدخال نتيجة مقاسة'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                readOnly: code != null,
                decoration: const InputDecoration(labelText: 'اسم البند أو كوده'),
                validator: (value) => value?.trim().isNotEmpty == true ? null : 'أدخل اسم البند',
              ),
              TextFormField(
                controller: reading,
                decoration: const InputDecoration(labelText: 'القيمة الرقمية أو الوصف الفعلي'),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  final number = double.tryParse(normalizeAsciiDigits(text));
                  return text.isEmpty || (number != null && !number.isFinite) ? 'أدخل نتيجة صالحة' : null;
                },
              ),
              TextFormField(controller: unit, decoration: const InputDecoration(labelText: 'الوحدة عند وجودها')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('تراجع')),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              final title = name.text.trim();
              final value = double.tryParse(normalizeAsciiDigits(reading.text.trim()));
              Navigator.pop(dialogContext, TestResultParameter(
                code: title.toUpperCase(),
                nameAr: nameAr ?? title,
                nameEn: nameEn ?? title,
                value: value ?? 0,
                textResult: value == null ? reading.text.trim() : null,
                unit: unit.text.trim(),
                minRef: 0,
                maxRef: 0,
              ));
            },
            child: const Text('حفظ النتيجة'),
          ),
        ],
      ),
    ),
  );
}
