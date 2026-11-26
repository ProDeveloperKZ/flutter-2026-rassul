import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';

typedef CameraPermissionRequester = Future<PermissionStatus> Function();
typedef AppSettingsOpener = Future<bool> Function();
typedef ImagePickerFn = Future<XFile?> Function(ImageSource source);
typedef DirectoryProvider = Future<Directory> Function();
typedef ImageCopier = Future<void> Function(
  String sourcePath,
  String targetPath,
);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    this.requestCameraPermission,
    this.openSettings,
    this.pickImage,
    this.documentsDirectory,
    this.copyImage,
    super.key,
  });

  final CameraPermissionRequester? requestCameraPermission;
  final AppSettingsOpener? openSettings;
  final ImagePickerFn? pickImage;
  final DirectoryProvider? documentsDirectory;
  final ImageCopier? copyImage;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _busy = false;

  Future<XFile?> _pick(ImageSource source) {
    final customPicker = widget.pickImage;
    if (customPicker != null) {
      return customPicker(source);
    }
    return ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 85,
    );
  }

  Future<void> _savePickedImage(XFile? picked) async {
    if (picked == null) return;
    final dirProvider =
        widget.documentsDirectory ?? getApplicationDocumentsDirectory;
    final dir = await dirProvider();
    final sep = dir.path.endsWith(Platform.pathSeparator)
        ? ''
        : Platform.pathSeparator;
    final target = File('${dir.path}${sep}avatar.jpg');
    final copyImage = widget.copyImage;
    if (copyImage != null) {
      await copyImage(picked.path, target.path);
    } else {
      await File(picked.path).copy(target.path);
    }
    await FileImage(target).evict();
    if (!mounted) return;
    await context.read<SettingsModel>().setAvatarPath(target.path);
  }

  Future<void> _chooseFromGallery() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final picked = await _pick(ImageSource.gallery);
      await _savePickedImage(picked);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _takePhoto() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final requestPermission =
          widget.requestCameraPermission ?? () => Permission.camera.request();
      final status = await requestPermission();
      if (!mounted) return;

      switch (status) {
        case PermissionStatus.granted:
        case PermissionStatus.limited:
        case PermissionStatus.provisional:
          final picked = await _pick(ImageSource.camera);
          await _savePickedImage(picked);
        case PermissionStatus.denied:
          _showSnackBar('Camera permission is needed to take a profile photo.');
        case PermissionStatus.restricted:
          _showSnackBar('Camera access is restricted by device policy.');
        case PermissionStatus.permanentlyDenied:
          await _showPermanentlyDeniedDialog();
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showPermanentlyDeniedDialog() async {
    final openSettingsFn = widget.openSettings ?? openAppSettings;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Camera permission required'),
        content: const Text(
          'Camera access was denied permanently. Open app settings to allow Camera permission for your profile photo.',
        ),
        actions: [
          TextButton(
            key: const ValueKey('permission-dialog-cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('open-settings-button'),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              unawaited(openSettingsFn());
            },
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final avatarPath = context.watch<SettingsModel>().avatarPath;
    final File? avatarFile =
        (avatarPath != null && File(avatarPath).existsSync())
        ? File(avatarPath)
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              key: const ValueKey('profile-avatar'),
              radius: 56,
              backgroundImage: avatarFile != null
                  ? FileImage(avatarFile)
                  : null,
              child: avatarFile == null
                  ? Text('R', style: Theme.of(context).textTheme.headlineLarge)
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            avatarFile == null
                ? 'No profile photo yet'
                : 'Profile photo saved in Documents',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const ValueKey('choose-photo-button'),
            onPressed: _busy ? null : _chooseFromGallery,
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Choose photo'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const ValueKey('take-photo-button'),
            onPressed: _busy ? null : _takePhoto,
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Take photo'),
          ),
        ],
      ),
    );
  }
}
