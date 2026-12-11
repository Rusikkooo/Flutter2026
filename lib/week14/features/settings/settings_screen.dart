import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'about_screen.dart';
import 'settings_model.dart';
import 'widgets/city_dropdown.dart';
import 'widgets/dev_host_tile.dart';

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
          if (kDebugMode)
            DevHostTile(host: settings.devHost, onChanged: settings.setDevHost),
          ListTile(
            key: const Key('open-about'),
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ), // ListTile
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
