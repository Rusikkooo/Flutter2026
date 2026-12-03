import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:users_api/features/profile/profile_keys.dart';
import 'package:users_api/features/profile/profile_model.dart';
import 'package:users_api/features/profile/profile_screen.dart';

const _permissions = MethodChannel('flutter.baseflow.com/permissions/methods');
const _cameraValue = 1; // Permission.camera.value

void main() {
  late Directory docs;
  late SharedPreferencesAsync prefs;

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    prefs = SharedPreferencesAsync();
    docs = await Directory.systemTemp.createTemp('profile_test');
  });

  tearDown(() => docs.delete(recursive: true));

  group('ProfileModel', () {
    test('setAvatar copies into Documents and survives a restart', () async {
      final picked = File('${docs.path}/picker_tmp.jpg')
        ..writeAsBytesSync([1, 2, 3]);
      final model = ProfileModel(prefs, documents: () async => docs);

      await model.setAvatar(XFile(picked.path));

      expect(model.avatarPath, '${docs.path}/avatar.jpg');
      expect(File('${docs.path}/avatar.jpg').readAsBytesSync(), [1, 2, 3]);

      // "Restart": main() resolves the saved name again.
      final restored = await ProfileModel.readAvatarPath(
        prefs,
        documents: () async => docs,
      );
      expect(restored, '${docs.path}/avatar.jpg');
    });

    test('a saved name whose file is gone reads as no photo', () async {
      await prefs.setString(ProfileKeys.avatarFile, 'avatar.jpg');
      final restored = await ProfileModel.readAvatarPath(
        prefs,
        documents: () async => docs,
      );
      expect(restored, isNull);
    });
  });

  group('Take photo', () {
    late List<String> calls;

    void answerCamera(int status) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_permissions, (call) async {
            calls.add(call.method);
            return switch (call.method) {
              'requestPermissions' => {_cameraValue: status},
              'openAppSettings' => true,
              _ => null,
            };
          });
    }

    setUp(() => calls = []);

    tearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_permissions, null),
    );

    Widget app() => ChangeNotifierProvider(
      create: (_) => ProfileModel(prefs, documents: () async => docs),
      child: const MaterialApp(home: ProfileScreen()),
    );

    testWidgets('denied explains in a SnackBar, no dialog', (tester) async {
      answerCamera(0); // denied
      await tester.pumpWidget(app());

      await tester.tap(find.byKey(const Key('take-photo')));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.byKey(const Key('camera-denied-dialog')), findsNothing);
    });

    testWidgets('permanentlyDenied shows our dialog and opens Settings', (
      tester,
    ) async {
      answerCamera(4); // permanentlyDenied
      await tester.pumpWidget(app());

      await tester.tap(find.byKey(const Key('take-photo')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('camera-denied-dialog')), findsOneWidget);
      expect(find.text('Camera access is off'), findsOneWidget);

      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();

      expect(calls, ['requestPermissions', 'openAppSettings']);
      expect(find.byKey(const Key('camera-denied-dialog')), findsNothing);
    });

    testWidgets('"Not now" closes the dialog without opening Settings', (
      tester,
    ) async {
      answerCamera(4);
      await tester.pumpWidget(app());

      await tester.tap(find.byKey(const Key('take-photo')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      expect(calls, ['requestPermissions']);
    });

    testWidgets('restricted explains that it cannot be allowed here', (
      tester,
    ) async {
      answerCamera(2); // restricted
      await tester.pumpWidget(app());

      await tester.tap(find.byKey(const Key('take-photo')));
      await tester.pumpAndSettle();

      expect(find.textContaining('restricted'), findsOneWidget);
    });
  });
}
