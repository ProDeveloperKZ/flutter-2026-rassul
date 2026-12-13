import 'package:flutter/material.dart';

class DevHostCard extends StatelessWidget {
  const DevHostCard({super.key, required this.activeHost, required this.onTap});

  final String activeHost;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        key: const ValueKey('dev-host-tile'),
        leading: const Icon(Icons.developer_mode),
        title: const Text('Developer: API host'),
        subtitle: Text(activeHost),
        trailing: const Icon(Icons.edit_outlined),
        onTap: onTap,
      ),
    );
  }
}

Future<String?> showDevHostDialog(
  BuildContext context, {
  required String currentHost,
  required String defaultHost,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) =>
        _DevHostDialog(currentHost: currentHost, defaultHost: defaultHost),
  );
}

class _DevHostDialog extends StatefulWidget {
  const _DevHostDialog({required this.currentHost, required this.defaultHost});

  final String currentHost;
  final String defaultHost;

  @override
  State<_DevHostDialog> createState() => _DevHostDialogState();
}

class _DevHostDialogState extends State<_DevHostDialog> {
  late final TextEditingController _controller;

  static const List<String> _presets = [
    'jsonplaceholder.typicode.com',
    '10.0.2.2:8080',
    'example.invalid',
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentHost);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Developer: API host'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final preset in _presets)
                ActionChip(
                  label: Text(preset),
                  onPressed: () => Navigator.of(context).pop(preset),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: 'Custom host',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(''),
          child: Text('Reset (${widget.defaultHost})'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
