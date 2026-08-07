import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:favorite_places/providers/favorite_place_provider.dart';
import 'package:favorite_places/screens/new_favorite_place.dart';
import 'package:favorite_places/widgets/favorite_place_list.dart';

class FavoritePlaceScreen extends ConsumerStatefulWidget {
  const FavoritePlaceScreen({super.key});

  @override
  ConsumerState<FavoritePlaceScreen> createState() {
    return _FavoritePlaceState();
  }
}

class _FavoritePlaceState extends ConsumerState<FavoritePlaceScreen> {
  late Future<void> _placesList;

  @override
  void initState() {
    super.initState();
    _placesList = ref.read(favoritePlaceProvider.notifier).loadPlaces();
  }

  @override
  Widget build(BuildContext context) {
    final availablePlaces = ref.watch(favoritePlaceProvider);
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
      body: SafeArea(
        child: FutureBuilder(
          future: _placesList,
          builder: (context, snapshot) =>
              snapshot.connectionState == ConnectionState.waiting
              ? Center(child: CircularProgressIndicator())
              : FavoritePlaceList(
                  availablePlaces: availablePlaces,
                ),
        ),
      ),
    );
  }
}
