import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:favorite_places/models/favorite_place_model.dart';

class PlaceDetailsScreen extends ConsumerWidget {
  const PlaceDetailsScreen({super.key, required this.placeItem});

  final FavoritePlace placeItem;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          placeItem.title,
          style: theme.textTheme.titleLarge,
        ),
      ),
      body: Stack(
        children: [
          Image.file(
            placeItem.image,
            fit: BoxFit.cover,
            height: double.infinity,
            width: double.infinity,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            left: 0,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 75,
                  backgroundColor: theme.focusColor,
                  child: CircleAvatar(
                    radius: 70,
                    backgroundColor: Colors.grey,
                    backgroundImage: FileImage(placeItem.location.mapSnapshot),
                  ),
                ),
                Container(
                  padding: EdgeInsets.only(
                    right: 25,
                    left: 25,
                    bottom: 50,
                    top: 35,
                  ),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentGeometry.topCenter,
                      end: AlignmentGeometry.bottomCenter,
                      colors: [Colors.transparent, Colors.black87],
                    ),
                  ),
                  child: Text(
                    style: theme.textTheme.titleLarge!.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                    placeItem.location.address,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
