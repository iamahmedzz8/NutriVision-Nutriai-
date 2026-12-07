
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/features/personalization/presentation/personalization_screen.dart';
import 'package:nutrivision/l10n/app_localizations.dart';
import 'package:nutrivision/core/di/injection_container.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

import '../utils/auth_error_message.dart';
import '../utils/auth_validators.dart';

import '../../widgets/auth_back_button.dart';
import '../../widgets/auth_footer.dart';
import '../../widgets/auth_text_field.dart';
import '../../widgets/google_button.dart';

import 'login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() =>
      _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameFieldKey =
  GlobalKey<AuthTextFieldState>();

  final _emailFieldKey =
  GlobalKey<AuthTextFieldState>();

  final _passwordFieldKey =
  GlobalKey<AuthTextFieldState>();

  final _confirmPasswordFieldKey =
  GlobalKey<AuthTextFieldState>();

  final _nameController =
  TextEditingController();

  final _emailController =
  TextEditingController();

  final _passwordController =
  TextEditingController();

  final _confirmPasswordController =
  TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  void _submit(BuildContext context) {
    final cubit = context.read<AuthCubit>();

    if (cubit.state.isLoading || cubit.isClosed) {
      return;
    }

    FocusScope.of(context).unfocus();

    if (_formKey.currentState?.validate() ?? false) {
      cubit.signUp(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      return;
    }

    final l10n = AppLocalizations.of(context);

    if (AuthValidators.fullName(
      _nameController.text,
      l10n,
    ) !=
        null) {
      _nameFieldKey.currentState?.shake();
    }

    if (AuthValidators.email(
      _emailController.text.trim(),
      l10n,
    ) !=
        null) {
      _emailFieldKey.currentState?.shake();
    }

    if (AuthValidators.password(
      _passwordController.text,
      l10n,
    ) !=
        null) {
      _passwordFieldKey.currentState?.shake();
    }

    if (AuthValidators.confirmPassword(
      _confirmPasswordController.text,
      _passwordController.text,
      l10n,
    ) !=
        null) {
      _confirmPasswordFieldKey.currentState
          ?.shake();
    }
  }

  void _openLogin(BuildContext context) {
    if (context.read<AuthCubit>().state.isLoading) {
      return;
    }

    FocusScope.of(context).unfocus();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    final l10n = AppLocalizations.of(context);

    return BlocProvider(
      create: (_) => sl<AuthCubit>(),

      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state.isLoading) {
            FocusScope.of(context).unfocus();
          }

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
          final isLoading = state.isLoading;
          final isEmailLoading =
              state.isEmailLoading;

          return PopScope(
            canPop: !isLoading,

            child: Scaffold(
              backgroundColor:
              context.nutriBackground,

              body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),

                  child: Form(
                    key: _formKey,

                    autovalidateMode:
                    AutovalidateMode
                        .onUserInteraction,

                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [
                        Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [
                            AbsorbPointer(
                              absorbing: isLoading,

                              child: Opacity(
                                opacity:
                                isLoading
                                    ? 0.5
                                    : 1,

                                child:
                                const AuthBackButton(),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                                children: [
                                  Text(
                                    l10n.createAccount,

                                    style: textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                      color: context
                                          .nutriTextPrimary,

                                      fontWeight:
                                      FontWeight.w800,
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 4,
                                  ),

                                  Text(
                                    l10n.signUpSubtitle,

                                    style: textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                      color: context
                                          .nutriTextSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        AuthTextField(
                          key: _nameFieldKey,

                          label: l10n.fullName,
                          hint: l10n.enterName,

                          enabled: !isLoading,

                          controller:
                          _nameController,

                          validator: (value) =>
                              AuthValidators.fullName(
                                value,
                                l10n,
                              ),
                        ),

                        const SizedBox(height: 16),

                        AuthTextField(
                          key: _emailFieldKey,

                          label: l10n.email,
                          hint: l10n.enterEmail,

                          enabled: !isLoading,

                          keyboardType:
                          TextInputType
                              .emailAddress,

                          controller:
                          _emailController,

                          validator: (value) =>
                              AuthValidators.email(
                                value,
                                l10n,
                              ),
                        ),

                        const SizedBox(height: 16),

                        AuthTextField(
                          key: _passwordFieldKey,

                          label: l10n.password,
                          hint: l10n.enterPassword,

                          enabled: !isLoading,
                          isPassword: true,

                          obscureText:
                          _obscurePassword,

                          controller:
                          _passwordController,

                          validator: (value) =>
                              AuthValidators.password(
                                value,
                                l10n,
                              ),

                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons
                                  .visibility_outlined
                                  : Icons
                                  .visibility_off_outlined,

                              size: 20,

                              color: context
                                  .nutriTextSecondary,
                            ),

                            onPressed: isLoading
                                ? null
                                : () {
                              setState(() {
                                _obscurePassword =
                                !_obscurePassword;
                              });
                            },
                          ),
                        ),

                        const SizedBox(height: 16),

                        AuthTextField(
                          key:
                          _confirmPasswordFieldKey,

                          label:
                          l10n.confirmPassword,

                          hint:
                          l10n.reEnterPassword,

                          enabled: !isLoading,
                          isPassword: true,

                          obscureText:
                          _obscureConfirmPassword,

                          controller:
                          _confirmPasswordController,

                          validator: (value) =>
                              AuthValidators
                                  .confirmPassword(
                                value,
                                _passwordController.text,
                                l10n,
                              ),

                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons
                                  .visibility_outlined
                                  : Icons
                                  .visibility_off_outlined,

                              size: 20,

                              color: context
                                  .nutriTextSecondary,
                            ),

                            onPressed: isLoading
                                ? null
                                : () {
                              setState(() {
                                _obscureConfirmPassword =
                                !_obscureConfirmPassword;
                              });
                            },
                          ),
                        ),

                        const SizedBox(height: 20),

                        ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () =>
                              _submit(context),

                          child: isEmailLoading
                              ? SizedBox(
                            height: 20,
                            width: 20,

                            child:
                            CircularProgressIndicator(
                              strokeWidth: 2,

                              color: colorScheme
                                  .onSurfaceVariant,
                            ),
                          )
                              : Text(
                            l10n.createAccount,
                          ),
                        ),

                        const SizedBox(height: 12),

                        const GoogleButton(),

                        const SizedBox(height: 20),

                        AbsorbPointer(
                          absorbing: isLoading,

                          child: Opacity(
                            opacity:
                            isLoading ? 0.5 : 1,

                            child: AuthFooter(
                              question:
                              l10n.alreadyHaveAccount,

                              actionText:
                              l10n.signIn,

                              onActionTap: () =>
                                  _openLogin(context),
                            ),
                          ),
                        ),
                      ],
                    ),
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
