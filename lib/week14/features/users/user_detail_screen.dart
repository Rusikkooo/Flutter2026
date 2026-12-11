import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'user.dart';
import 'widgets/copy_token_button.dart';
import 'widgets/detail_row.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({required this.user, super.key});

  final User user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DetailRow(label: 'ID', value: '${user.id}'),
          DetailRow(label: 'Name', value: user.name),
          DetailRow(label: 'Username', value: user.username),
          DetailRow(
            label: 'Email',
            value: user.email,
            icon: Icons.email_outlined,
            onTap: () => unawaited(
              _open(context, Uri(scheme: 'mailto', path: user.email)),
            ),
          ),
          DetailRow(
            label: 'Phone',
            value: user.phone,
            icon: Icons.phone_outlined,
            onTap: () => unawaited(
              _open(context, Uri(scheme: 'tel', path: user.phoneDigits)),
            ),
          ),
          DetailRow(
            label: 'Website',
            value: user.website ?? 'Not provided',
            icon: user.website == null ? null : Icons.open_in_new,
            onTap: switch (user.website) {
              final site? => () => unawaited(
                _open(context, Uri.parse('https://$site')),
              ),
              null => null,
            },
          ),
          DetailRow(label: 'Street', value: user.address.street),
          DetailRow(label: 'Suite', value: user.address.suite),
          DetailRow(label: 'City', value: user.address.city),
          DetailRow(label: 'Zip code', value: user.address.zipcode),
          DetailRow(
            label: 'Coordinates',
            value: '${user.address.geo.lat}, ${user.address.geo.lng}',
          ),
          DetailRow(label: 'Company', value: user.company.name),
          DetailRow(label: 'Catch phrase', value: user.company.catchPhrase),
          DetailRow(label: 'Business', value: user.company.bs),
          if (kDebugMode) ...[
            const SizedBox(height: 16),
            const CopyTokenButton(),
          ],
        ],
      ),
    );
  }
}

/// Hands [uri] to whatever app handles its scheme. `launchUrl` answers
/// like every device API today: `false` when nobody can — never assume.
Future<void> _open(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  bool opened;
  try {
    opened = await launchUrl(uri);
  } on PlatformException {
    opened = false;
  }
  if (!opened) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('No app can open this')));
  }
}
