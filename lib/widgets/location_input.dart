import 'package:flutter/material.dart';
import 'package:location/location.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'dart:math' as math;

class LocationInput extends StatefulWidget {
  const LocationInput({
    super.key,
    required this.validator,
    required this.onSaved,
  });

  final FormFieldValidator<LocationData> validator;
  final FormFieldSetter<LocationData> onSaved;

  @override
  State<LocationInput> createState() {
    return _LocationInputState();
  }
}

class _LocationInputState extends State<LocationInput> {
  final _fieldKey = GlobalKey<FormFieldState<LocationData>>();
  LocationData? _pickedLocation;
  String? _locReadableString;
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
    setState(() {
      _isGettingLocation = true;
    });

    locationData = await location.getLocation();
    _pickedLocation = locationData;

    final geocoding = geo.Geocoding();
    List<geo.Placemark> placemarks = await geocoding.placemarkFromCoordinates(
      _pickedLocation!.latitude,
      _pickedLocation!.longitude,
    );
    if (placemarks.isNotEmpty) {
      _locReadableString = placemarks[0].street;
    }

    _fieldKey.currentState?.didChange(_pickedLocation);

    setState(() {
      _isGettingLocation = false;
    });
  }

  Map<String, dynamic> _getTileWithPixelOffset(
    double longitude,
    double latitude,
    int zoom,
  ) {
    final latRad = latitude * math.pi / 180.0;

    // 1. Bitwise shift: 1 << zoom is equivalent to 2^zoom as a pure int
    final n = 1 << zoom;

    // Exact fractional tile values
    final double exactX = ((longitude + 180.0) / 360.0) * n;
    // Standard Mercator Y formula using tan(pi/4 + lat/2) to avoid secant/log precision issues
    final double exactY =
        (1.0 - (math.log(math.tan(math.pi / 4 + latRad / 2)) / math.pi)) /
        2.0 *
        n;

    // Integer tile indices
    final int tileX = exactX.floor();
    final int tileY = exactY.floor();

    // Fractional part multiplied by 256 pixels gives the exact pixel position inside the tile
    final double pixelX = (exactX - tileX) * 256.0;
    final double pixelY = (exactY - tileY) * 256.0;

    return {
      'tileX': tileX,
      'tileY': tileY,
      'pixelX': pixelX,
      'pixelY': pixelY,
    };
  }

  @override
  Widget build(BuildContext context) {
    return FormField<LocationData>(
      key: _fieldKey,
      initialValue: _pickedLocation,
      validator: widget.validator,
      onSaved: widget.onSaved,
      builder: (FormFieldState<LocationData> fieldState) {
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
          final zoom = 17;
          final coords = _getTileWithPixelOffset(
            currentLocation.longitude,
            currentLocation.latitude,
            zoom,
          );
          final double pixelX = coords['pixelX'];
          final double pixelY = coords['pixelY'];

          const double iconSize = 36.0;
          final url =
              'https://cartodb-basemaps-a.global.ssl.fastly.net/light_all/$zoom/${coords['tileX']}/${coords['tileY']}.png';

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
                      child: Image.network(
                        url,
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

            if (_locReadableString != null)
              Text(
                _locReadableString!,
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
                  label: Text('Get Current Location'),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: Icon(Icons.map),
                  label: Text('Select On Map'),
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
