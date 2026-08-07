import 'dart:io';

import 'package:uuid/uuid.dart';

final uuidGen = Uuid();

class PlaceLocation {
  const PlaceLocation({
    required this.longitude,
    required this.latitude,
    required this.address,
    required this.zoom,
    required this.tileX,
    required this.tileY,
    required this.pixelX,
    required this.pixelY,
    required this.mapSnapshot,
  });

  final double longitude;
  final double latitude;
  final String address;
  final int zoom;
  final int tileX;
  final int tileY;
  final double pixelX;
  final double pixelY;
  final File mapSnapshot;
}

class FavoritePlace {
  FavoritePlace({
    required this.title,
    required this.image,
    required this.location,
    id,
  }) : id = id ?? uuidGen.v4();

  final String id;
  final String title;
  final File image;
  final PlaceLocation location;
}
