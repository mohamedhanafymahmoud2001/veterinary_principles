import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import '../core/clinic_identity.dart';

Future<String> saveAndOpenLabFile({
  required String fileName,
  required String content,
  required String mimeType,
  bool openFile = false,
}) async {
  final safeName = SafeCast.sanitizeFileName(fileName, fallback: 'export.txt');
  final isCsv = mimeType.toLowerCase().contains('csv') || safeName.toLowerCase().endsWith('.csv');
  final payload = (isCsv && !content.startsWith('\uFEFF')) ? '\uFEFF$content' : content;
  final baseMime = mimeType.split(';').first.trim();
  if (openFile) {
    try {
      final uri = Uri.dataFromString(
        payload,
        mimeType: baseMime.isEmpty ? 'text/plain' : baseMime,
        encoding: utf8,
      );
      await launchUrl(uri);
    } catch (_) {
      // Non-fatal on headless/unsupported targets
    }
  }
  return 'web-memory://$safeName';
}
