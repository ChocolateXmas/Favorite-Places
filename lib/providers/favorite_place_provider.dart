import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:favorite_places/models/favorite_place_model.dart';

class FavoritePlaceItemNotifier extends Notifier<List<FavoritePlace>> {
  @override
  List<FavoritePlace> build() {
    return [];
  }

  void addPlace(FavoritePlace newPlace) {
    state = [...state, newPlace];
  }
}

final favoritePlaceProvider =
    NotifierProvider<FavoritePlaceItemNotifier, List<FavoritePlace>>(
      FavoritePlaceItemNotifier.new,
    );
