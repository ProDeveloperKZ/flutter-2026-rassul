import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:users_api/core/storage/prefs_store.dart';
import 'package:users_api/features/profile/profile_screen.dart';
import 'package:users_api/features/settings/settings_model.dart';

class _MemoryPrefsStore implements PrefsStore {
  final Map<String, Object> values = {};

  @override
  Future<void> remove(String key) async => values.remove(key);

  @override
  Future<void> setBool(String key, bool value) async => values[key] = value;

  @override
  Future<void> setString(String key, String value) async => values[key] = value;
}

void main() {
  testWidgets(
    'ProfileScreen handles granted, cancel (null), denied, and permanentlyDenied',
    (tester) async {
      final docsDir = Directory.systemTemp.createTempSync('profile_docs_');
      final sourceDir = Directory.systemTemp.createTempSync('profile_src_');
      addTearDown(() {
        docsDir.deleteSync(recursive: true);
        sourceDir.deleteSync(recursive: true);
      });

      final sampleImg =
          File('${sourceDir.path}${Platform.pathSeparator}cam.jpg')
            ..writeAsBytesSync(
              base64Decode(
                'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
              ),
            );

      var nextStatus = PermissionStatus.denied;
      XFile? nextPick;
      var openedSettings = false;
      final prefs = _MemoryPrefsStore();
      final settings = SettingsModel(null, dark: false, store: prefs);

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: settings,
          child: MaterialApp(
            home: ProfileScreen(
              requestCameraPermission: () async => nextStatus,
              openSettings: () async {
                openedSettings = true;
                return true;
              },
              pickImage: (_) async => nextPick,
              documentsDirectory: () async => docsDir,
              copyImage: (source, target) async {
                File(source).copySync(target);
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('take-photo-button')));
      await tester.pumpAndSettle();
      expect(
        find.text('Camera permission is needed to take a profile photo.'),
        findsOneWidget,
      );

      nextStatus = PermissionStatus.permanentlyDenied;
      await tester.tap(find.byKey(const ValueKey('take-photo-button')));
      await tester.pumpAndSettle();
      expect(find.text('Camera permission required'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('open-settings-button')));
      await tester.pumpAndSettle();
      expect(openedSettings, isTrue);

      nextStatus = PermissionStatus.granted;
      nextPick = null;
      await tester.tap(find.byKey(const ValueKey('take-photo-button')));
      await tester.pumpAndSettle();
      expect(settings.avatarPath, isNull);

      nextPick = XFile(sampleImg.path);
      await tester.tap(find.byKey(const ValueKey('take-photo-button')));
      await tester.pumpAndSettle();
      expect(settings.avatarPath, endsWith('avatar.jpg'));
      expect(File(settings.avatarPath ?? '').existsSync(), isTrue);
      expect(prefs.values[SettingsModel.avatarPathKey], settings.avatarPath);
    },
  );
}
