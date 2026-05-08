import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

class ImageUtils {
  /// Encode Uint8List image bytes to base64 string
  static String bytesToBase64(Uint8List bytes) {
    return base64Encode(bytes);
  }

  /// Decode base64 string to Uint8List
  static Uint8List base64ToBytes(String base64Str) {
    // Handle data URI format: "data:image/jpeg;base64,..."
    if (base64Str.contains(',')) {
      base64Str = base64Str.split(',').last;
    }
    return base64Decode(base64Str);
  }

  /// Resize image bytes to max width, returns base64 string
  static Future<String> resizeAndEncodeBase64(Uint8List bytes, {int maxWidth = 800}) async {
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: maxWidth,
    );
    final frame = await codec.getNextFrame();
    final byteData = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return base64Encode(bytes);
    return base64Encode(byteData.buffer.asUint8List());
  }
}
