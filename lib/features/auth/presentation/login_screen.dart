import 'package:flutter/material.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import '../widgets/auth_footer.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/google_button.dart';
import 'forget_password_screen.dart';
import 'sign_up_screen.dart';


class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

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
              const AuthHeader(
                title: 'Welcome Back',
                subtitle: 'Sign in to continue your journey.',
              ),
              const SizedBox(height: 24),

              // Later: pass a TextEditingController here
              const AuthTextField(label: 'Email', hint: 'Enter your Email'),
              const SizedBox(height: 16),

              // Later: pass a controller and a toggle for obscureText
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
              const SizedBox(height: 12),

              InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ForgotPasswordScreen(),
                  ),
                ),
                child: Text(
                  'Forgot Password?',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Later: replace the empty onPressed with the sign in action
              ElevatedButton(onPressed: () {}, child: const Text('Sign In')),
              const SizedBox(height: 12),

              const GoogleButton(),
              const SizedBox(height: 20),

              AuthFooter(
                question: "Don't have an account?",
                actionText: 'Create Account',
                onActionTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SignUpScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}