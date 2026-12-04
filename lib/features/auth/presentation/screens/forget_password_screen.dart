
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

import '../../widgets/auth_back_button.dart';
import '../../widgets/auth_text_field.dart';
import 'login_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text)),
      );
  }

  Future<void> _sendResetLink() async {
    if (_isLoading) return;

    FocusScope.of(context).unfocus();

    final email = _emailController.text.trim();

    // Validation
    if (email.isEmpty) {
      _showMessage('Please enter your email');
      return;
    }

    if (!RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email)) {
      _showMessage('Please enter a valid email address');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      if (!mounted) return;

      _showMessage(
        'Reset link sent. Check your email (and spam folder).',
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      if (e.code == 'invalid-email') {
        _showMessage('Invalid email address');
      } else if (e.code == 'too-many-requests') {
        _showMessage(
          'Too many attempts. Please try again later',
        );
      } else if (e.code == 'network-request-failed') {
        _showMessage('No internet connection');
      } else if (e.code == 'user-not-found') {
        // Do not reveal whether an email is registered.
        _showMessage(
          'Reset link sent. Check your email (and spam folder).',
        );
      } else {
        _showMessage(
          'Something went wrong. Please try again',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final actionColor = context.isDarkMode
        ? const Color(0xFF80CFAD)
        : colorScheme.primary;

    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button
              const AuthBackButton(),

              const SizedBox(height: 20),

              // Password reset illustration
              AspectRatio(
                aspectRatio: 2.2,
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: actionColor.withValues(
                      alpha: 0.1,
                    ),
                    borderRadius:
                    BorderRadius.circular(24),
                  ),
                  child: const Text(
                    '🔐',
                    style: TextStyle(fontSize: 64),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Title
              Text(
                l10n.forgotPassword,
                style: textTheme.headlineMedium?.copyWith(
                  color: context.nutriTextPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 8),

              // Description
              Text(
                l10n.forgotPasswordSubtitle,
                style: textTheme.bodyMedium?.copyWith(
                  color: context.nutriTextSecondary,
                ),
              ),

              const SizedBox(height: 20),

              // Email field
              AuthTextField(
                controller: _emailController,
                label: l10n.email,
                hint: l10n.enterEmail,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 16),

              // Send reset link
              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : _sendResetLink,
                child: _isLoading
                    ? SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colorScheme.onPrimary,
                  ),
                )
                    : Text(l10n.sendResetLink),
              ),

              const SizedBox(height: 16),

              // Return to login
              Center(
                child: InkWell(
                  onTap: () =>
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(),
                        ),
                            (route) => false,
                      ),
                  child: Text(
                    l10n.backToSignIn,
                    style: textTheme.labelLarge?.copyWith(
                      color: actionColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
