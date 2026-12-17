import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/moderation/moderation_ports.dart';
import '../../../core/theme/theme.dart';
import 'moderation_controller.dart';

enum _ReportReasonOption {
  spam,
  harassment,
  unmarkedSpoilers,
  inappropriate,
  other,
}

class ModerationUiPortAdapter implements ModerationUiPort {
  const ModerationUiPortAdapter(this._ref);

  final Ref _ref;

  @override
  Future<bool> showReportDialog(
    BuildContext context, {
    String? reviewId,
    String? profileId,
    required String targetLabel,
  }) async {
    final l10n = context.l10n;
    final sent = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return _ReportContentDialog(
          reviewId: reviewId,
          profileId: profileId,
          targetLabel: targetLabel,
          onSubmitReason: (String reason) async {
            final controller = _ref.read(blockedUsersProvider.notifier);
            if (reviewId != null) {
              await controller.reportReview(reviewId: reviewId, reason: reason);
            } else if (profileId != null) {
              await controller.reportProfile(
                profileId: profileId,
                reason: reason,
              );
            }
          },
        );
      },
    );

    if (sent == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.moderationReportSentMessage)),
        );
      return true;
    }
    return false;
  }

  @override
  Future<bool> showBlockUserDialog(
    BuildContext context, {
    required String userId,
    required String username,
  }) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.moderationBlockDialogTitle(username)),
          content: Text(l10n.moderationBlockDialogMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              key: const ValueKey<String>('confirm-block-user-button'),
              style: FilledButton.styleFrom(
                backgroundColor: context.colorScheme.error,
                foregroundColor: context.colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.moderationBlockConfirmButton),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return false;
    }

    try {
      await _ref
          .read(blockedUsersProvider.notifier)
          .blockUser(userId: userId, username: username);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.moderationBlockedMessage(username))),
          );
      }
      return true;
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(localizedFailureMessage(error, l10n))),
          );
      }
      return false;
    }
  }
}

class _ReportContentDialog extends StatefulWidget {
  const _ReportContentDialog({
    required this.reviewId,
    required this.profileId,
    required this.targetLabel,
    required this.onSubmitReason,
  });

  final String? reviewId;
  final String? profileId;
  final String targetLabel;
  final Future<void> Function(String reason) onSubmitReason;

  @override
  State<_ReportContentDialog> createState() => _ReportContentDialogState();
}

class _ReportContentDialogState extends State<_ReportContentDialog> {
  final _detailsController = TextEditingController();
  _ReportReasonOption _selectedReason = _ReportReasonOption.spam;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  String _labelForOption(_ReportReasonOption option, AppLocalizations l10n) {
    return switch (option) {
      _ReportReasonOption.spam => l10n.moderationReasonSpam,
      _ReportReasonOption.harassment => l10n.moderationReasonHarassment,
      _ReportReasonOption.unmarkedSpoilers =>
        l10n.moderationReasonUnmarkedSpoilers,
      _ReportReasonOption.inappropriate => l10n.moderationReasonInappropriate,
      _ReportReasonOption.other => l10n.moderationReasonOther,
    };
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final baseReason = _labelForOption(_selectedReason, l10n);
    final details = _detailsController.text.trim();
    final fullReason = details.isEmpty ? baseReason : '$baseReason: $details';

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      await widget.onSubmitReason(fullReason);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = localizedFailureMessage(error, l10n);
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

    return AlertDialog(
      title: Text(l10n.moderationReportDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.moderationReportDialogSubtitle(widget.targetLabel),
              style: context.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (_errorMessage != null) ...<Widget>[
              SizedBox(height: spacing.sm),
              Container(
                padding: EdgeInsets.all(spacing.sm),
                decoration: BoxDecoration(
                  color: colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(spacing.radiusSm),
                ),
                child: Text(
                  _errorMessage!,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ],
            SizedBox(height: spacing.md),
            Wrap(
              spacing: spacing.xs,
              runSpacing: spacing.xs,
              children: <Widget>[
                for (final option in _ReportReasonOption.values)
                  ChoiceChip(
                    key: ValueKey<String>('report-reason-${option.name}'),
                    label: Text(_labelForOption(option, l10n)),
                    selected: _selectedReason == option,
                    onSelected: _submitting
                        ? null
                        : (_) => setState(() => _selectedReason = option),
                  ),
              ],
            ),
            SizedBox(height: spacing.md),
            TextField(
              key: const ValueKey<String>('report-details-field'),
              controller: _detailsController,
              enabled: !_submitting,
              minLines: 2,
              maxLines: 4,
              maxLength: 500,
              decoration: InputDecoration(
                labelText: l10n.moderationReasonDetailsLabel,
                hintText: l10n.moderationReasonDetailsHint,
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _submitting
              ? null
              : () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const ValueKey<String>('report-submit-button'),
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? SizedBox(
                  width: spacing.iconSm,
                  height: spacing.iconSm,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.moderationReportSubmitButton),
        ),
      ],
    );
  }
}
