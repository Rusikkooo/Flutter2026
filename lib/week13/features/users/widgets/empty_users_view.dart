import 'package:flutter/material.dart';

/// The fourth state: the request worked, but there is nobody to show.
class EmptyUsersView extends StatelessWidget {
  const EmptyUsersView({this.city, super.key});

  final String? city;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.people_outline, size: 48),
            const SizedBox(height: 12),
            Text(
              city == null ? 'No users yet' : 'No users in $city',
              textAlign: TextAlign.center,
            ), // Text
          ],
        ), // Column
      ), // Padding
    ); // Center
  }
}
