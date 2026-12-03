import 'package:flutter/material.dart';

/// Shown above the list only while a city filter is on — so the user sees
/// why some people are missing, and can drop the filter in one tap.
class CityFilterRow extends StatelessWidget {
  const CityFilterRow({required this.city, required this.onClear, super.key});

  final String city;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: InputChip(
          key: const Key('city-filter-chip'),
          avatar: const Icon(Icons.location_city, size: 18),
          label: Text(city),
          onDeleted: onClear,
          deleteButtonTooltipMessage: 'Show all cities',
        ), // InputChip
      ), // Align
    ); // Padding
  }
}
