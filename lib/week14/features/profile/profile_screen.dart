import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/ui/show_app_dialog.dart';
import 'profile_model.dart';
import 'widgets/profile_avatar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _saving = false;

  /// permission_handler and the image_picker camera exist only on mobile.
  /// On desktop there is nothing to ask — say so instead of crashing.
  static bool get _cameraSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// "Take photo": ask at the moment of the tap — never in initState — and
  /// handle every answer the OS can give.
  Future<void> _takePhoto() async {
    if (!_cameraSupported) {
      _snack('The camera works on Android and iOS. Use "Choose photo" here.');
      return;
    }

    final status = await Permission.camera.request();
    if (!mounted) return;

    // Exhaustive: adding a status to the enum would not compile here.
    switch (status) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        await _pick(ImageSource.camera);
      case PermissionStatus.denied:
        _snack(
          'No camera access — the app works without a photo. '
          'Tap "Take photo" again to be asked again, or choose one instead.',
        );
      case PermissionStatus.restricted:
        _snack(
          'The camera is restricted on this device (e.g. by parental '
          'controls), so it cannot be allowed from here.',
        );
      case PermissionStatus.permanentlyDenied:
        await _showOpenSettingsDialog();
    }
  }

  /// The OS will never show its dialog again — only Settings can change it.
  Future<void> _showOpenSettingsDialog() async {
    final open = await showAppDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('camera-denied-dialog'),
        icon: const Icon(Icons.no_photography_outlined),
        title: const Text('Camera access is off'),
        content: const Text(
          'You said No to the camera, and the system will not ask again.\n\n'
          'To take a profile photo, open Settings → Permissions → Camera '
          'and allow it. You can still choose a photo from the gallery.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    // null (tapped outside) and false (Not now) both mean "no".
    if (open != true) return;

    final opened = await openAppSettings();
    if (!opened && mounted) _snack('Could not open Settings.');
  }

  Future<void> _pick(ImageSource source) async {
    final profile = context.read<ProfileModel>();

    final XFile? picked;
    try {
      picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
    } on PlatformException catch (e) {
      if (mounted) _snack('Could not open the ${source.name} (${e.code}).');
      return;
    }

    // The three lines from week 6: null check, mounted, setState.
    if (picked == null) return; // Cancel — keep whatever was there.
    if (!mounted) return;
    setState(() => _saving = true);

    try {
      await profile.setAvatar(picked);
    } on FileSystemException {
      if (mounted) _snack('Could not save the photo.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileModel>();
    final path = profile.avatarPath;
    final email = profile.email;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          ProfileAvatar(path: path, email: email, saving: _saving),
          const SizedBox(height: 12),
          if (email != null)
            Text(
              email,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const Key('choose-photo'),
            onPressed: _saving
                ? null
                : () => unawaited(_pick(ImageSource.gallery)),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Choose photo'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('take-photo'),
            onPressed: _saving ? null : () => unawaited(_takePhoto()),
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('Take photo'),
          ),
          if (path != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              key: const Key('remove-photo'),
              onPressed: _saving
                  ? null
                  : () => unawaited(profile.removeAvatar()),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Remove photo'),
            ),
          ],
        ],
      ),
    );
  }
}
