import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/features/personalization/presentation/personalization_screen.dart';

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

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthBackButton(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Create Account',
                          style: textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Start your AI nutrition journey',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              const AuthTextField(label: 'Full Name', hint: 'Enter your name'),
              const SizedBox(height: 16),

              const AuthTextField(label: 'Email', hint: 'Enter your Email'),
              const SizedBox(height: 16),

              const AuthTextField(
                label: 'Password',
                hint: 'Enter your password',
                obscureText: true,
                suffixIcon: Icon(
                  Icons.visibility_outlined,
                  size: 20,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 16),

              const AuthTextField(
                label: 'Confirm Password',
                hint: 'Re-enter your password',
                obscureText: true,
                suffixIcon: Icon(
                  Icons.visibility_outlined,
                  size: 20,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PersonalizationScreen(),
                    ),
                  );
                },
                child: const Text('Create Account'),
              ),
              const SizedBox(height: 12),

              const GoogleButton(),
              const SizedBox(height: 20),

              AuthFooter(
                question: 'Already have an account?',
                actionText: 'Sign In',
                onActionTap: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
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
