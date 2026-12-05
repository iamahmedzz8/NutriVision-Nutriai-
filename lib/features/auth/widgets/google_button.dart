
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/features/personalization/presentation/personalization_screen.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

import '../data/google_auth_service.dart';

class GoogleButton extends StatefulWidget {
  const GoogleButton({super.key});

  @override
  State<GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<GoogleButton> {
  bool _isLoading = false;

  void _showMessage(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text)),
      );
  }

  Future<void> _onTap() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final success = await GoogleAuthService.signIn();

      if (!mounted) return;

      if (success) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const PersonalizationScreen(),
          ),
              (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('GOOGLE FIREBASE ERROR: ${e.code}');

      _showMessage(
        e.code == 'network-request-failed'
            ? 'No internet connection'
            : 'Google sign in failed. Please try again',
      );
    } catch (_) {
      debugPrint('GOOGLE SIGN IN FAILED');

      _showMessage(
        'Google sign in failed. Please try again',
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _isLoading ? null : _onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),

          backgroundColor: context.nutriSurface,
          foregroundColor: context.nutriTextPrimary,

          disabledBackgroundColor: context.nutriSurface,
          disabledForegroundColor:
          context.nutriTextSecondary,

          side: BorderSide(
            color: context.nutriBorder,
          ),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _isLoading
            ? SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: context.nutriTextPrimary,
          ),
        )
            : Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/images/google_logo.svg',
              width: 20,
              height: 20,
            ),

            const SizedBox(width: 12),

            Flexible(
              child: Text(
                l10n.continueWithGoogle,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: context.nutriTextPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
