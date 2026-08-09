import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';

import 'package:favorite_places/models/favorite_place_model.dart';
import 'package:favorite_places/providers/favorite_place_provider.dart';
import 'package:favorite_places/widgets/location_input.dart';
import 'package:favorite_places/widgets/image_input.dart';

class NewFavoritePlaceScreen extends ConsumerStatefulWidget {
  const NewFavoritePlaceScreen({super.key}) : editMode = false, id = null;

  const NewFavoritePlaceScreen.edit({super.key, required this.id})
    : editMode = true;

  final bool editMode;
  final String? id;

  @override
  ConsumerState<NewFavoritePlaceScreen> createState() {
    return _NewFavoritePlaceState();
  }
}

class _NewFavoritePlaceState extends ConsumerState<NewFavoritePlaceScreen> {
  final _formState = GlobalKey<FormState>();
  String _placeName = '';
  File? _pickedImage;
  PlaceLocation? _pickedLocation;

  FavoritePlace? _originalPlace;

  @override
  void initState() {
    super.initState();
    if (widget.editMode) {
      final placeItem = ref
          .read(favoritePlaceProvider.notifier)
          .getItemByID(widget.id!);

      if (placeItem == null) return;

      _originalPlace = placeItem;
      _placeName = placeItem.title;
      _pickedImage = placeItem.image;
      _pickedLocation = placeItem.location;
    }
  }

  void _submitForm() {
    if (_formState.currentState!.validate()) {
      _formState.currentState!.save();
      if (widget.editMode) {
        // check for differences first before sending DB update request
        final titleHasChanged = _placeName != _originalPlace!.title;
        final imageHasChanged =
            _pickedImage!.path != _originalPlace!.image.path;
        final locationHasChanged = _pickedLocation! != _originalPlace!.location;
        ref
            .read(favoritePlaceProvider.notifier)
            .updatePlaceData(
              widget.id!,
              newTitle: titleHasChanged ? _placeName : null,
              newImage: imageHasChanged ? _pickedImage : null,
              newLocation: locationHasChanged ? _pickedLocation : null,
            );
        Navigator.of(context).pop();
        return;
      }
      ref
          .read(favoritePlaceProvider.notifier)
          .addPlace(
            _placeName,
            _pickedImage!,
            _pickedLocation!,
          );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final editMode = widget.editMode;
    // final FavoritePlace? placeItem;
    // if (editMode){
    //   placeItem =
    //       ref.read(favoritePlaceProvider.notifier).getItemByID(widget.id!);
    // }
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          editMode ? 'Edit Item' : 'Add New Item',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Form(
            key: _formState,
            child: Column(
              children: [
                TextFormField(
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    color: Colors.white,
                  ),
                  initialValue: _placeName,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Enter a valid name';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _placeName = value!;
                  },
                  decoration: InputDecoration(
                    fillColor: Colors.white10,
                    filled: true,
                    icon: Icon(Icons.text_fields),
                    label: Text(editMode ? 'Editing' : 'Place Name'),
                  ),
                ),
                const SizedBox(height: 10),
                ImageInput(
                  initialValue: _pickedImage,
                  validator: (value) {
                    if (value == null) {
                      return 'Please select an image';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    if (value != null) {
                      _pickedImage = value;
                    }
                  },
                ),
                Divider(height: 30),
                LocationInput(
                  initialValue: _pickedLocation,
                  validator: (value) {
                    if (value == null) {
                      return 'Location is required!';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    if (value != null) {
                      _pickedLocation = value;
                    }
                  },
                ),
                const SizedBox(height: 30),
                ElevatedButton.icon(
                  onPressed: _submitForm,
                  icon: Icon(Icons.add),
                  label: Text(editMode ? 'Update' : 'Add'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
