
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

import '../data/google_auth_service.dart';
import '../presentation/cubit/auth_cubit.dart';
import '../presentation/cubit/auth_state.dart';

class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final isLoading = state.isLoading;
        final isGoogleLoading = state.isGoogleLoading;

        return SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: isLoading
                ? null
                : () {
              context
                  .read<AuthCubit>()
                  .signInWithGoogle(
                GoogleAuthService.signIn,
              );
            },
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
            child: isGoogleLoading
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
              mainAxisAlignment:
              MainAxisAlignment.center,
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
                    style: theme.textTheme.labelLarge
                        ?.copyWith(
                      color: isLoading
                          ? context.nutriTextSecondary
                          : context.nutriTextPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
