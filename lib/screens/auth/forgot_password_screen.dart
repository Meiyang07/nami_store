import 'package:flutter/material.dart';

import '../../config/routes.dart';
import 'widgets/auth_shell.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Reset Password',
      subtitle:
          'Enter your email. This demo shows the reset flow without sending a real email.',
      child: _sent
          ? Column(
              children: [
                const Icon(
                  Icons.mark_email_read_outlined,
                  size: 64,
                ),
                const SizedBox(height: 18),
                const Text(
                  'Reset instructions simulated successfully.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed(
                        AppRoutes.login,
                      );
                    },
                    child: const Text('BACK TO LOGIN'),
                  ),
                ),
              ],
            )
          : Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty || !text.contains('@')) {
                        return 'Enter a valid email.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        if (_formKey.currentState?.validate() ?? false) {
                          setState(() {
                            _sent = true;
                          });
                        }
                      },
                      child: const Text('SEND RESET INSTRUCTIONS'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
