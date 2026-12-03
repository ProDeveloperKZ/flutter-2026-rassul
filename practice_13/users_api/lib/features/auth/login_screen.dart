import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../users/users_model.dart';
import 'auth_model.dart';
import 'widgets/login_form_fields.dart';
import 'widgets/login_header.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _obscurePassword = true;
  bool _submitting = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _dismissKeyboard(PointerDownEvent event) {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  String? _validateEmail(String? value) {
    final email = (value ?? '').trim();
    final at = email.indexOf('@');
    final dot = email.indexOf('.', at + 1);
    if (at <= 0 ||
        dot <= at + 1 ||
        dot == email.length - 1 ||
        email.contains(' ') ||
        at != email.lastIndexOf('@')) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').length < 8) {
      return 'Password must contain at least 8 characters';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _submitting = true);
    try {
      await context.read<AuthModel>().login(_email.text, _password.text);
      if (!mounted) return;
      unawaited(context.read<UsersModel>().load());
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LoginHeader(),
              const SizedBox(height: 24),
              LoginFormFields(
                emailController: _email,
                passwordController: _password,
                passwordFocus: _passwordFocus,
                enabled: !_submitting,
                obscurePassword: _obscurePassword,
                onToggleObscure: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                onDismissKeyboard: _dismissKeyboard,
                validateEmail: _validateEmail,
                validatePassword: _validatePassword,
                onSubmit: () => unawaited(_submit()),
              ),
              const SizedBox(height: 24),
              FilledButton(
                key: const ValueKey('login-submit'),
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Sign in'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
