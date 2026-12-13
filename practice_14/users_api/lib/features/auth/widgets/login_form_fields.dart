import 'package:flutter/material.dart';

class LoginFormFields extends StatelessWidget {
  const LoginFormFields({
    required this.emailController,
    required this.passwordController,
    required this.passwordFocus,
    required this.enabled,
    required this.obscurePassword,
    required this.onToggleObscure,
    required this.onDismissKeyboard,
    required this.validateEmail,
    required this.validatePassword,
    required this.onSubmit,
    super.key,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final FocusNode passwordFocus;
  final bool enabled;
  final bool obscurePassword;
  final VoidCallback onToggleObscure;
  final TapRegionCallback onDismissKeyboard;
  final FormFieldValidator<String> validateEmail;
  final FormFieldValidator<String> validatePassword;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          key: const ValueKey('login-email'),
          controller: emailController,
          enabled: enabled,
          decoration: const InputDecoration(
            labelText: 'Email',
            hintText: 'name@kbtu.kz',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => passwordFocus.requestFocus(),
          onTapOutside: onDismissKeyboard,
          validator: validateEmail,
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const ValueKey('login-password'),
          controller: passwordController,
          focusNode: passwordFocus,
          enabled: enabled,
          obscureText: obscurePassword,
          decoration: InputDecoration(
            labelText: 'Password',
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              onPressed: enabled ? onToggleObscure : null,
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => onSubmit(),
          onTapOutside: onDismissKeyboard,
          validator: validatePassword,
        ),
      ],
    );
  }
}
