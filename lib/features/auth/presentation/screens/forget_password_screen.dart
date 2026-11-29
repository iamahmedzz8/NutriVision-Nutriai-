import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import '../../widgets/auth_back_button.dart';
import '../../widgets/auth_text_field.dart';
import 'login_screen.dart';



class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AuthBackButton(),
              const SizedBox(height: 20),

              AspectRatio(
                aspectRatio: 2.2,
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Text('🔐', style: TextStyle(fontSize: 64)),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                'Forgot Password?',
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Enter your email and we'll send you a link to reset your password.",
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),

              const AuthTextField(label: 'Email', hint: 'ahmed@email.com'),
              const SizedBox(height: 16),

              // Later: replace the empty onPressed with the reset link action
              ElevatedButton(
                onPressed: () {},
                child: const Text('Send Reset Link'),
              ),
              const SizedBox(height: 16),

              Center(
                child: InkWell(
                  onTap: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                  ),
                  child: Text(
                    'Back to Sign In',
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