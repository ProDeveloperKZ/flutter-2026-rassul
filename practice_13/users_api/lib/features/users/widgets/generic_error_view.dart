import 'package:flutter/material.dart';

class GenericErrorView extends StatelessWidget {
  const GenericErrorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.report_problem_outlined, size: 56),
            const SizedBox(height: 16),
            Text(
              'Unexpected response',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'The server returned data in an unexpected format. Please report this issue.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
