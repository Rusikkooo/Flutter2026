import 'dart:io';

import 'package:flutter/material.dart';

/// The photo when there is one, the first letter of the email when there is
/// not, and a spinner while a new photo is being saved.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    required this.path,
    required this.email,
    required this.saving,
    super.key,
  });

  final String? path;
  final String? email;
  final bool saving;

  String get _initial {
    final e = email;
    return (e == null || e.isEmpty) ? '?' : e.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final p = path;
    return Center(
      child: CircleAvatar(
        key: const Key('profile-avatar'),
        radius: 64,
        backgroundColor: colors.primaryContainer,
        foregroundImage: p == null ? null : FileImage(File(p)),
        child: saving
            ? const CircularProgressIndicator()
            : Text(
                _initial,
                style: Theme.of(context).textTheme.displayMedium
                    ?.copyWith(color: colors.onPrimaryContainer),
              ), // Text
      ), // CircleAvatar
    ); // Center
  }
}
