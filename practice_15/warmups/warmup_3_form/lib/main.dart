import 'package:flutter/material.dart';

String? validateEmail(String? value) {
  final trimmed = (value ?? '').trim();
  if (trimmed.isEmpty || !trimmed.contains('@') || !trimmed.contains('.')) {
    return 'Enter a valid email';
  }
  return null;
}

String? validateBudget(String? value) {
  final parsed = double.tryParse((value ?? '').trim());
  if (parsed == null || parsed <= 0) {
    return 'Budget must be positive';
  }
  return null;
}

void main() => runApp(const MaterialApp(home: TwoFieldFormScreen()));

class TwoFieldFormScreen extends StatefulWidget {
  const TwoFieldFormScreen({super.key});

  @override
  State<TwoFieldFormScreen> createState() => _TwoFieldFormScreenState();
}

class _TwoFieldFormScreenState extends State<TwoFieldFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _budgetController;
  String? _submittedSummary;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _budgetController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submittedSummary =
          '${_emailController.text.trim()} · \$${_budgetController.text.trim()}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Form Warm-up')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const ValueKey('email-field'),
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: validateEmail,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('budget-field'),
                controller: _budgetController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Budget'),
                validator: validateBudget,
              ),
              const SizedBox(height: 20),
              FilledButton(
                key: const ValueKey('submit-button'),
                onPressed: _submit,
                child: const Text('Submit'),
              ),
              if (_submittedSummary != null) ...[
                const SizedBox(height: 16),
                Text(_submittedSummary!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
