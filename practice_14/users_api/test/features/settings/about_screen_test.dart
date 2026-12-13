import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:users_api/features/settings/about_screen.dart';

void main() {
  testWidgets(
    'AboutScreen shows version, build mode, env, host, and licences',
    (tester) async {
      Future<PackageInfo> fakeLoadInfo() async => PackageInfo(
        appName: 'Users',
        packageName: 'kz.rassul.users',
        version: '1.0.1',
        buildNumber: '2',
        buildSignature: 'sig',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AboutScreen(
            loadInfo: fakeLoadInfo,
            overrideHost: 'jsonplaceholder.typicode.com',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1.0.1 (2)'), findsOneWidget);
      expect(find.text('debug'), findsOneWidget);
      expect(find.text('local'), findsOneWidget);
      expect(find.text('jsonplaceholder.typicode.com'), findsOneWidget);
      expect(find.text('Open-source licences'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('licenses-tile')));
      await tester.pumpAndSettle();
      expect(find.byType(LicensePage), findsOneWidget);
    },
  );
}
