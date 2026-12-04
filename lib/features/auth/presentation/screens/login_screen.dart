
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/features/personalization/presentation/personalization_screen.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../utils/auth_error_message.dart';
import '../utils/auth_validators.dart';
import '../../widgets/auth_footer.dart';
import '../../widgets/auth_header.dart';
import '../../widgets/auth_text_field.dart';
import '../../widgets/google_button.dart';
import 'forget_password_screen.dart';
import 'sign_up_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    context.read<AuthCubit>().signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    return BlocProvider(
      create: (_) => AuthCubit(
        AuthRepositoryImpl(
          AuthRemoteDataSourceImpl(),
        ),
      ),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state.status == AuthStatus.success) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) =>
                const PersonalizationScreen(),
              ),
                  (route) => false,
            );
          } else if (
          state.status == AuthStatus.failure &&
              state.failure != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    authErrorMessage(
                      l10n,
                      state.failure!,
                    ),
                  ),
                ),
              );
          }
        },
        builder: (context, state) {
          final isLoading =
              state.status == AuthStatus.loading;

          return Scaffold(
            backgroundColor: context.nutriBackground,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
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
                        keyboardType:
                        TextInputType.emailAddress,
                        controller: _emailController,
                        validator: (v) =>
                            AuthValidators.email(v, l10n),
                      ),

                      const SizedBox(height: 16),

                      // Password
                      AuthTextField(
                        label: l10n.password,
                        hint: l10n.enterPassword,
                        obscureText: true,
                        controller: _passwordController,
                        validator: (v) =>
                            AuthValidators.password(
                              v,
                              l10n,
                            ),
                        suffixIcon: Icon(
                          Icons.visibility_outlined,
                          size: 20,
                          color: context.nutriTextSecondary,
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
                            color: context.isDarkMode
                                ? const Color(0xFF80CFAD)
                                : colorScheme.primary,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Sign In
                      ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () => _submit(context),
                        child: isLoading
                            ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorScheme.onPrimary,
                          ),
                        )
                            : Text(l10n.signIn),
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
            ),
          );
        },
      ),
    );
  }
}
