import 'package:favorite_places/models/favorite_place_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:favorite_places/widgets/favorite_place_item.dart';

class FavoritePlaceList extends ConsumerWidget {
  const FavoritePlaceList({super.key, required this.availablePlaces});

  final List<FavoritePlace> availablePlaces;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return availablePlaces.isEmpty
        ? Center(
            child: Text(
              'No Place, Try Adding Some',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          )
        : ListView.builder(
            padding: EdgeInsets.all(10),
            itemCount: availablePlaces.length,
            itemBuilder: (BuildContext ctx, int index) {
              return FavoritePlaceItem(
                placeItem: availablePlaces[index],
              );
            },
          );
  }
}
