import 'package:favorite_places/models/favorite_place_model.dart';
import 'package:flutter/material.dart';
import 'package:location/location.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:favorite_places/core/data/map_snap_image.dart';

import 'package:favorite_places/core/constants/location_keys.dart';

class LocationInput extends StatefulWidget {
  const LocationInput({
    super.key,
    required this.validator,
    required this.onSaved,
  });

  final FormFieldValidator<PlaceLocation> validator;
  final FormFieldSetter<PlaceLocation> onSaved;

  @override
  State<LocationInput> createState() {
    return _LocationInputState();
  }
}

class _LocationInputState extends State<LocationInput> {
  final _fieldKey = GlobalKey<FormFieldState<PlaceLocation>>();
  PlaceLocation? _pickedLocation;
  final _mapZoom = 15;
  var _isGettingLocation = false;

  void _fetchLocation() async {
    if (_isGettingLocation) return; // Anti abuse of get location button
    Location location = Location();
    bool serviceEnabled;
    PermissionStatus permissionGranted;
    LocationData locationData;
    serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) {
        return;
      }
    }
    permissionGranted = await location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        return;
      }
    }
    // Start the circular spinner waiting process until got all data
    setState(() {
      _isGettingLocation = true;
    });
    // await Location object to finish getting device's location (long, lat)
    locationData = await location.getLocation();
    // convert gotten location into human-readable nearest list address using
    // inner OS's Geocoding API
    final geocoding = geo.Geocoding();
    List<geo.Placemark> placemarks = await geocoding.placemarkFromCoordinates(
      locationData.latitude,
      locationData.longitude,
    );
    // if the list got some addresses, get the 1st one that is closest
    // to original point
    String? locReadableString;
    if (placemarks.isNotEmpty) {
      locReadableString = placemarks[0].street;
    }
    // get an info map about the given (long, lat)
    final mapSnapshotInfo = LocationKeys.getTileWithPixelOffset(
      locationData.latitude,
      locationData.longitude,
      _mapZoom,
    );
    // download the map snapshot image of the area
    final mapSnapImgFile = await MapSnapImage(
      url: LocationKeys.getMapSnapshotURL(
        mapSnapshotInfo['tileX'],
        mapSnapshotInfo['tileY'],
        _mapZoom,
      ),
    ).load();

    _pickedLocation = PlaceLocation(
      longitude: locationData.longitude,
      latitude: locationData.latitude,
      address: locReadableString ?? LocationKeys.kStreetNotFound,
      zoom: _mapZoom,
      tileX: mapSnapshotInfo['tileX'],
      tileY: mapSnapshotInfo['tileY'],
      pixelX: mapSnapshotInfo['pixelX'],
      pixelY: mapSnapshotInfo['pixelY'],
      mapSnapshot: mapSnapImgFile,
    );
    // Notify the FieldState that change occurred
    _fieldKey.currentState?.didChange(_pickedLocation);
    setState(() {
      _isGettingLocation = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormField<PlaceLocation>(
      key: _fieldKey,
      initialValue: _pickedLocation,
      validator: widget.validator,
      onSaved: widget.onSaved,
      builder: (FormFieldState<PlaceLocation> fieldState) {
        final theme = Theme.of(context);
        final hasError = fieldState.hasError;
        final currentLocation = fieldState.value ?? _pickedLocation;

        Widget previewContent = Text(
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge!.copyWith(
            color: Colors.white,
          ),
          'No location chosen',
        );

        if (_isGettingLocation) {
          previewContent = const CircularProgressIndicator();
        } else if (currentLocation != null) {
          final double pixelX = currentLocation.pixelX;
          final double pixelY = currentLocation.pixelY;

          const double iconSize = 36.0;

          previewContent = Container(
            width: double.infinity,
            // height: 500,
            clipBehavior: Clip
                .hardEdge, // Clips the container, but allows stack elements internally
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Calculate scaling factors for full container width/height vs tile 256px size
                final scaleX = constraints.maxWidth / 256.0;
                final scaleY = constraints.maxHeight / 256.0;

                // Scale the pin coordinates to match the stretched image
                final actualPixelX = pixelX * scaleX;
                final actualPixelY = pixelY * scaleY;

                return Stack(
                  children: [
                    // 1. Image fills the ENTIRE container
                    Positioned.fill(
                      child: Image.file(
                        currentLocation.mapSnapshot,
                        fit: BoxFit.cover,
                      ),
                    ),

                    // 2. Pin placed using scaled coordinates
                    Positioned(
                      left: actualPixelX - (iconSize / 2),
                      top: actualPixelY - iconSize,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: iconSize,
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        }

        return Column(
          children: [
            Container(
              height: 170,
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSecondary.withAlpha(165),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasError
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context).primaryColor,
                  width: hasError ? 3.0 : 2.0,
                ),
              ),
              child: previewContent,
            ),

            if (currentLocation != null)
              Text(
                currentLocation.address,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
                style: theme.textTheme.bodyLarge!.copyWith(
                  color: Colors.white,
                ),
              ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton.icon(
                  onPressed: _fetchLocation,
                  icon: Icon(Icons.location_on),
                  label: const Text('Get Current Location'),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: Icon(Icons.map),
                  label: const Text('Select On Map'),
                ),
              ],
            ),

            if (hasError && fieldState.errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 6.0),
                child: Text(
                  fieldState.errorText!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12.0,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
