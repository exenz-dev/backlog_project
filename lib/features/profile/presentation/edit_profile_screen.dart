import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../../../core/validation/account_validators.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/username_availability_indicator.dart';
import '../domain/avatar_file.dart';
import '../domain/user_profile.dart';
import 'image_crop_screen.dart';
import 'profile_avatar.dart';
import 'profile_controller.dart';
import 'profile_header_card.dart';

enum _ProfileMediaTarget { avatar, banner }

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  static const Duration _usernameCheckDebounce = Duration(milliseconds: 400);

  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();

  bool _initialized = false;
  bool _savingProfile = false;
  bool _allowDiscardPop = false;
  String? _errorMessage;

  Uint8List? _pendingAvatarBytes;
  bool _pendingRemoveAvatar = false;
  Uint8List? _pendingBannerBytes;
  bool _pendingRemoveBanner = false;

  Timer? _usernameCheckTimer;
  int _usernameCheckId = 0;
  UsernameAvailabilityState _usernameAvailability =
      UsernameAvailabilityState.idle;

  @override
  void dispose() {
    _usernameCheckTimer?.cancel();
    _displayNameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _syncControllersIfNeeded(UserProfile profile) {
    if (_initialized) {
      return;
    }
    _displayNameController.text = profile.displayName;
    _usernameController.text = profile.username;
    _bioController.text = profile.bio;
    _initialized = true;
  }

  bool _hasTextChanges(UserProfile profile) {
    final currentDisplay = _displayNameController.text.trim();
    final currentUsername = AccountValidators.normalizeUsername(
      _usernameController.text,
    );
    final currentBio = _bioController.text.trim();
    return currentDisplay != profile.displayName.trim() ||
        currentUsername != profile.username ||
        currentBio != profile.bio.trim();
  }

  bool get _hasMediaChanges =>
      _pendingAvatarBytes != null ||
      _pendingRemoveAvatar ||
      _pendingBannerBytes != null ||
      _pendingRemoveBanner;

  bool _hasUnsavedChanges(UserProfile? profile) {
    if (!_initialized || profile == null) {
      return false;
    }
    return _hasTextChanges(profile) || _hasMediaChanges;
  }

  void _onUsernameChanged(String raw, UserProfile profile) {
    setState(() {});
    _usernameCheckTimer?.cancel();

    final normalized = AccountValidators.normalizeUsername(raw);
    if (normalized.toLowerCase() == profile.username.toLowerCase() ||
        AccountValidators.validateUsername(normalized) != null) {
      _usernameCheckId++;
      if (_usernameAvailability != UsernameAvailabilityState.idle) {
        setState(() {
          _usernameAvailability = UsernameAvailabilityState.idle;
        });
      }
      return;
    }

    final repository = ref.read(profileRepositoryProvider);
    if (repository == null) {
      return;
    }

    setState(() {
      _usernameAvailability = UsernameAvailabilityState.checking;
    });

    final checkId = ++_usernameCheckId;
    _usernameCheckTimer = Timer(_usernameCheckDebounce, () async {
      try {
        final available = await repository.isUsernameAvailable(
          normalized,
          excludeUserId: profile.id,
        );
        if (!mounted || checkId != _usernameCheckId) {
          return;
        }
        setState(() {
          _usernameAvailability = available
              ? UsernameAvailabilityState.available
              : UsernameAvailabilityState.taken;
        });
      } catch (_) {
        if (!mounted || checkId != _usernameCheckId) {
          return;
        }
        setState(() {
          _usernameAvailability = UsernameAvailabilityState.idle;
        });
      }
    });
  }

  Future<void> _confirmDiscardAndPop() async {
    final l10n = context.l10n;
    final discard = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.editProfileDiscardDialogTitle),
          content: Text(l10n.editProfileDiscardDialogMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.editProfileKeepEditing),
            ),
            FilledButton(
              key: const ValueKey<String>('confirm-discard-profile-button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.editProfileDiscardConfirm),
            ),
          ],
        );
      },
    );

    if (discard == true && mounted) {
      setState(() {
        _allowDiscardPop = true;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.pop();
        }
      });
    }
  }

  Future<void> _showMediaSourceSheet(_ProfileMediaTarget target) async {
    final l10n = context.l10n;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(l10n.editProfileChooseGallery),
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(l10n.editProfileTakePhoto),
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
              ),
            ],
          ),
        );
      },
    );

    if (source == null || !mounted) {
      return;
    }

    await _pickAndCropMedia(source: source, target: target);
  }

  Future<void> _pickAndCropMedia({
    required ImageSource source,
    required _ProfileMediaTarget target,
  }) async {
    final l10n = context.l10n;
    setState(() {
      _errorMessage = null;
    });

    final picker = ref.read(imagePickerProvider);
    final picked = await picker.pickImage(source: source);
    if (picked == null || !mounted) {
      return;
    }

    final rawBytes = await picked.readAsBytes();
    if (!mounted) {
      return;
    }
    final initialValidation = AccountValidators.validateAvatar(
      sizeInBytes: rawBytes.length,
      fileName: picked.name,
      declaredMimeType: picked.mimeType,
    );

    if (initialValidation != null) {
      setState(() {
        _errorMessage = switch (initialValidation) {
          AvatarValidationError.invalidFormat =>
            l10n.validationAvatarInvalidFormat,
          AvatarValidationError.tooLarge => l10n.validationAvatarTooLarge,
        };
      });
      return;
    }

    final isAvatar = target == _ProfileMediaTarget.avatar;
    final croppedBytes = await Navigator.of(context).push<Uint8List>(
      MaterialPageRoute<Uint8List>(
        fullscreenDialog: true,
        builder: (BuildContext _) => ImageCropScreen(
          imageBytes: rawBytes,
          title: isAvatar
              ? l10n.imageCropAvatarTitle
              : l10n.imageCropBannerTitle,
          aspectRatio: isAvatar ? 1.0 : ProfileBannerSpec.aspectRatio,
          outputWidth: isAvatar ? 512 : ProfileBannerSpec.outputWidth,
          outputHeight: isAvatar ? 512 : ProfileBannerSpec.outputHeight,
          isCircular: isAvatar,
        ),
      ),
    );

    if (croppedBytes == null || !mounted) {
      return;
    }

    final croppedValidation = AccountValidators.validateAvatar(
      sizeInBytes: croppedBytes.length,
      fileName: isAvatar ? 'avatar.png' : 'banner.png',
      declaredMimeType: 'image/png',
    );
    if (croppedValidation != null) {
      setState(() {
        _errorMessage = l10n.validationAvatarTooLarge;
      });
      return;
    }

    setState(() {
      _errorMessage = null;
      if (isAvatar) {
        _pendingAvatarBytes = croppedBytes;
        _pendingRemoveAvatar = false;
      } else {
        _pendingBannerBytes = croppedBytes;
        _pendingRemoveBanner = false;
      }
    });
  }

  void _stageRemovePhoto(UserProfile profile) {
    final hadSavedAvatar =
        profile.avatarUrl != null && profile.avatarUrl!.trim().isNotEmpty;
    setState(() {
      _errorMessage = null;
      _pendingAvatarBytes = null;
      _pendingRemoveAvatar = hadSavedAvatar;
    });
  }

  void _stageRemoveBanner(UserProfile profile) {
    final hadSavedBanner =
        profile.bannerUrl != null && profile.bannerUrl!.trim().isNotEmpty;
    setState(() {
      _errorMessage = null;
      _pendingBannerBytes = null;
      _pendingRemoveBanner = hadSavedBanner;
    });
  }

  Future<void> _saveProfile(UserProfile profile) async {
    final l10n = context.l10n;
    setState(() {
      _errorMessage = null;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _savingProfile = true;
    });

    try {
      final notifier = ref.read(myProfileProvider.notifier);

      if (_hasTextChanges(profile) || !_hasMediaChanges) {
        await notifier.updateProfile(
          username: _usernameController.text,
          displayName: _displayNameController.text,
          bio: _bioController.text,
        );
      }

      if (_pendingAvatarBytes != null) {
        await notifier.uploadAvatar(
          AvatarFile(
            bytes: _pendingAvatarBytes!,
            fileName: 'avatar.png',
            mimeType: 'image/png',
          ),
        );
        _pendingAvatarBytes = null;
      } else if (_pendingRemoveAvatar) {
        await notifier.removeAvatar();
        _pendingRemoveAvatar = false;
      }

      if (_pendingBannerBytes != null) {
        await notifier.uploadBanner(
          AvatarFile(
            bytes: _pendingBannerBytes!,
            fileName: 'banner.png',
            mimeType: 'image/png',
          ),
        );
        _pendingBannerBytes = null;
      } else if (_pendingRemoveBanner) {
        await notifier.removeBanner();
        _pendingRemoveBanner = false;
      }

      if (!mounted) {
        return;
      }
      setState(() {
        _allowDiscardPop = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.editProfileSavedMessage)),
      );
      context.pop();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = localizedFailureMessage(error, l10n);
      });
    } finally {
      if (mounted) {
        setState(() {
          _savingProfile = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final profileAsync = ref.watch(myProfileProvider);
    final loadedProfile = profileAsync.asData?.value;
    final hasUnsaved = _hasUnsavedChanges(loadedProfile);

    return PopScope(
      canPop: _allowDiscardPop || !hasUnsaved || _savingProfile,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop && hasUnsaved && !_savingProfile) {
          _confirmDiscardAndPop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.editProfileTitle)),
        body: profileAsync.when(
          loading: () => const LoadingStateView(),
          error: (Object error, StackTrace _) {
            if (error is NetworkFailure) {
              return OfflineStateView(
                onRetry: () =>
                    ref.read(myProfileProvider.notifier).refreshProfile(),
              );
            }
            return ErrorStateView(
              subtitle: localizedFailureMessage(error, l10n),
              onRetry: () =>
                  ref.read(myProfileProvider.notifier).refreshProfile(),
            );
          },
          data: (UserProfile? profile) {
            if (profile == null) {
              return EmptyStateView(
                icon: Icons.person_off_outlined,
                title: l10n.authErrorUnauthenticated,
              );
            }

            _syncControllersIfNeeded(profile);
            final isBusy = _savingProfile;
            final hasEffectiveAvatar =
                _pendingAvatarBytes != null ||
                (!_pendingRemoveAvatar &&
                    profile.avatarUrl != null &&
                    profile.avatarUrl!.trim().isNotEmpty);
            final hasEffectiveBanner =
                _pendingBannerBytes != null ||
                (!_pendingRemoveBanner &&
                    profile.bannerUrl != null &&
                    profile.bannerUrl!.trim().isNotEmpty);

            final normalizedDraftUsername = AccountValidators.normalizeUsername(
              _usernameController.text,
            );
            final previewProfile = profile.copyWith(
              displayName: _displayNameController.text,
              username: normalizedDraftUsername.isNotEmpty
                  ? normalizedDraftUsername
                  : profile.username,
              bio: _bioController.text,
              clearAvatarUrl: _pendingRemoveAvatar,
              clearBannerUrl: _pendingRemoveBanner,
            );

            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(spacing.md),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          if (_errorMessage != null) ...<Widget>[
                            Semantics(
                              liveRegion: true,
                              child: Container(
                                padding: EdgeInsets.all(spacing.md),
                                decoration: BoxDecoration(
                                  color: colorScheme.errorContainer,
                                  borderRadius: BorderRadius.circular(
                                    spacing.radiusMd,
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Icon(
                                      Icons.error_outline,
                                      color: colorScheme.onErrorContainer,
                                      size: spacing.iconSm,
                                    ),
                                    SizedBox(width: spacing.sm),
                                    Expanded(
                                      child: Text(
                                        _errorMessage!,
                                        style: context.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: colorScheme.onErrorContainer,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: spacing.md),
                          ],
                          Center(
                            child: Column(
                              children: <Widget>[
                                Stack(
                                  alignment: Alignment.center,
                                  children: <Widget>[
                                    ProfileAvatar(
                                      initial: previewProfile.initial,
                                      avatarUrl: previewProfile.avatarUrl,
                                      imageBytes: _pendingAvatarBytes,
                                    ),
                                    if (_savingProfile &&
                                        (_pendingAvatarBytes != null ||
                                            _pendingRemoveAvatar))
                                      const CircularProgressIndicator(),
                                  ],
                                ),
                                SizedBox(height: spacing.sm),
                                Wrap(
                                  spacing: spacing.sm,
                                  alignment: WrapAlignment.center,
                                  children: <Widget>[
                                    FilledButton.tonalIcon(
                                      key: const ValueKey<String>(
                                        'edit-profile-change-photo-button',
                                      ),
                                      onPressed: isBusy
                                          ? null
                                          : () => _showMediaSourceSheet(
                                              _ProfileMediaTarget.avatar,
                                            ),
                                      icon: const Icon(
                                        Icons.photo_camera_outlined,
                                      ),
                                      label: Text(l10n.editProfileChangePhoto),
                                    ),
                                    if (hasEffectiveAvatar)
                                      TextButton.icon(
                                        key: const ValueKey<String>(
                                          'edit-profile-remove-photo-button',
                                        ),
                                        onPressed: isBusy
                                            ? null
                                            : () => _stageRemovePhoto(profile),
                                        icon: const Icon(Icons.delete_outline),
                                        label: Text(
                                          l10n.editProfileRemovePhoto,
                                        ),
                                      ),
                                  ],
                                ),
                                SizedBox(height: spacing.xs),
                                Text(
                                  l10n.editProfilePhotoHelper,
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: spacing.lg),
                          Text(
                            l10n.editProfileBannerSection,
                            style: context.textTheme.titleSmall?.copyWith(
                              color: colorScheme.primary,
                            ),
                          ),
                          SizedBox(height: spacing.sm),
                          ProfileHeaderCard(
                            profile: previewProfile,
                            avatarPreviewBytes: _pendingAvatarBytes,
                            bannerPreviewBytes: _pendingBannerBytes,
                            isBannerLoading: _savingProfile &&
                                (_pendingBannerBytes != null ||
                                    _pendingRemoveBanner),
                            showBannerPlaceholderIcon: true,
                          ),
                          SizedBox(height: spacing.sm),
                          Wrap(
                            spacing: spacing.sm,
                            alignment: WrapAlignment.center,
                            children: <Widget>[
                              FilledButton.tonalIcon(
                                key: const ValueKey<String>(
                                  'edit-profile-change-banner-button',
                                ),
                                onPressed: isBusy
                                    ? null
                                    : () => _showMediaSourceSheet(
                                        _ProfileMediaTarget.banner,
                                      ),
                                icon: const Icon(Icons.wallpaper_outlined),
                                label: Text(l10n.editProfileChangeBanner),
                              ),
                              if (hasEffectiveBanner)
                                TextButton.icon(
                                  key: const ValueKey<String>(
                                    'edit-profile-remove-banner-button',
                                  ),
                                  onPressed: isBusy
                                      ? null
                                      : () => _stageRemoveBanner(profile),
                                  icon: const Icon(Icons.delete_outline),
                                  label: Text(l10n.editProfileRemoveBanner),
                                ),
                            ],
                          ),
                          SizedBox(height: spacing.xs),
                          Text(
                            l10n.editProfileBannerHelper,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: spacing.lg),
                          TextFormField(
                            key: const ValueKey<String>(
                              'edit-profile-display-name-field',
                            ),
                            controller: _displayNameController,
                            enabled: !isBusy,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: l10n.editProfileDisplayNameLabel,
                              helperText: l10n.editProfileDisplayNameHelper,
                              helperMaxLines: 2,
                            ),
                            validator: (String? value) {
                              return switch (AccountValidators
                                  .validateDisplayName(value ?? '')) {
                                DisplayNameValidationError.tooLong =>
                                  l10n.validationDisplayNameTooLong,
                                null => null,
                              };
                            },
                          ),
                          SizedBox(height: spacing.md),
                          TextFormField(
                            key: const ValueKey<String>(
                              'edit-profile-username-field',
                            ),
                            controller: _usernameController,
                            enabled: !isBusy,
                            textInputAction: TextInputAction.next,
                            onChanged: (String value) =>
                                _onUsernameChanged(value, profile),
                            decoration: InputDecoration(
                              labelText: l10n.editProfileUsernameLabel,
                              helperText: l10n.editProfileUsernameHelper,
                              helperMaxLines: 2,
                              prefixText: '@',
                              suffixIcon:
                                  _usernameAvailability ==
                                      UsernameAvailabilityState.idle
                                  ? null
                                  : UsernameAvailabilitySuffix(
                                      status: _usernameAvailability,
                                    ),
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
                          if (_usernameAvailability !=
                              UsernameAvailabilityState.idle) ...<Widget>[
                            SizedBox(height: spacing.xs),
                            UsernameAvailabilityCaption(
                              status: _usernameAvailability,
                            ),
                          ],
                          SizedBox(height: spacing.md),
                          TextFormField(
                            key: const ValueKey<String>(
                              'edit-profile-bio-field',
                            ),
                            controller: _bioController,
                            enabled: !isBusy,
                            minLines: 3,
                            maxLines: 5,
                            maxLength: AccountValidators.maxBioLength,
                            textInputAction: TextInputAction.newline,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: l10n.editProfileBioLabel,
                              helperText: l10n.editProfileBioHelper,
                              helperMaxLines: 2,
                              alignLabelWithHint: true,
                            ),
                            validator: (String? value) {
                              return switch (AccountValidators.validateBio(
                                value ?? '',
                              )) {
                                BioValidationError.tooLong =>
                                  l10n.validationBioTooLong,
                                null => null,
                              };
                            },
                          ),
                          SizedBox(height: spacing.lg),
                          FilledButton(
                            key: const ValueKey<String>(
                              'edit-profile-save-button',
                            ),
                            onPressed: isBusy
                                ? null
                                : () => _saveProfile(profile),
                            child: _savingProfile
                                ? SizedBox(
                                    height: spacing.iconSm,
                                    width: spacing.iconSm,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(l10n.editProfileSaveButton),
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
      ),
    );
  }
}
