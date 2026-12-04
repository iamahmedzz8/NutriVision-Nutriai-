import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/features/personalization/presentation/personalization_screen.dart';
import 'package:nutrivision/l10n/app_localizations.dart';
import '../../widgets/auth_footer.dart';
import '../../widgets/auth_header.dart';
import '../../widgets/auth_text_field.dart';
import '../../widgets/google_button.dart';
import 'forget_password_screen.dart';
import 'sign_up_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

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
              // Welcome Header
              AuthHeader(
                title: l10n.welcomeBack,
                subtitle: l10n.signInSubtitle,
              ),

              const SizedBox(height: 24),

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

              const SizedBox(height: 12),

              // Forgot Password
              InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                    const ForgotPasswordScreen(),
                  ),
                ),
                child: Text(
                  l10n.forgotPassword,
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Sign In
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
                child: Text(l10n.signIn),
              ),

              const SizedBox(height: 12),

              // Google Sign In
              const GoogleButton(),

              const SizedBox(height: 20),

              // Create Account
              AuthFooter(
                question: l10n.dontHaveAccount,
                actionText: l10n.createAccount,
                onActionTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                    const SignUpScreen(),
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
