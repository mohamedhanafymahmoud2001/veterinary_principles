import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:url_launcher/url_launcher.dart';
import '../core/clinic_identity.dart';

@JS('Blob')
extension type _JSBlob._(JSObject _) implements JSObject {
  external factory _JSBlob(JSArray<JSAny> blobParts, _JSBlobPropertyBag options);
}

extension type _JSBlobPropertyBag._(JSObject _) implements JSObject {
  external factory _JSBlobPropertyBag({String type});
}

@JS('URL.createObjectURL')
external String _createObjectURL(JSObject blob);

@JS('URL.revokeObjectURL')
external void _revokeObjectURL(String url);

@JS('document.createElement')
external JSObject _createElement(String tagName);

@JS('document.body.appendChild')
external void _appendChild(JSObject node);

@JS('document.body.removeChild')
external void _removeChild(JSObject node);

extension type _HTMLAnchorElement._(JSObject _) implements JSObject {
  external set href(String value);
  external set download(String value);
  external void click();
}

Future<String> saveAndOpenLabFile({
  required String fileName,
  required String content,
  required String mimeType,
  bool openFile = false,
}) async {
  final safeName = SafeCast.sanitizeFileName(fileName, fallback: 'export.txt');
  final isCsv = mimeType.toLowerCase().contains('csv') || safeName.toLowerCase().endsWith('.csv');
  final payload = (isCsv && !content.startsWith('\uFEFF')) ? '\uFEFF$content' : content;
  final bytes = Uint8List.fromList(utf8.encode(payload));
  final normalizedMime = mimeType.toLowerCase().contains('charset=')
      ? mimeType
      : '$mimeType;charset=utf-8';
  final blob = _JSBlob(
    <JSAny>[bytes.toJS].toJS,
    _JSBlobPropertyBag(type: normalizedMime),
  );
  final blobUrl = _createObjectURL(blob);
  try {
    final anchor = _HTMLAnchorElement._(_createElement('a'));
    anchor.href = blobUrl;
    if (openFile) {
      try {
        final launched = await launchUrl(
          Uri.parse(blobUrl),
          webOnlyWindowName: '_blank',
        );
        if (!launched) {
          anchor.download = safeName;
          _appendChild(anchor);
          anchor.click();
          _removeChild(anchor);
        }
      } catch (_) {
        anchor.download = safeName;
        _appendChild(anchor);
        anchor.click();
        _removeChild(anchor);
      }
    } else {
      anchor.download = safeName;
      _appendChild(anchor);
      anchor.click();
      _removeChild(anchor);
    }
  } finally {
    // Allow browser download/tab pickup (including print preview) before revoking.
    Future<void>.delayed(const Duration(seconds: 60), () {
      _revokeObjectURL(blobUrl);
    });
  }
  return 'web-download://$safeName';
}
