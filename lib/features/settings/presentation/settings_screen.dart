import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/config/supabase_provider.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/validation/account_validators.dart';
import '../../../core/widgets/password_strength_indicator.dart';
import 'theme_controller.dart';

/// Versión actual de la app mostrada al pie de Ajustes (sobreescribible en tests).
final settingsAppVersionProvider = FutureProvider<String>((Ref ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    if (info.version.isEmpty) {
      return '1.0.0';
    }
    return info.buildNumber.isNotEmpty
        ? '${info.version}+${info.buildNumber}'
        : info.version;
  } catch (_) {
    return '1.0.0';
  }
});

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _accountBusy = false;

  Future<void> _openChangePasswordDialog() async {
    final l10n = context.l10n;
    final accountActions = ref.read(accountActionsPortProvider);
    if (accountActions == null) {
      return;
    }

    final result = await showDialog<({String current, String next})>(
      context: context,
      builder: (BuildContext dialogContext) => const _ChangePasswordDialog(),
    );

    if (result == null || !mounted) {
      return;
    }

    setState(() {
      _accountBusy = true;
    });

    try {
      await accountActions.changePassword(
        currentPassword: result.current,
        newPassword: result.next,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsPasswordChangedMessage)),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizedFailureMessage(error, l10n))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _accountBusy = false;
        });
      }
    }
  }

  Future<void> _exportMyData() async {
    final l10n = context.l10n;
    final accountActions = ref.read(accountActionsPortProvider);
    if (accountActions == null) {
      return;
    }

    setState(() {
      _accountBusy = true;
    });

    String? jsonText;
    try {
      jsonText = await accountActions.exportMyData();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedFailureMessage(error, l10n))),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _accountBusy = false;
        });
      }
    }

    if (jsonText != null && mounted) {
      final exported = jsonText;
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) {
          return _ExportDataDialog(jsonText: exported);
        },
      );
    }
  }

  Future<void> _confirmSignOut() async {
    final l10n = context.l10n;
    final accountActions = ref.read(accountActionsPortProvider);
    if (accountActions == null) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.settingsSignOutDialogTitle),
          content: Text(l10n.settingsSignOutDialogMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              key: const ValueKey<String>('confirm-sign-out-button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.settingsSignOutConfirm),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() {
      _accountBusy = true;
    });

    try {
      await accountActions.signOut();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsSignedOutMessage)),
      );
      context.go(AppRoutes.profile);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizedFailureMessage(error, l10n))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _accountBusy = false;
        });
      }
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final l10n = context.l10n;
    final accountActions = ref.read(accountActionsPortProvider);
    final session = ref.read(authSessionProvider);
    if (accountActions == null || session == null) {
      return;
    }

    final expectedHandle = ref.read(currentUsernameProvider) ?? session.email;

    final password = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return _DeleteAccountDialog(expectedHandle: expectedHandle);
      },
    );

    if (password == null || password.isEmpty || !mounted) {
      return;
    }

    setState(() {
      _accountBusy = true;
    });

    try {
      await accountActions.deleteAccount(password: password);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsAccountDeletedMessage)),
      );
      context.go(AppRoutes.profile);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizedFailureMessage(error, l10n))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _accountBusy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final selectedThemeId = ref.watch(themeControllerProvider);
    final registry = ref.watch(themeRegistryProvider);
    final supabaseStatus = ref.watch(supabaseStatusProvider);
    final session = ref.watch(authSessionProvider);
    final currentUsername = ref.watch(currentUsernameProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: EdgeInsets.all(spacing.md),
        children: <Widget>[
          _SectionHeader(title: l10n.settingsAppearanceSection),
          SizedBox(height: spacing.sm),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    spacing.md,
                    spacing.md,
                    spacing.md,
                    spacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.settingsThemeTitle,
                        style: context.textTheme.titleMedium,
                      ),
                      SizedBox(height: spacing.xs),
                      Text(
                        l10n.settingsThemeDescription,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                _ThemeOptionTile(
                  key: const ValueKey<String>('theme-option-system'),
                  icon: Icons.brightness_auto_outlined,
                  title: l10n.themeOptionSystem,
                  subtitle: l10n.themeOptionSystemSubtitle,
                  selected: selectedThemeId == null,
                  onTap: () => ref
                      .read(themeControllerProvider.notifier)
                      .selectTheme(null),
                ),
                for (final definition in registry.all) ...<Widget>[
                  const Divider(),
                  _ThemeOptionTile(
                    key: ValueKey<String>('theme-option-${definition.id}'),
                    icon: _iconForTheme(definition),
                    title: _titleForTheme(definition.id, l10n),
                    subtitle: _subtitleForTheme(definition.id, l10n),
                    selected: selectedThemeId == definition.id,
                    onTap: () => ref
                        .read(themeControllerProvider.notifier)
                        .selectTheme(definition.id),
                  ),
                ],
              ],
            ),
          ),
          if (session != null) ...<Widget>[
            SizedBox(height: spacing.lg),
            _SectionHeader(title: l10n.settingsAccountSection),
            SizedBox(height: spacing.sm),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: <Widget>[
                  ListTile(
                    key: const ValueKey<String>('settings-active-account-tile'),
                    leading: Icon(
                      Icons.account_circle_outlined,
                      color: context.colorScheme.primary,
                    ),
                    title: Text(
                      currentUsername != null && currentUsername.isNotEmpty
                          ? '@$currentUsername'
                          : l10n.settingsActiveAccountLabel,
                    ),
                    subtitle: Text(session.email),
                  ),
                  const Divider(),
                  ListTile(
                    key: const ValueKey<String>('settings-change-password-tile'),
                    enabled: !_accountBusy,
                    leading: const Icon(Icons.password_outlined),
                    title: Text(l10n.settingsChangePasswordTitle),
                    subtitle: Text(l10n.settingsChangePasswordSubtitle),
                    onTap: _openChangePasswordDialog,
                  ),
                  const Divider(),
                  ListTile(
                    key: const ValueKey<String>('settings-blocked-users-tile'),
                    enabled: !_accountBusy,
                    leading: const Icon(Icons.block_outlined),
                    title: Text(l10n.settingsBlockedUsersTitle),
                    subtitle: Text(l10n.settingsBlockedUsersSubtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.blockedUsers),
                  ),
                  const Divider(),
                  ListTile(
                    key: const ValueKey<String>('settings-export-data-tile'),
                    enabled: !_accountBusy,
                    leading: const Icon(Icons.download_outlined),
                    title: Text(l10n.settingsExportDataTitle),
                    subtitle: Text(l10n.settingsExportDataSubtitle),
                    onTap: _exportMyData,
                  ),
                  const Divider(),
                  ListTile(
                    key: const ValueKey<String>('settings-sign-out-tile'),
                    enabled: !_accountBusy,
                    leading: const Icon(Icons.logout_outlined),
                    title: Text(l10n.settingsSignOutTitle),
                    subtitle: Text(l10n.settingsSignOutSubtitle),
                    onTap: _confirmSignOut,
                  ),
                  const Divider(),
                  ListTile(
                    key: const ValueKey<String>('settings-delete-account-tile'),
                    enabled: !_accountBusy,
                    leading: Icon(
                      Icons.delete_forever_outlined,
                      color: context.colorScheme.error,
                    ),
                    title: Text(
                      l10n.settingsDeleteAccountTitle,
                      style: context.textTheme.bodyLarge?.copyWith(
                        color: context.colorScheme.error,
                      ),
                    ),
                    subtitle: Text(l10n.settingsDeleteAccountSubtitle),
                    trailing: _accountBusy
                        ? SizedBox(
                            height: spacing.iconSm,
                            width: spacing.iconSm,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : null,
                    onTap: _confirmDeleteAccount,
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: spacing.lg),
          _SectionHeader(title: l10n.settingsFeedbackSection),
          SizedBox(height: spacing.sm),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              key: const ValueKey<String>('settings-feedback-tile'),
              leading: const Icon(Icons.feedback_outlined),
              title: Text(l10n.settingsSendFeedbackTitle),
              subtitle: Text(l10n.settingsSendFeedbackSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.feedback),
            ),
          ),
          SizedBox(height: spacing.lg),
          _SectionHeader(title: l10n.settingsLegalSection),
          SizedBox(height: spacing.sm),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              key: const ValueKey<String>('settings-privacy-policy-tile'),
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(l10n.settingsPrivacyPolicyTitle),
              subtitle: Text(l10n.settingsPrivacyPolicySubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.privacyPolicy),
            ),
          ),
          SizedBox(height: spacing.lg),
          _SectionHeader(title: l10n.supabaseStatusSection),
          SizedBox(height: spacing.sm),
          Card(
            child: ListTile(
              leading: Icon(
                supabaseStatus.isConfigured
                    ? Icons.cloud_done_outlined
                    : Icons.cloud_off_outlined,
                color: supabaseStatus.isConfigured
                    ? context.colorScheme.primary
                    : context.colorScheme.error,
              ),
              title: Text(
                supabaseStatus.isConfigured
                    ? l10n.supabaseStatusConnected
                    : switch (supabaseStatus.state) {
                        SupabaseConnectionState.missingConfig =>
                          l10n.supabaseMissingConfigTitle,
                        SupabaseConnectionState.invalidConfig =>
                          l10n.supabaseInvalidConfigTitle,
                        SupabaseConnectionState.initializationError =>
                          l10n.supabaseInitErrorTitle,
                        SupabaseConnectionState.configured =>
                          l10n.supabaseStatusConnected,
                      },
              ),
              subtitle: supabaseStatus.isConfigured
                  ? null
                  : Text(
                      switch (supabaseStatus.state) {
                        SupabaseConnectionState.missingConfig =>
                          l10n.supabaseMissingConfigMessage(
                            supabaseStatus.missingKeys.join(', '),
                          ),
                        SupabaseConnectionState.invalidConfig =>
                          l10n.supabaseInvalidConfigMessage,
                        SupabaseConnectionState.initializationError =>
                          l10n.supabaseInitErrorMessage,
                        SupabaseConnectionState.configured => '',
                      },
                    ),
            ),
          ),
          SizedBox(height: spacing.lg),
          const _AppVersionFooter(),
        ],
      ),
    );
  }

  IconData _iconForTheme(AppThemeDefinition definition) {
    return switch (definition.brightness) {
      Brightness.light => Icons.light_mode_outlined,
      Brightness.dark => Icons.dark_mode_outlined,
    };
  }

  String _titleForTheme(String id, AppLocalizations l10n) {
    return switch (id) {
      AppThemeIds.light => l10n.themeOptionLight,
      AppThemeIds.dark => l10n.themeOptionDark,
      _ => id,
    };
  }

  String? _subtitleForTheme(String id, AppLocalizations l10n) {
    return switch (id) {
      AppThemeIds.light => l10n.themeOptionLightSubtitle,
      AppThemeIds.dark => l10n.themeOptionDarkSubtitle,
      _ => null,
    };
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    Navigator.of(context).pop((
      current: _currentController.text,
      next: _newController.text,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;

    return AlertDialog(
      title: Text(l10n.settingsChangePasswordDialogTitle),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                key: const ValueKey<String>('change-password-current-field'),
                controller: _currentController,
                obscureText: _obscure,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.settingsCurrentPasswordLabel,
                  suffixIcon: IconButton(
                    tooltip: _obscure
                        ? l10n.authShowPasswordTooltip
                        : l10n.authHidePasswordTooltip,
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (String? value) {
                  if ((value ?? '').isEmpty) {
                    return l10n.validationPasswordRequired;
                  }
                  return null;
                },
              ),
              SizedBox(height: spacing.sm),
              TextFormField(
                key: const ValueKey<String>('change-password-new-field'),
                controller: _newController,
                obscureText: _obscure,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.settingsNewPasswordLabel,
                  helperText: l10n.authPasswordHelper,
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
              if (_newController.text.isNotEmpty) ...<Widget>[
                SizedBox(height: spacing.xs),
                PasswordStrengthIndicator(password: _newController.text),
              ],
              SizedBox(height: spacing.sm),
              TextFormField(
                key: const ValueKey<String>('change-password-confirm-field'),
                controller: _confirmController,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.settingsConfirmNewPasswordLabel,
                ),
                validator: (String? value) {
                  if ((value ?? '') != _newController.text) {
                    return l10n.validationPasswordMismatch;
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const ValueKey<String>('confirm-change-password-button'),
          onPressed: _submit,
          child: Text(l10n.settingsChangePasswordConfirm),
        ),
      ],
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({required this.expectedHandle});

  final String expectedHandle;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _handleController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phraseController = TextEditingController();
  bool _obscurePassword = true;

  bool _canConfirm(String requiredPhrase) {
    var typedHandle = _handleController.text.trim();
    if (typedHandle.startsWith('@')) {
      typedHandle = typedHandle.substring(1).trim();
    }
    final handleMatches =
        typedHandle.toLowerCase() == widget.expectedHandle.toLowerCase();
    final hasPassword = _passwordController.text.isNotEmpty;
    final phraseMatches = _phraseController.text.trim() == requiredPhrase;
    return handleMatches && hasPassword && phraseMatches;
  }

  @override
  void dispose() {
    _handleController.dispose();
    _passwordController.dispose();
    _phraseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final requiredPhrase = l10n.settingsDeleteAccountPhraseValue;
    final canConfirm = _canConfirm(requiredPhrase);

    return AlertDialog(
      title: Text(l10n.settingsDeleteAccountDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.settingsDeleteAccountDialogMessage(
                widget.expectedHandle,
                requiredPhrase,
              ),
            ),
            SizedBox(height: spacing.md),
            TextField(
              key: const ValueKey<String>('delete-account-confirm-field'),
              controller: _handleController,
              autofocus: true,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.settingsDeleteAccountFieldLabel(
                  widget.expectedHandle,
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            SizedBox(height: spacing.sm),
            TextField(
              key: const ValueKey<String>('delete-account-password-field'),
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.settingsDeleteAccountPasswordLabel,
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
              onChanged: (_) => setState(() {}),
            ),
            SizedBox(height: spacing.sm),
            TextField(
              key: const ValueKey<String>('delete-account-phrase-field'),
              controller: _phraseController,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l10n.settingsDeleteAccountPhraseLabel(
                  requiredPhrase,
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const ValueKey<String>('confirm-delete-account-button'),
          style: FilledButton.styleFrom(
            backgroundColor: context.colorScheme.error,
            foregroundColor: context.colorScheme.onError,
          ),
          onPressed: canConfirm
              ? () => Navigator.of(context).pop(_passwordController.text)
              : null,
          child: Text(l10n.settingsDeleteAccountConfirm),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        title,
        style: context.textTheme.titleSmall?.copyWith(
          color: context.colorScheme.primary,
        ),
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: Icon(
          selected ? Icons.check_circle : Icons.radio_button_unchecked,
          color: selected
              ? context.colorScheme.primary
              : context.colorScheme.onSurfaceVariant,
        ),
        selected: selected,
        onTap: onTap,
      ),
    );
  }
}

class _ExportDataDialog extends StatefulWidget {
  const _ExportDataDialog({required this.jsonText});

  final String jsonText;

  @override
  State<_ExportDataDialog> createState() => _ExportDataDialogState();
}

class _ExportDataDialogState extends State<_ExportDataDialog> {
  bool _sharing = false;

  Future<void> _shareJsonFile() async {
    if (_sharing) {
      return;
    }
    setState(() => _sharing = true);
    try {
      final bytes = Uint8List.fromList(utf8.encode(widget.jsonText));
      final file = XFile.fromData(
        bytes,
        mimeType: 'application/json',
        name: 'backlog-project-datos.json',
      );
      await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[file],
          text: context.l10n.exportDataDialogTitle,
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.exportDataErrorMessage)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sharing = false);
      }
    }
  }

  Future<void> _copyJson() async {
    await Clipboard.setData(ClipboardData(text: widget.jsonText));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.l10n.exportDataCopiedMessage)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final preview = widget.jsonText.length > 1200
        ? '${widget.jsonText.substring(0, 1200)}\n…'
        : widget.jsonText;

    return AlertDialog(
      key: const ValueKey<String>('export-data-dialog'),
      title: Text(l10n.exportDataDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.exportDataDialogSubtitle,
              style: context.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: spacing.md),
            Container(
              padding: EdgeInsets.all(spacing.sm),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(spacing.radiusSm),
              ),
              child: SelectableText(
                preview,
                style: context.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        TextButton.icon(
          key: const ValueKey<String>('export-data-copy-button'),
          onPressed: _copyJson,
          icon: const Icon(Icons.copy_outlined),
          label: Text(l10n.exportDataCopyButton),
        ),
        FilledButton.icon(
          key: const ValueKey<String>('export-data-share-button'),
          onPressed: _sharing ? null : _shareJsonFile,
          icon: _sharing
              ? SizedBox(
                  width: spacing.iconSm,
                  height: spacing.iconSm,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.share_outlined),
          label: Text(l10n.exportDataShareButton),
        ),
      ],
    );
  }
}

class _AppVersionFooter extends ConsumerWidget {
  const _AppVersionFooter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final versionAsync = ref.watch(settingsAppVersionProvider);
    final version = versionAsync.asData?.value;
    if (version == null || version.isEmpty) {
      return const SizedBox.shrink();
    }

    return Center(
      child: InkWell(
        key: const ValueKey<String>('settings-app-version-footer'),
        borderRadius: BorderRadius.circular(spacing.radiusSm),
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: version));
          if (!context.mounted) {
            return;
          }
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                duration: const Duration(seconds: 2),
                content: Text(l10n.settingsAppVersionCopied(version)),
              ),
            );
        },
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.md,
            vertical: spacing.sm,
          ),
          child: Text(
            '${l10n.appTitle} · ${l10n.settingsAppVersionLabel(version)}',
            style: context.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
