import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:favorite_places/widgets/location_input.dart';

class ChooseAddressScreen extends StatefulWidget {
  const ChooseAddressScreen({super.key});

  @override
  State<ChooseAddressScreen> createState() => _ChooseAddressState();
}

class _ChooseAddressState extends State<ChooseAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final geocoding = geo.Geocoding();

  double? _selectedLat;
  double? _selectedLng;

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  void _submitAddress() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
    }
  }

  // Uses forward geocoding to find matches, then reverse geocodes to build Placemarks
  Future<Iterable<geo.Placemark>> _searchAddresses(String query) async {
    if (query.trim().isEmpty || query.length < 3) {
      return [];
    }

    try {
      final locations = await geocoding.locationFromAddress(query);
      if (locations.isEmpty) return [];

      final List<geo.Placemark> results = [];
      for (final loc in locations.take(5)) {
        final placemarks = await geocoding.placemarkFromCoordinates(
          loc.latitude,
          loc.longitude,
        );
        results.addAll(placemarks);
      }
      return results;
    } catch (_) {
      return [];
    }
  }

  // Format Placemark object into a formatted string
  String _formatPlacemark(geo.Placemark place) {
    final components = [
      place.street,
      place.subLocality,
      place.locality,
      place.postalCode,
      place.country,
    ].where((element) => element != null && element.isNotEmpty);

    return components.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Address'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RawAutocomplete<geo.Placemark>(
                displayStringForOption: _formatPlacemark,
                optionsBuilder: (TextEditingValue textEditingValue) {
                  return _searchAddresses(textEditingValue.text);
                },
                onSelected: (geo.Placemark selectedPlace) async {
                  final formattedAddress = _formatPlacemark(selectedPlace);
                  _addressController.text = formattedAddress;

                  try {
                    final locations = await geocoding.locationFromAddress(
                      formattedAddress,
                    );
                    if (locations.isNotEmpty) {
                      setState(() {
                        _selectedLat = locations.first.latitude;
                        _selectedLng = locations.first.longitude;
                      });
                    }
                  } catch (e) {
                    debugPrint('Error fetching location coordinates: $e');
                  }
                },
                fieldViewBuilder:
                    (
                      context,
                      textEditingController,
                      focusNode,
                      onFieldSubmitted,
                    ) {
                      // Keep autocomplete internal controller in sync with state controller
                      textEditingController.addListener(() {
                        _addressController.text = textEditingController.text;
                      });

                      return TextFormField(
                        controller: textEditingController,
                        focusNode: focusNode,
                        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                          color: Colors.white,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Address',
                          prefixIcon: Icon(Icons.home),
                          border: OutlineInputBorder(),
                        ),
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter an address';
                          }
                          return null;
                        },
                      );
                    },
                optionsViewBuilder: (context, onSelected, options) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 6,
                      borderRadius: BorderRadius.circular(8),
                      color: theme.colorScheme.surfaceContainerHigh,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        shrinkWrap: true,
                        itemCount: options.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1),
                        itemBuilder: (BuildContext context, int index) {
                          final option = options.elementAt(index);
                          return ListTile(
                            leading: const Icon(Icons.location_on),
                            title: Text(
                              _formatPlacemark(option),
                              style: theme.textTheme.bodyLarge!.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            onTap: () => onSelected(option),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              LocationInput(
                showButtons: false,
                selectedLatitude: _selectedLat,
                selectedLongitude: _selectedLng,
                selectedAddress: _addressController.text,
                validator: (value) {
                  if (value == null) {
                    return 'Address and map selection are required!';
                  }
                  return null;
                },
                onSaved: (value) {
                  if (value != null) {
                    Navigator.of(context).pop(value);
                  }
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _submitAddress,
                icon: const Icon(Icons.check),
                label: const Text('Save Address'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
