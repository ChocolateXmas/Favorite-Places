import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:favorite_places/models/favorite_place_model.dart';
import 'package:path_provider/path_provider.dart' as syspath;
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart' as sql;

Future<sql.Database> _getDatabase() async {
  final dbPath = await sql.getDatabasesPath();
  final fullPath = path.join(dbPath, 'user_places.db');
  final db = await sql.openDatabase(
    fullPath,
    onCreate: (db, version) {
      return db.execute(
        'CREATE TABLE user_places('
        // FavoritePlace Outer Class
        'id TEXT PRIMARY KEY,'
        'title TEXT,'
        'image TEXT,'
        // PlaceLocation Inner Class
        'lat REAL,'
        'lan REAL,'
        'address TEXT,'
        'zoom INTEGER,'
        'tileX INTEGER,'
        'tileY INTEGER,'
        'pixelX REAL,'
        'pixelY REAL,'
        'mapImage TEXT)',
      );
    },
    version: 1,
  );
  return db;
}

class FavoritePlaceItemNotifier extends Notifier<List<FavoritePlace>> {
  @override
  List<FavoritePlace> build() {
    return [];
  }

  Future<void> loadPlaces() async {
    final db = await _getDatabase();
    final data = await db.query('user_places');
    final places = data
        .map(
          (row) => FavoritePlace(
            id: row['id'] as String,
            title: row['title'] as String,
            image: File(row['image'] as String),
            location: PlaceLocation(
              latitude: row['lat'] as double,
              longitude: row['lan'] as double,
              address: row['address'] as String,
              zoom: row['zoom'] as int,
              tileX: row['tileX'] as int,
              tileY: row['tileY'] as int,
              pixelX: row['pixelX'] as double,
              pixelY: row['pixelY'] as double,
              mapSnapshot: File(row['mapImage'] as String),
            ),
          ),
        )
        .toList();
    state = places;
  }

  void addPlace(String title, File image, PlaceLocation placeLocation) async {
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
      'image': newPlace.image.path,
      'lat': newPlace.location.latitude,
      'lan': newPlace.location.longitude,
      'address': newPlace.location.address,
      'zoom': newPlace.location.zoom,
      'tileX': newPlace.location.tileX,
      'tileY': newPlace.location.tileY,
      'pixelX': newPlace.location.pixelX,
      'pixelY': newPlace.location.pixelY,
      'mapImage': newPlace.location.mapSnapshot.path,
    });
    state = [...state, newPlace];
  }

  void removePlace(String id) async {
    final db = await _getDatabase();
    await db.delete('user_places', where: 'id = ?', whereArgs: [id]);
    state = [
      ...(state..removeWhere((item) => item.id == id.trim())),
    ];
  }

  void updatePlaceData(
    String id, {
    String? newTitle,
    File? newImage,
    PlaceLocation? newLocation,
  }) async {
    final tempPlaceItem = getItemByID(id);
    if (tempPlaceItem == null) return; // if ID doesn't exist, exit the function
    Map<String, dynamic> updatedData = {};
    if (newTitle != null) updatedData['title'] = newTitle;
    if (newImage != null) updatedData['image'] = newImage.path;
    if (newLocation != null) {
      updatedData['lat'] = newLocation.latitude;
      updatedData['lan'] = newLocation.longitude;
      updatedData['address'] = newLocation.address;
      updatedData['zoom'] = newLocation.zoom;
      updatedData['tileX'] = newLocation.tileX;
      updatedData['tileY'] = newLocation.tileY;
      updatedData['pixelX'] = newLocation.pixelX;
      updatedData['pixelY'] = newLocation.pixelY;
      updatedData['mapImage'] = newLocation.mapSnapshot.path;
    }
    if (updatedData.isEmpty) return;
    final db = await _getDatabase();
    await db.update(
      'user_places',
      updatedData,
      where: 'id = ?',
      whereArgs: [id],
    );
    // Refresh the State List with the freshly updated data of tempPlaceItem
    final tempIndex = state.indexOf(tempPlaceItem);
    state.remove(tempPlaceItem);
    state = [...state]
      ..insert(
        tempIndex,
        FavoritePlace(
          id: tempPlaceItem.id,
          title: (newTitle != null) ? newTitle : tempPlaceItem.title,
          image: (newImage != null) ? newImage : tempPlaceItem.image,
          location: (newLocation != null)
              ? newLocation
              : tempPlaceItem.location,
        ),
      );
  }

  /// Get Place Item by its ID, [FavoritePlace] Object if exist, otherwise `null`
  FavoritePlace? getItemByID(String id) {
    return state.where((item) => item.id == id).firstOrNull;
  }
}

final favoritePlaceProvider =
    NotifierProvider<FavoritePlaceItemNotifier, List<FavoritePlace>>(
      FavoritePlaceItemNotifier.new,
    );
