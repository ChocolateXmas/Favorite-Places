import 'dart:math' as math;

class LocationKeys {
  const LocationKeys._();

  static const String kStreetNotFound = 'Address not found';

  static String getMapSnapshotURL(int tileX, int tileY, int zoom) {
    return 'https://cartodb-basemaps-a.global.ssl.fastly.net/rastertiles/voyager/$zoom/$tileX/$tileY.png';
  }

  /// gets double longitude & latitude & zoom level
  /// returns a Map\<String, dynamic\> of
  /// {
  ///    'tileX': (int),
  ///    'tileY': (int),
  ///    'pixelX': (double),
  ///    'pixelY': (double),
  /// }
  static Map<String, dynamic> getTileWithPixelOffset(
    double latitude,
    double longitude,
    int zoom,
  ) {
    final latRad = (latitude * math.pi) / 180.0;

    // 1. Bitwise shift: 1 << zoom is equivalent to 2^zoom as a pure int
    final n = 1 << zoom;

    // Exact fractional tile values
    final double exactX = ((longitude + 180.0) / 360.0) * n;
    // Standard Mercator Y formula using tan(pi/4 + lat/2) to avoid secant/log precision issues
    final double exactY =
        (1.0 - (math.log(math.tan(math.pi / 4 + latRad / 2)) / math.pi)) /
        2.0 *
        n;

    // Integer tile indices
    final int tileX = exactX.floor();
    final int tileY = exactY.floor();

    // Fractional part multiplied by 256 pixels gives the exact pixel position inside the tile
    final double pixelX = (exactX - tileX) * 256.0;
    final double pixelY = (exactY - tileY) * 256.0;

    return {
      'tileX': tileX,
      'tileY': tileY,
      'pixelX': pixelX,
      'pixelY': pixelY,
    };
  }
}
