import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'settings_model.dart';
import 'widgets/city_dropdown.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final users = context.watch<UsersModel>().items;

    // Cities come from the loaded users. The saved city is added too, so the
    // dropdown still works when the list is not loaded yet (e.g. offline).
    final cities = <String>{
      for (final u in users)
        if (u.address.city.isNotEmpty) u.address.city,
      ?settings.city,
    }.toList()..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          SwitchListTile(
            key: const Key('dark-mode-switch'),
            title: const Text('Dark mode'),
            secondary: const Icon(Icons.dark_mode_outlined),
            value: settings.dark,
            onChanged: (v) => unawaited(settings.setDark(v)),
          ),
          CityDropdown(
            city: settings.city,
            cities: cities,
            onChanged: (c) => unawaited(settings.setCity(c)),
          ),
          const SizedBox(height: 16),
          const Divider(),
          ListTile(
            key: const Key('sign-out'),
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () {
              // Leave Settings first, then drop the token: the app swaps
              // the users list for the login screen on its own.
              final auth = context.read<AuthModel>();
              Navigator.of(context).popUntil((route) => route.isFirst);
              unawaited(auth.logout());
            },
          ),
        ],
      ),
    );
  }
}
