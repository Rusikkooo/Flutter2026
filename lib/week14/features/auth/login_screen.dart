import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../profile/profile_model.dart';
import 'auth_model.dart';
import 'invalid_credentials_exception.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email is required';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Password is required';
    if (password.length < 8) return 'At least 8 characters';
    return null;
  }

  Future<void> _submit(AuthModel auth) async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final profile = context.read<ProfileModel>();
    final email = _emailController.text.trim();
    try {
      await auth.login(email, _passwordController.text);
      // The email is not a secret — it only feeds the profile initial.
      await profile.setEmail(email);
      // On success AuthModel.signedIn flips and the app swaps this screen
      // for the users list — nothing to navigate here.
    } on InvalidCredentialsException {
      _showError('Wrong email or password');
    } on PlatformException catch (e) {
      // The secure store refused the write (e.g. macOS without the
      // keychain entitlement). Say so instead of silently doing nothing.
      // The token is not part of e — safe to show the code.
      _showError('Could not save the sign-in securely (${e.code})');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('login-email'),
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              validator: _validateEmail,
            ),
            TextFormField(
              key: const Key('login-password'),
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: 'Password',
                suffixIcon: IconButton(
                  tooltip: _obscure ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              obscureText: _obscure,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              validator: _validatePassword,
              onFieldSubmitted: (_) => unawaited(_submit(auth)),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              key: const Key('login-submit'),
              onPressed: auth.busy ? null : () => unawaited(_submit(auth)),
              icon: auth.busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.login),
              label: Text(auth.busy ? 'Signing in...' : 'Sign in'),
            ),
          ],
        ),
      ),
    );
  }
}
