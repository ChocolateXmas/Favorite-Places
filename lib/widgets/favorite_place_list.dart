import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:favorite_places/providers/favorite_place_provider.dart';
import 'package:favorite_places/widgets/favorite_place_item.dart';

class FavoritePlaceList extends ConsumerWidget {
  const FavoritePlaceList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availablePlaces = ref.watch(favoritePlaceProvider);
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
