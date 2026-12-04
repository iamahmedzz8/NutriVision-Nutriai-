
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/features/personalization/presentation/personalization_screen.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

import '../../widgets/auth_back_button.dart';
import '../../widgets/auth_footer.dart';
import '../../widgets/auth_text_field.dart';
import '../../widgets/google_button.dart';
import 'login_screen.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthBackButton(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.createAccount,
                          style: textTheme.headlineMedium
                              ?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.signUpSubtitle,
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Full Name
              AuthTextField(
                label: l10n.fullName,
                hint: l10n.enterName,
              ),

              const SizedBox(height: 16),

              // Email

              AuthTextField(
                label: l10n.email,
                hint: l10n.enterEmail,
                keyboardType: TextInputType.emailAddress,
              ),


              const SizedBox(height: 16),

              // Password
              AuthTextField(
                label: l10n.password,
                hint: l10n.enterPassword,
                obscureText: true,
                suffixIcon: const Icon(
                  Icons.visibility_outlined,
                  size: 20,
                  color: AppColors.secondaryText,
                ),
              ),

              const SizedBox(height: 16),

              // Confirm Password
              AuthTextField(
                label: l10n.confirmPassword,
                hint: l10n.reEnterPassword,
                obscureText: true,
                suffixIcon: const Icon(
                  Icons.visibility_outlined,
                  size: 20,
                  color: AppColors.secondaryText,
                ),
              ),

              const SizedBox(height: 20),

              // Create Account
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                      const PersonalizationScreen(),
                    ),
                  );
                },
                child: Text(l10n.createAccount),
              ),

              const SizedBox(height: 12),

              // Google Sign Up
              const GoogleButton(),

              const SizedBox(height: 20),

              // Sign In
              AuthFooter(
                question: l10n.alreadyHaveAccount,
                actionText: l10n.signIn,
                onActionTap: () =>
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LoginScreen(),
                      ),
                          (route) => false,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
