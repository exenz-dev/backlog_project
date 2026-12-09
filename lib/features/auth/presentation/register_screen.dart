import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/validation/account_validators.dart';
import 'auth_error_card.dart';
import 'auth_providers.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    ref.read(authControllerProvider.notifier).clearError();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final success = await ref.read(authControllerProvider.notifier).signUp(
          email: _emailController.text,
          password: _passwordController.text,
          username: _usernameController.text,
        );
    if (success && mounted) {
      context.go(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final authAction = ref.watch(authControllerProvider);
    final isLoading = authAction.isLoading;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.authRegisterTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(spacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        l10n.authRegisterSubtitle,
                        style: context.textTheme.bodyLarge?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: spacing.lg),
                      if (authAction.hasError) ...<Widget>[
                        AuthErrorCard(error: authAction.error!),
                        SizedBox(height: spacing.md),
                      ],
                      TextFormField(
                        key: const ValueKey<String>('register-username-field'),
                        controller: _usernameController,
                        enabled: !isLoading,
                        textInputAction: TextInputAction.next,
                        autofillHints: const <String>[AutofillHints.username],
                        decoration: InputDecoration(
                          labelText: l10n.authUsernameLabel,
                          helperText: l10n.editProfileUsernameHelper,
                          helperMaxLines: 2,
                          prefixText: '@',
                        ),
                        validator: (String? value) {
                          return switch (AccountValidators.validateUsername(
                            value ?? '',
                          )) {
                            UsernameValidationError.empty =>
                              l10n.validationUsernameRequired,
                            UsernameValidationError.invalidFormat =>
                              l10n.validationUsernameInvalid,
                            null => null,
                          };
                        },
                      ),
                      SizedBox(height: spacing.md),
                      TextFormField(
                        key: const ValueKey<String>('register-email-field'),
                        controller: _emailController,
                        enabled: !isLoading,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const <String>[AutofillHints.email],
                        decoration: InputDecoration(
                          labelText: l10n.authEmailLabel,
                          prefixIcon: const Icon(Icons.email_outlined),
                        ),
                        validator: (String? value) {
                          return switch (AccountValidators.validateEmail(
                            value ?? '',
                          )) {
                            EmailValidationError.empty =>
                              l10n.validationEmailRequired,
                            EmailValidationError.invalid =>
                              l10n.validationEmailInvalid,
                            null => null,
                          };
                        },
                      ),
                      SizedBox(height: spacing.md),
                      TextFormField(
                        key: const ValueKey<String>('register-password-field'),
                        controller: _passwordController,
                        enabled: !isLoading,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.next,
                        autofillHints: const <String>[
                          AutofillHints.newPassword,
                        ],
                        decoration: InputDecoration(
                          labelText: l10n.authPasswordLabel,
                          helperText: l10n.authPasswordHelper,
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? l10n.authShowPasswordTooltip
                                : l10n.authHidePasswordTooltip,
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                        validator: (String? value) {
                          return switch (AccountValidators.validatePassword(
                            value ?? '',
                          )) {
                            PasswordValidationError.empty =>
                              l10n.validationPasswordRequired,
                            PasswordValidationError.tooShort =>
                              l10n.validationPasswordTooShort,
                            null => null,
                          };
                        },
                      ),
                      SizedBox(height: spacing.md),
                      TextFormField(
                        key: const ValueKey<String>(
                          'register-confirm-password-field',
                        ),
                        controller: _confirmPasswordController,
                        enabled: !isLoading,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: l10n.authConfirmPasswordLabel,
                          prefixIcon: const Icon(Icons.lock_outline),
                        ),
                        validator: (String? value) {
                          if ((value ?? '') != _passwordController.text) {
                            return l10n.validationPasswordMismatch;
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: spacing.lg),
                      FilledButton(
                        key: const ValueKey<String>('register-submit-button'),
                        onPressed: isLoading ? null : _submit,
                        child: isLoading
                            ? SizedBox(
                                height: spacing.iconSm,
                                width: spacing.iconSm,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l10n.authRegisterButton),
                      ),
                      SizedBox(height: spacing.lg),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            l10n.authHasAccountPrompt,
                            style: context.textTheme.bodyMedium,
                          ),
                          TextButton(
                            onPressed: isLoading
                                ? null
                                : () {
                                    ref
                                        .read(authControllerProvider.notifier)
                                        .clearError();
                                    context.pushReplacement(AppRoutes.login);
                                  },
                            child: Text(l10n.authLoginTitle),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
