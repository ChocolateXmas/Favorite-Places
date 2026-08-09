import 'package:flutter/material.dart';
import 'package:location/location.dart';
import 'package:geocoding/geocoding.dart' as geo;

import 'package:favorite_places/core/data/map_snap_image.dart';
import 'package:favorite_places/core/constants/location_keys.dart';
import 'package:favorite_places/models/favorite_place_model.dart';
import 'package:favorite_places/screens/choose_address.dart';

class LocationInput extends StatefulWidget {
  const LocationInput({
    super.key,
    this.initialValue,
    required this.validator,
    required this.onSaved,
    this.showButtons = true,
    this.selectedLatitude,
    this.selectedLongitude,
    this.selectedAddress,
  });

  final PlaceLocation? initialValue;
  final FormFieldValidator<PlaceLocation> validator;
  final FormFieldSetter<PlaceLocation> onSaved;
  final bool showButtons;

  final double? selectedLatitude;
  final double? selectedLongitude;
  final String? selectedAddress;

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

  @override
  void initState() {
    super.initState();
    // if map snapshot file already exist in given initialValue
    if (widget.initialValue != null) {
      _pickedLocation = widget.initialValue;
      return;
    }
    // Manually load a location using HTTP URL get method
    if (widget.selectedLatitude != null && widget.selectedLongitude != null) {
      _loadLocationFromCoords(
        widget.selectedLatitude!,
        widget.selectedLongitude!,
        widget.selectedAddress,
      );
    }
  }

  @override
  void didUpdateWidget(covariant LocationInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Trigger snapshot update when new lat/lng are selected in ChooseAddress
    if (widget.selectedLatitude != oldWidget.selectedLatitude ||
        widget.selectedLongitude != oldWidget.selectedLongitude) {
      if (widget.selectedLatitude != null && widget.selectedLongitude != null) {
        _loadLocationFromCoords(
          widget.selectedLatitude!,
          widget.selectedLongitude!,
          widget.selectedAddress,
        );
      }
    }
  }

  void _loadVariables({
    required double latitude,
    required double longitude,
    String? locReadableString,
  }) async {
    // get an info map about the given (long, lat)
    final mapSnapshotInfo = LocationKeys.getTileWithPixelOffset(
      latitude,
      longitude,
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
    // Evict old cached image from memory
    FileImage(mapSnapImgFile).evict();

    _pickedLocation = PlaceLocation(
      latitude: latitude,
      longitude: longitude,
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

  Future<void> _loadLocationFromCoords(
    double lat,
    double lng, [
    String? address,
  ]) async {
    setState(() => _isGettingLocation = true);

    String? locReadableString = address;
    if (locReadableString == null) {
      final geocoding = geo.Geocoding();
      List<geo.Placemark> placemarks = await geocoding.placemarkFromCoordinates(
        lat,
        lng,
      );
      if (placemarks.isNotEmpty) {
        locReadableString = placemarks[0].street;
      }
    }
    _loadVariables(
      latitude: lat,
      longitude: lng,
      locReadableString: locReadableString,
    );
  }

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
    if (placemarks.isNotEmpty) locReadableString = placemarks[0].street;

    _loadVariables(
      latitude: locationData.latitude,
      longitude: locationData.longitude,
      locReadableString: locReadableString,
    );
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

        Widget previewContent = Text(
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge!.copyWith(
            color: Colors.white,
          ),
          'No location chosen',
        );

        if (_isGettingLocation) {
          previewContent = const CircularProgressIndicator();
        } else if (_pickedLocation != null) {
          final double pixelX = _pickedLocation!.pixelX;
          final double pixelY = _pickedLocation!.pixelY;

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
                        key: ValueKey(
                          '${_pickedLocation!.latitude}/${_pickedLocation!.longitude}',
                        ),
                        _pickedLocation!.mapSnapshot,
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

            if (_pickedLocation != null)
              Text(
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge!.copyWith(
                  color: Colors.white,
                ),
                _pickedLocation!.address,
              ),

            if (widget.showButtons)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton.icon(
                    onPressed: _fetchLocation,
                    icon: Icon(Icons.location_on),
                    label: const Text('Get Current Location'),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final manualLocation = await Navigator.of(context)
                          .push<PlaceLocation?>(
                            MaterialPageRoute(
                              builder: (ctx) => ChooseAddressScreen(),
                            ),
                          );
                      if (manualLocation != null) {
                        setState(() {
                          _pickedLocation = manualLocation;
                        });
                      }
                    },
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
