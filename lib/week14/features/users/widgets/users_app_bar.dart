import 'package:flutter/material.dart';

import '../../profile/profile_screen.dart';
import '../../settings/settings_screen.dart';
import '../new_user_screen.dart';

/// The header of the users list: the title (with the active city) and the
/// four actions. It only gets data and a callback — it never reads a model.
class UsersAppBar extends StatelessWidget implements PreferredSizeWidget {
  const UsersAppBar({
    required this.city,
    required this.loading,
    required this.onRefresh,
    super.key,
  });

  final String? city;
  final bool loading;
  final VoidCallback onRefresh;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(city == null ? 'Users' : 'Users · $city'),
      actions: [
        // Pull-to-refresh needs a finger; on desktop a mouse cannot drag
        // the list, so give every platform an explicit refresh button.
        IconButton(
          key: const Key('refresh-users'),
          tooltip: 'Refresh',
          icon: const Icon(Icons.refresh),
          onPressed: loading ? null : onRefresh,
        ), // IconButton
        IconButton(
          key: const Key('open-profile'),
          tooltip: 'Profile',
          icon: const Icon(Icons.account_circle_outlined),
          onPressed: () => _push(context, const ProfileScreen()),
        ), // IconButton
        IconButton(
          key: const Key('open-settings'),
          tooltip: 'Settings',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => _push(context, const SettingsScreen()),
        ), // IconButton
        IconButton(
          key: const Key('add-user'),
          tooltip: 'New user',
          icon: const Icon(Icons.person_add_alt_1),
          onPressed: () => _push(context, const NewUserScreen()),
        ), // IconButton
      ],
    ); // AppBar
  }
}
