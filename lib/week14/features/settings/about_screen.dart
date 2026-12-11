import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

/// Which build am I holding? Version, build number and build mode — read
/// from the binary itself, never typed by hand.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // Created once — a Future made inside build() would restart on every frame.
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  static String get _mode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info == null
              ? '…'
              : 'Version ${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              ListTile(
                key: const Key('about-version'),
                leading: const Icon(Icons.info_outline),
                title: Text(info?.appName ?? 'Users'),
                subtitle: Text(version),
              ), // ListTile
              ListTile(
                key: const Key('about-mode'),
                leading: const Icon(Icons.build_outlined),
                title: const Text('Build mode'),
                subtitle: Text(_mode),
              ), // ListTile
              const ListTile(
                key: Key('about-env'),
                leading: Icon(Icons.cloud_outlined),
                title: Text('Environment: ${Env.name}'),
                subtitle: Text(
                  Env.useFakes ? 'Fake data (USE_FAKES)' : 'Host: ${Env.host}',
                ),
              ), // ListTile
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Open-source licences'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    showLicensePage(context: context, applicationName: 'Users'),
              ), // ListTile
            ],
          ); // ListView
        },
      ), // FutureBuilder
    ); // Scaffold
  }
}
