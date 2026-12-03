import 'package:flutter/material.dart';

/// "Show users from": all cities, or one. `null` means no filter.
class CityDropdown extends StatelessWidget {
  const CityDropdown({
    required this.city,
    required this.cities,
    required this.onChanged,
    super.key,
  });

  final String? city;
  final List<String> cities;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: DropdownButtonFormField<String?>(
        key: const Key('city-filter'),
        initialValue: city,
        decoration: const InputDecoration(
          labelText: 'Show users from',
          prefixIcon: Icon(Icons.location_city),
        ),
        items: [
          const DropdownMenuItem<String?>(
            value: null,
            child: Text('All cities'),
          ),
          for (final c in cities)
            DropdownMenuItem<String?>(value: c, child: Text(c)),
        ],
        onChanged: onChanged,
      ), // DropdownButtonFormField
    ); // Padding
  }
}
