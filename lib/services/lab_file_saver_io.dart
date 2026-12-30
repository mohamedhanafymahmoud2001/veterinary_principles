import 'dart:convert';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import '../core/clinic_identity.dart';

Future<String> saveAndOpenLabFile({
  required String fileName,
  required String content,
  required String mimeType,
  bool openFile = false,
}) async {
  final dir = Directory('${Directory.systemTemp.path}${Platform.pathSeparator}vet_lab_exports');
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  final safeName = SafeCast.sanitizeFileName(fileName, fallback: 'export.txt');
  final file = File('${dir.path}${Platform.pathSeparator}$safeName');
  final isCsv = mimeType.toLowerCase().contains('csv') || safeName.toLowerCase().endsWith('.csv');
  final payload = (isCsv && !content.startsWith('\uFEFF')) ? '\uFEFF$content' : content;
  await file.writeAsString(payload, encoding: utf8, flush: true);
  if (openFile) {
    try {
      await launchUrl(
        Uri.file(file.path),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      // Ignore desktop/mobile opener absence so export path is still returned cleanly.
    }
  }
  return file.path;
}
