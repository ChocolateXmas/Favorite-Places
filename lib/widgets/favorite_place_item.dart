import 'package:favorite_places/models/favorite_place_model.dart';
import 'package:flutter/material.dart';

import 'package:favorite_places/screens/place_details.dart';

class FavoritePlaceItem extends StatelessWidget {
  const FavoritePlaceItem({super.key, required this.placeItem});

  final FavoritePlace placeItem;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4.0,
      margin: EdgeInsets.all(5),
      color: Theme.of(context).colorScheme.onSecondaryFixedVariant,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (BuildContext ctx) => PlaceDetailsScreen(
                placeItem: placeItem,
              ),
            ),
          );
        },
        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        leading: CircleAvatar(
          radius: 26,
          backgroundImage: FileImage(placeItem.image),
        ),
        title: Text(
          placeItem.title,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            fontSize: 20,
          ),
        ),
        subtitle: Text(
          placeItem.location.address,
        ),
      ),
    );
  }
}
