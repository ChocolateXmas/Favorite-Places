import 'package:flutter/material.dart';
import 'package:location/location.dart';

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
    _fieldKey.currentState?.didChange(_pickedLocation);
    setState(() {
      _isGettingLocation = false;
    });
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
        Widget previewContent = _isGettingLocation
            ? const CircularProgressIndicator()
            : Text(
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge!.copyWith(
                  color: Colors.white,
                ),
                currentLocation == null
                    ? 'No location chosen'
                    : '${currentLocation.longitude}',
              );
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
