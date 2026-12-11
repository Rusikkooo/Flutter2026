import 'package:flutter/material.dart';

import '../user.dart';
import '../user_detail_screen.dart';

class UserTile extends StatelessWidget {
  const UserTile({required this.user, super.key});

  final User user;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(user.name),
      subtitle: Text('${user.email}\n${user.address.city}'),
      isThreeLine: true,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => UserDetailScreen(user: user)),
        );
      },
    ); // ListTile
  }
}
