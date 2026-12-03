import 'package:flutter/material.dart';

class NewUserFormFields extends StatelessWidget {
  const NewUserFormFields({
    required this.nameController,
    required this.usernameController,
    required this.emailController,
    required this.usernameFocus,
    required this.emailFocus,
    required this.enabled,
    required this.onDismissKeyboard,
    required this.validateName,
    required this.validateUsername,
    required this.validateEmail,
    required this.onSubmit,
    super.key,
  });

  final TextEditingController nameController;
  final TextEditingController usernameController;
  final TextEditingController emailController;
  final FocusNode usernameFocus;
  final FocusNode emailFocus;
  final bool enabled;
  final TapRegionCallback onDismissKeyboard;
  final FormFieldValidator<String> validateName;
  final FormFieldValidator<String> validateUsername;
  final FormFieldValidator<String> validateEmail;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          key: const ValueKey('new-user-name'),
          controller: nameController,
          enabled: enabled,
          decoration: const InputDecoration(
            labelText: 'Name',
            border: OutlineInputBorder(),
          ),
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => usernameFocus.requestFocus(),
          onTapOutside: onDismissKeyboard,
          validator: validateName,
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const ValueKey('new-user-username'),
          controller: usernameController,
          focusNode: usernameFocus,
          enabled: enabled,
          decoration: const InputDecoration(
            labelText: 'Username',
            border: OutlineInputBorder(),
          ),
          autocorrect: false,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => emailFocus.requestFocus(),
          onTapOutside: onDismissKeyboard,
          validator: validateUsername,
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const ValueKey('new-user-email'),
          controller: emailController,
          focusNode: emailFocus,
          enabled: enabled,
          decoration: const InputDecoration(
            labelText: 'Email',
            hintText: 'name@example.com',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => onSubmit(),
          onTapOutside: onDismissKeyboard,
          validator: validateEmail,
        ),
      ],
    );
  }
}
