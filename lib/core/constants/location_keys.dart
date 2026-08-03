class LocationKeys {
  const LocationKeys._();

  static const String streetNotFound = 'Address not found';

  static String getMapSnapshotURL(int tileX, int tileY, int zoom) {
    return 'https://cartodb-basemaps-a.global.ssl.fastly.net/light_all/$zoom/$tileX/$tileY.png';
  }
}
