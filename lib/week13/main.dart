import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/profile/profile_keys.dart';
import 'features/profile/profile_model.dart';
import 'features/settings/settings_keys.dart';
import 'features/settings/settings_model.dart';
import 'features/users/http_user_repository.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

Future<void> main() async {
  // 1. The binding — before any plugin call.
  WidgetsFlutterBinding.ensureInitialized();

  // 2. The disk — read everything the first frame depends on.
  //    Settings from shared_preferences; every read gets a default with ??.
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool(SettingsKeys.darkMode) ?? false;
  final city = await prefs.getString(SettingsKeys.cityFilter); // String?
  final email = await prefs.getString(ProfileKeys.email); // String?
  final avatarPath = await ProfileModel.readAvatarPath(prefs); // String?

  //    The token from the Keychain / Keystore — never from prefs.
  final store = SecureStore();
  final token = await store.readToken(); // String?

  // 3. The composition root: the ONLY place that says which repository.
  //    Everything below gets it through a constructor.
  final api = ApiClient.createDefault(store);
  final UserRepository repo = HttpUserRepository(api, UsersCache());
  // final UserRepository repo = FakeUserRepository(); // demo: no network

  // 4. runApp — the first frame already knows theme, city and signed-in.
  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: store),
        ChangeNotifierProvider(
          create: (_) => SettingsModel(prefs, dark: dark, city: city),
        ),
        ChangeNotifierProvider(create: (_) => AuthModel(store, token: token)),
        ChangeNotifierProvider(
          create: (_) =>
              ProfileModel(prefs, avatarPath: avatarPath, email: email),
        ),
        // Lazy: created the first time UsersScreen reads it, i.e. only
        // after sign-in, so the first request already carries the header.
        ChangeNotifierProvider(
          create: (_) {
            final model = UsersModel(repo);
            unawaited(model.load());
            return model;
          },
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<SettingsModel>().dark;
    final signedIn = context.watch<AuthModel>().signedIn;

    return MaterialApp(
      title: 'Users',
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      home: signedIn ? const UsersScreen() : const LoginScreen(),
    );
  }
}
