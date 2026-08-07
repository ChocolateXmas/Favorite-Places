import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';

import 'package:favorite_places/models/favorite_place_model.dart';
import 'package:favorite_places/providers/favorite_place_provider.dart';
import 'package:favorite_places/widgets/location_input.dart';
import 'package:favorite_places/widgets/image_input.dart';

class NewFavoritePlaceScreen extends ConsumerStatefulWidget {
  const NewFavoritePlaceScreen({super.key});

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

  void _submitForm() {
    if (_formState.currentState!.validate()) {
      _formState.currentState!.save();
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
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Add New Item',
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
                    label: Text('Place Name'),
                  ),
                ),
                const SizedBox(height: 10),
                ImageInput(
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
                  label: Text('Add'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
