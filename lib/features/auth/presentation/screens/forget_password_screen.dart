
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

import '../../widgets/auth_back_button.dart';
import '../../widgets/auth_text_field.dart';
import 'login_screen.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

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
                    color: AppColors.primary.withValues(
                      alpha: 0.1,
                    ),
                    borderRadius: BorderRadius.circular(24),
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
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 8),

              // Description
              Text(
                l10n.forgotPasswordSubtitle,
                style: textTheme.bodyMedium,
              ),

              const SizedBox(height: 20),

              // Email field

              AuthTextField(
                label: l10n.email,
                hint: l10n.enterEmail,
                keyboardType: TextInputType.emailAddress,
              ),


              const SizedBox(height: 16),

              // Password reset action
              // TODO: Connect to Firebase Authentication.
              ElevatedButton(
                onPressed: () {},
                child: Text(l10n.sendResetLink),
              ),

              const SizedBox(height: 16),

              // Return to login
              Center(
                child: InkWell(
                  onTap: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LoginScreen(),
                    ),
                        (route) => false,
                  ),
                  child: Text(
                    l10n.backToSignIn,
                    style: textTheme.labelLarge?.copyWith(
                      color: AppColors.primary,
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
