import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';
import 'widgets/about_info_tile.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key, this.loadInfo, this.overrideHost});

  final Future<PackageInfo> Function()? loadInfo;
  final String? overrideHost;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _infoFuture;

  @override
  void initState() {
    super.initState();
    _infoFuture = (widget.loadInfo ?? PackageInfo.fromPlatform)();
  }

  String get _buildMode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    final effectiveHost = kDebugMode
        ? (widget.overrideHost ?? Env.host)
        : Env.host;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _infoFuture,
        builder: (context, snapshot) {
          final info = snapshot.data;
          final versionText = info == null
              ? '...'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AboutInfoTile(
                icon: Icons.verified_outlined,
                label: 'Version',
                value: versionText,
              ),
              AboutInfoTile(
                icon: Icons.build_outlined,
                label: 'Build mode',
                value: _buildMode,
              ),
              const AboutInfoTile(
                icon: Icons.layers_outlined,
                label: 'Environment',
                value: Env.name,
              ),
              AboutInfoTile(
                icon: Icons.cloud_outlined,
                label: 'API host',
                value: Env.useFakes ? '$effectiveHost (fakes)' : effectiveHost,
              ),
              const Divider(),
              ListTile(
                key: const ValueKey('licenses-tile'),
                leading: const Icon(Icons.description_outlined),
                title: const Text('Open-source licences'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: info?.appName ?? 'Users',
                  applicationVersion: info?.version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
