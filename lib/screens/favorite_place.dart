import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:favorite_places/screens/new_favorite_place.dart';
import 'package:favorite_places/widgets/favorite_place_list.dart';

class FavoritePlaceScreen extends ConsumerWidget {
  const FavoritePlaceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (BuildContext ctx) => NewFavoritePlaceScreen(),
                ),
              );
            },
            icon: Icon(
              Icons.add,
              size: 35,
            ),
          ),
        ],
        title: Text(
          'Your Places',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        backgroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: FavoritePlaceList(),
    );
  }
}
