import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_state_views.dart';
import '../domain/feedback_models.dart';
import 'feedback_providers.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();

  FeedbackType _selectedType = FeedbackType.bug;
  bool _submitting = false;
  bool _submitted = false;
  bool _allowPopWithoutConfirm = false;
  String? _errorMessage;

  bool get _hasDraft =>
      !_submitted && _descriptionController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _descriptionController.addListener(_onDraftChanged);
  }

  void _onDraftChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _descriptionController.removeListener(_onDraftChanged);
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _confirmDiscard() async {
    final l10n = context.l10n;
    final discard = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.feedbackDiscardTitle),
          content: Text(l10n.feedbackDiscardMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              key: const ValueKey<String>('feedback-confirm-discard-button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.feedbackDiscardConfirm),
            ),
          ],
        );
      },
    );
    if (discard == true && mounted) {
      setState(() => _allowPopWithoutConfirm = true);
      Navigator.of(context).pop();
    }
  }

  Future<void> _submit(FeedbackDeviceMetadata metadata) async {
    final l10n = context.l10n;
    setState(() {
      _errorMessage = null;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final repository = ref.read(feedbackRepositoryProvider);
    if (repository == null) {
      setState(() {
        _errorMessage = l10n.authErrorSupabaseNotConfigured;
      });
      return;
    }

    setState(() => _submitting = true);
    try {
      await repository.submitFeedback(
        FeedbackSubmission(
          type: _selectedType,
          description: _descriptionController.text.trim(),
          metadata: metadata,
        ),
      );
      if (!mounted) {
        return;
      }
      _descriptionController.clear();
      setState(() {
        _submitted = true;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error is NetworkFailure
            ? l10n.stateOfflineSubtitle
            : localizedFailureMessage(error, l10n);
      });
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final session = ref.watch(authSessionProvider);

    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.feedbackTitle)),
        body: EmptyStateView(
          icon: Icons.feedback_outlined,
          title: l10n.feedbackGuestTitle,
          subtitle: l10n.feedbackGuestSubtitle,
          action: FilledButton.icon(
            key: const ValueKey<String>('feedback-sign-in-button'),
            onPressed: () => context.push(AppRoutes.login),
            icon: const Icon(Icons.login),
            label: Text(l10n.authLoginTitle),
          ),
        ),
      );
    }

    if (_submitted) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.feedbackTitle)),
        body: EmptyStateView(
          icon: Icons.check_circle_outline,
          title: l10n.feedbackSentTitle,
          subtitle: l10n.feedbackSentMessage,
          action: FilledButton.tonal(
            key: const ValueKey<String>('feedback-send-another-button'),
            onPressed: () => setState(() => _submitted = false),
            child: Text(l10n.feedbackSendAnotherButton),
          ),
        ),
      );
    }

    final metadataAsync = ref.watch(feedbackDeviceMetadataProvider);
    final metadata =
        metadataAsync.asData?.value ??
        const FeedbackDeviceMetadata(
          appVersion: '—',
          os: '—',
          device: '—',
        );

    return PopScope(
      canPop: _allowPopWithoutConfirm || _submitting || !_hasDraft,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          _confirmDiscard();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.feedbackTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(spacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (_errorMessage != null) ...<Widget>[
                      Semantics(
                        liveRegion: true,
                        child: Container(
                          key: const ValueKey<String>('feedback-error-banner'),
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
                                  style: context.textTheme.bodyMedium?.copyWith(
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
                    Text(
                      l10n.feedbackTypeLabel,
                      style: context.textTheme.titleSmall?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                    SizedBox(height: spacing.sm),
                    SegmentedButton<FeedbackType>(
                      key: const ValueKey<String>('feedback-type-selector'),
                      segments: <ButtonSegment<FeedbackType>>[
                        ButtonSegment<FeedbackType>(
                          value: FeedbackType.bug,
                          icon: const Icon(Icons.bug_report_outlined),
                          label: Text(l10n.feedbackTypeBug),
                        ),
                        ButtonSegment<FeedbackType>(
                          value: FeedbackType.suggestion,
                          icon: const Icon(Icons.lightbulb_outline),
                          label: Text(l10n.feedbackTypeSuggestion),
                        ),
                      ],
                      selected: <FeedbackType>{_selectedType},
                      onSelectionChanged: _submitting
                          ? null
                          : (Set<FeedbackType> selection) {
                              setState(() {
                                _selectedType = selection.first;
                              });
                            },
                    ),
                    SizedBox(height: spacing.lg),
                    TextFormField(
                      key: const ValueKey<String>('feedback-description-field'),
                      controller: _descriptionController,
                      enabled: !_submitting,
                      minLines: 5,
                      maxLines: 9,
                      maxLength: FeedbackSubmission.maxDescriptionLength,
                      decoration: InputDecoration(
                        labelText: l10n.feedbackDescriptionLabel,
                        hintText: l10n.feedbackDescriptionHint,
                        alignLabelWithHint: true,
                      ),
                      validator: (String? value) {
                        final trimmed = (value ?? '').trim();
                        if (trimmed.isEmpty) {
                          return l10n.feedbackDescriptionRequired;
                        }
                        if (trimmed.length >
                            FeedbackSubmission.maxDescriptionLength) {
                          return l10n.feedbackDescriptionTooLong;
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: spacing.md),
                    Card(
                      key: const ValueKey<String>('feedback-metadata-card'),
                      child: Padding(
                        padding: EdgeInsets.all(spacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.info_outline,
                                  size: spacing.iconSm,
                                  color: colorScheme.primary,
                                ),
                                SizedBox(width: spacing.sm),
                                Expanded(
                                  child: Text(
                                    l10n.feedbackMetadataNoticeTitle,
                                    style: context.textTheme.titleSmall,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: spacing.xs),
                            Text(
                              l10n.feedbackMetadataNoticeSubtitle,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            SizedBox(height: spacing.sm),
                            if (metadataAsync.isLoading)
                              Text(
                                l10n.feedbackMetadataLoading,
                                style: context.textTheme.bodySmall,
                              )
                            else ...<Widget>[
                              _MetadataRow(
                                label: l10n.feedbackMetadataAppVersionLabel,
                                value: metadata.appVersion,
                              ),
                              SizedBox(height: spacing.xs),
                              _MetadataRow(
                                label: l10n.feedbackMetadataOsLabel,
                                value: metadata.os,
                              ),
                              SizedBox(height: spacing.xs),
                              _MetadataRow(
                                label: l10n.feedbackMetadataDeviceLabel,
                                value: metadata.device,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: spacing.lg),
                    FilledButton.icon(
                      key: const ValueKey<String>('feedback-submit-button'),
                      onPressed: _submitting ? null : () => _submit(metadata),
                      icon: _submitting
                          ? SizedBox(
                              width: spacing.iconSm,
                              height: spacing.iconSm,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.send_outlined),
                      label: Text(l10n.feedbackSubmitButton),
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

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '$label: ',
          style: context.textTheme.labelMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: context.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
