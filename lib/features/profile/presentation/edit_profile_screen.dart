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
import '../domain/avatar_file.dart';
import '../domain/user_profile.dart';
import 'image_crop_screen.dart';
import 'profile_avatar.dart';
import 'profile_controller.dart';

enum _ProfileMediaTarget { avatar, banner }

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();

  bool _initialized = false;
  bool _savingProfile = false;
  bool _updatingPhoto = false;
  bool _updatingBanner = false;
  String? _errorMessage;

  @override
  void dispose() {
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

    await _pickCropAndUpload(source: source, target: target);
  }

  Future<void> _pickCropAndUpload({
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
          aspectRatio: isAvatar ? 1.0 : 2.6,
          outputWidth: isAvatar ? 512 : 1200,
          outputHeight: isAvatar ? 512 : 460,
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
      if (isAvatar) {
        _updatingPhoto = true;
      } else {
        _updatingBanner = true;
      }
    });

    try {
      final file = AvatarFile(
        bytes: croppedBytes,
        fileName: isAvatar ? 'avatar.png' : 'banner.png',
        mimeType: 'image/png',
      );
      if (isAvatar) {
        await ref.read(myProfileProvider.notifier).uploadAvatar(file);
      } else {
        await ref.read(myProfileProvider.notifier).uploadBanner(file);
      }
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isAvatar
                ? l10n.editProfilePhotoUpdatedMessage
                : l10n.editProfileBannerUpdatedMessage,
          ),
        ),
      );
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
          _updatingPhoto = false;
          _updatingBanner = false;
        });
      }
    }
  }

  Future<void> _removePhoto() async {
    final l10n = context.l10n;
    setState(() {
      _errorMessage = null;
      _updatingPhoto = true;
    });

    try {
      await ref.read(myProfileProvider.notifier).removeAvatar();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.editProfilePhotoRemovedMessage)),
      );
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
          _updatingPhoto = false;
        });
      }
    }
  }

  Future<void> _removeBanner() async {
    final l10n = context.l10n;
    setState(() {
      _errorMessage = null;
      _updatingBanner = true;
    });

    try {
      await ref.read(myProfileProvider.notifier).removeBanner();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.editProfileBannerRemovedMessage)),
      );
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
          _updatingBanner = false;
        });
      }
    }
  }

  Future<void> _saveProfile() async {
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
      await ref.read(myProfileProvider.notifier).updateProfile(
            username: _usernameController.text,
            displayName: _displayNameController.text,
            bio: _bioController.text,
          );
      if (!mounted) {
        return;
      }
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

    return Scaffold(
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
          final isBusy = _savingProfile || _updatingPhoto || _updatingBanner;
          final hasBanner =
              profile.bannerUrl != null && profile.bannerUrl!.trim().isNotEmpty;

          return SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(spacing.lg),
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
                                    initial: profile.initial,
                                    avatarUrl: profile.avatarUrl,
                                  ),
                                  if (_updatingPhoto)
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
                                  if (profile.avatarUrl != null &&
                                      profile.avatarUrl!.isNotEmpty)
                                    TextButton.icon(
                                      key: const ValueKey<String>(
                                        'edit-profile-remove-photo-button',
                                      ),
                                      onPressed: isBusy ? null : _removePhoto,
                                      icon: const Icon(Icons.delete_outline),
                                      label: Text(l10n.editProfileRemovePhoto),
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
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              AspectRatio(
                                aspectRatio: 2.6,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: <Widget>[
                                    if (hasBanner)
                                      Image.network(
                                        profile.bannerUrl!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (
                                          BuildContext _,
                                          Object _,
                                          StackTrace? _,
                                        ) =>
                                            Container(
                                              color: colorScheme
                                                  .surfaceContainerHighest,
                                            ),
                                      )
                                    else
                                      Container(
                                        color:
                                            colorScheme.surfaceContainerHighest,
                                        child: Icon(
                                          Icons.panorama_outlined,
                                          size: spacing.iconLg,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    if (_updatingBanner)
                                      Container(
                                        color: colorScheme.surface.withValues(
                                          alpha: 0.6,
                                        ),
                                        child: const Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.all(spacing.sm),
                                child: Column(
                                  children: <Widget>[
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
                                          icon: const Icon(
                                            Icons.wallpaper_outlined,
                                          ),
                                          label: Text(
                                            l10n.editProfileChangeBanner,
                                          ),
                                        ),
                                        if (hasBanner)
                                          TextButton.icon(
                                            key: const ValueKey<String>(
                                              'edit-profile-remove-banner-button',
                                            ),
                                            onPressed: isBusy
                                                ? null
                                                : _removeBanner,
                                            icon: const Icon(
                                              Icons.delete_outline,
                                            ),
                                            label: Text(
                                              l10n.editProfileRemoveBanner,
                                            ),
                                          ),
                                      ],
                                    ),
                                    SizedBox(height: spacing.xs),
                                    Text(
                                      l10n.editProfileBannerHelper,
                                      style: context.textTheme.bodySmall
                                          ?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: spacing.lg),
                        TextFormField(
                          key: const ValueKey<String>(
                            'edit-profile-display-name-field',
                          ),
                          controller: _displayNameController,
                          enabled: !isBusy,
                          textInputAction: TextInputAction.next,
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
                          decoration: InputDecoration(
                            labelText: l10n.editProfileUsernameLabel,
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
                          key: const ValueKey<String>(
                            'edit-profile-bio-field',
                          ),
                          controller: _bioController,
                          enabled: !isBusy,
                          minLines: 3,
                          maxLines: 5,
                          maxLength: AccountValidators.maxBioLength,
                          textInputAction: TextInputAction.newline,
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
                          onPressed: isBusy ? null : _saveProfile,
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
    );
  }
}
