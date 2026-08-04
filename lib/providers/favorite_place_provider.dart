import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:favorite_places/models/favorite_place_model.dart';
import 'package:path_provider/path_provider.dart' as syspath;
import 'package:path/path.dart' as path;

class FavoritePlaceItemNotifier extends Notifier<List<FavoritePlace>> {
  @override
  List<FavoritePlace> build() {
    return [];
  }

  void addPlace(
    String title,
    File image,
    PlaceLocation placeLocation,
  ) async {
    final appDir = await syspath.getApplicationDocumentsDirectory();
    // place's image:
    final placeImgFileName = path.basename(image.path);
    final placeCopiedImage = await image.copy(
      '${appDir.path}/$placeImgFileName',
    );
    // location's map snapshot image:
    final mapImgFileName = path.basename(placeLocation.mapSnapshot.path);
    final mapCopiedImage = await placeLocation.mapSnapshot.copy(
      '${appDir.path}/$mapImgFileName',
    );
    final PlaceLocation newPlaceLocation = PlaceLocation(
      longitude: placeLocation.longitude,
      latitude: placeLocation.latitude,
      address: placeLocation.address,
      zoom: placeLocation.zoom,
      tileX: placeLocation.tileX,
      tileY: placeLocation.tileY,
      pixelX: placeLocation.pixelX,
      pixelY: placeLocation.pixelY,
      mapSnapshot: mapCopiedImage, // new Image location
    );
    // finally create a new object using both copied images into our app's path
    final newPlace = FavoritePlace(
      title: title,
      image: placeCopiedImage,
      location: newPlaceLocation,
    );
    state = [...state, newPlace];
  }
}

final favoritePlaceProvider =
    NotifierProvider<FavoritePlaceItemNotifier, List<FavoritePlace>>(
      FavoritePlaceItemNotifier.new,
    );
