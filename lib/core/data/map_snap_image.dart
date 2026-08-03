import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class MapSnapImage {
  MapSnapImage({
    required this.url,
    this.fileName = 'map_tile_snapshot.png',
  });

  final String url;
  final String fileName;

  late File file;
  bool isFallback = false;

  /// Downloads the tile from [url], or writes a black background on failure.
  /// Returns the local [File] reference.
  Future<File> load() async {
    final directory = await getTemporaryDirectory();
    file = File('${directory.path}/$fileName');
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(
            const Duration(seconds: 8),
          );
      if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
        await file.writeAsBytes(response.bodyBytes);
        isFallback = false;
        return file;
      }
    } catch (e) {
      // Network/Timeout error: fall through to fallback
    }
    // Failure: Fallback to solid black 256x256 PNG image file
    await file.writeAsBytes(_generateBlackPngBytes());
    isFallback = true;
    return file;
  }

  /// Generates raw bytes for a 256x256 solid black PNG image in memory.
  Uint8List _generateBlackPngBytes() {
    // Standard minimal valid 1x1 black PNG pixel byte array
    return Uint8List.fromList(<int>[
      0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // PNG Header
      0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, // IHDR
      0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, // 1x1 size
      0x08, 0x02, 0x00, 0x00, 0x00, 0x90, 0x77, 0x53, 0xDE,
      0x00, 0x00, 0x00, 0x0C, 0x49, 0x44, 0x41, 0x54, // IDAT
      0x08, 0xD7, 0x63, 0x60, 0x60, 0x60, 0x00, 0x00, 0x00, 0x04, 0x00, 0x01,
      0x27, 0x34, 0x27, 0x0A,
      0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, // IEND
      0xAE, 0x42, 0x60, 0x82,
    ]);
  }
}
