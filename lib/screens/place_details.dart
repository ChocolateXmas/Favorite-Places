import 'package:favorite_places/screens/new_favorite_place.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_launcher/map_launcher.dart';

import 'package:favorite_places/providers/favorite_place_provider.dart';

class MapPickerSheet extends StatelessWidget {
  const MapPickerSheet({
    super.key,
    required this.destination,
    required this.zoom,
  });

  final LocationCoords destination;
  final int zoom;

  @override
  Widget build(BuildContext context) {
    final request = MapLauncher.marker(destination);

    return FutureBuilder<List<SupportedMap>>(
      future: request.getSupportedMaps([
        .apple,
        .google,
        .waze,
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final maps = snapshot.data!;

        return SafeArea(
          child: SingleChildScrollView(
            child: Wrap(
              children: [
                for (final map in maps)
                  ListTile(
                    onTap: () => map.show(),
                    title: Text(map.name),
                    leading: Image.memory(
                      map.iconBytes,
                      height: 30,
                      width: 30,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class PlaceDetailsScreen extends ConsumerWidget {
  const PlaceDetailsScreen({super.key, required this.id});

  final String id;

  Future<bool?> _showDeleteDialog(
    BuildContext ctx,
    String placeItemTitle,
  ) async {
    final theme = Theme.of(ctx);
    return showDialog<bool>(
      context: ctx,
      barrierDismissible: false,
      requestFocus: true,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            style: theme.textTheme.titleLarge!.copyWith(
              color: Colors.red,
              fontSize: 26,
            ),
            textAlign: TextAlign.center,
            'Delete Place ?',
          ),
          content: Text(
            maxLines: 3,
            style: theme.textTheme.bodyLarge!.copyWith(
              color: theme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
            'Are you sure you want to delete $placeItemTitle ?',
          ),
          backgroundColor: theme.colorScheme.surface,
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pop<bool>(false);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop<bool>(true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.errorContainer,
                    iconColor: theme.colorScheme.onSurface,
                  ),
                  label: Text(
                    'DELETE',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  icon: Icon(Icons.delete_forever),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _deleteItem(BuildContext ctx, WidgetRef ref) async {
    bool? confirmed = await _showDeleteDialog(
      ctx,
      ref.read(favoritePlaceProvider.notifier).getItemByID(id)!.title,
    );
    if (confirmed == null || confirmed == false) {
      return;
    }
    ref.read(favoritePlaceProvider.notifier).removePlace(id);
    if (!ctx.mounted) return;
    Navigator.of(ctx).pop(); // exit the removed item details screen
  }

  void _editItem(BuildContext ctx, WidgetRef ref) {
    Navigator.of(ctx).push(
      MaterialPageRoute(
        builder: (ctx) => NewFavoritePlaceScreen.edit(id: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // final availablePlaces = ref.watch(favoritePlaceProvider);
    var placeItem = ref.watch(
      favoritePlaceProvider.select(
        (places) => places.where((item) => item.id == id).firstOrNull,
      ),
    );

    if (placeItem == null) {
      return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(
            'Place Not Found',
            style: theme.textTheme.titleLarge,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          placeItem.title,
          style: theme.textTheme.titleLarge,
        ),
        actions: [
          IconButton(
            onPressed: () {
              _deleteItem(context, ref);
            },
            icon: Icon(Icons.delete),
          ),
          IconButton(
            onPressed: () {
              _editItem(context, ref);
            },
            icon: Icon(Icons.edit),
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Image.file(
              placeItem.image,
              fit: BoxFit.cover,
              height: double.infinity,
              width: double.infinity,
              errorBuilder: (context, error, stackTrace) =>
                  const Center(child: Icon(Icons.broken_image, size: 64)),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              left: 0,
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        showDragHandle: true,
                        context: context,
                        builder: (BuildContext ctx) => MapPickerSheet(
                          destination: LocationCoords(
                            placeItem.location.latitude,
                            placeItem.location.longitude,
                            title:
                                '${placeItem.title} / ${placeItem.location.address}',
                          ),
                          zoom: 15,
                        ),
                      );
                    },
                    child: CircleAvatar(
                      radius: 75,
                      backgroundColor: theme.focusColor,
                      child: CircleAvatar(
                        radius: 70,
                        backgroundColor: Colors.grey,
                        backgroundImage: FileImage(
                          placeItem.location.mapSnapshot,
                        ),
                      ),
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
                        colors: [
                          Colors.transparent,
                          Colors.black54,
                          Colors.black87,
                        ],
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
      ),
    );
  }
}
