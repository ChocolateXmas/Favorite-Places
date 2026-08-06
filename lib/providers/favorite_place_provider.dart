import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:favorite_places/models/favorite_place_model.dart';
import 'package:path_provider/path_provider.dart' as syspath;
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart' as sql;
import 'package:sqflite/sql.dart';

Future<sql.Database> _getDatabase() async {
  final dbPath = await sql.getDatabasesPath();
  return await sql.openDatabase(
    path.join(dbPath, ''),
    onCreate: (db, version) {
      return db.execute(
        'CREATE TABLE user_places('
        'id TEXT PRIMARY KEY, '
        'title TEXT, '
        'image TEXT,'
        'lat REAL,'
        'lan REAL,'
        'address TEXT,'
        'mapImage TEXT)',
      );
    },
    version: 1,
  );
}

class FavoritePlaceItemNotifier extends Notifier<List<FavoritePlace>> {
  @override
  List<FavoritePlace> build() {
    return [];
  }

  void loadPlaces() async {
    final db = await _getDatabase();
    db.query('user_places');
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
    // SQL DB Connection
    final db = await _getDatabase();
    db.insert('user_places', {
      'id': newPlace.id,
      'title': newPlace.title,
      'image:': newPlace.image.path,
      'lat': newPlace.location.latitude,
      'lan': newPlace.location.longitude,
      'address': newPlace.location.address,
      'mapImage': newPlace.location.mapSnapshot.path,
    });
    state = [...state, newPlace];
  }
}

final favoritePlaceProvider =
    NotifierProvider<FavoritePlaceItemNotifier, List<FavoritePlace>>(
      FavoritePlaceItemNotifier.new,
    );
