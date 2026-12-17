import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../domain/game_review.dart';
import 'reviews_controller.dart';
import 'star_rating_widgets.dart';

class ReviewEditorSheet extends ConsumerStatefulWidget {
  const ReviewEditorSheet({
    super.key,
    required this.gameId,
    required this.gameTitle,
    this.existingReview,
  });

  final int gameId;
  final String gameTitle;
  final GameReview? existingReview;

  @override
  ConsumerState<ReviewEditorSheet> createState() => _ReviewEditorSheetState();
}

class _ReviewEditorSheetState extends ConsumerState<ReviewEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _bodyController;
  late double _rating;
  bool? _hasSpoilers;
  bool _spoilerValidationError = false;
  bool _submitting = false;
  bool _allowPopWithoutConfirm = false;
  String? _errorMessage;

  bool get _isEditing => widget.existingReview != null;

  bool get _hasUnsavedChanges {
    final existing = widget.existingReview;
    final initialBody = (existing?.body ?? '').trim();
    final initialRating = existing?.rating ?? 3.0;
    final initialSpoilers = existing?.hasSpoilers;
    return _bodyController.text.trim() != initialBody ||
        _rating != initialRating ||
        _hasSpoilers != initialSpoilers;
  }

  Future<void> _handleCloseRequest() async {
    if (_submitting) {
      return;
    }
    if (!_hasUnsavedChanges) {
      Navigator.of(context).pop();
      return;
    }
    final l10n = context.l10n;
    final discard = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.reviewsDiscardTitle),
          content: Text(l10n.reviewsDiscardMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              key: const ValueKey<String>('review-editor-confirm-discard'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.reviewsDiscardConfirm),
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

  @override
  void initState() {
    super.initState();
    final existing = widget.existingReview;
    _rating = existing?.rating ?? 3.0;
    _bodyController = TextEditingController(text: existing?.body ?? '');
    // RF-13: al crear una reseña nueva no hay valor preseleccionado de spoilers.
    _hasSpoilers = existing?.hasSpoilers;
  }

  @override
  void dispose() {
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final formValid = _formKey.currentState?.validate() ?? false;
    final spoilersSelected = _hasSpoilers != null;

    setState(() {
      _errorMessage = null;
      _spoilerValidationError = !spoilersSelected;
    });

    if (!formValid || !spoilersSelected) {
      return;
    }

    setState(() => _submitting = true);
    try {
      final controller = ref.read(gameReviewsProvider(widget.gameId).notifier);
      if (_isEditing) {
        await controller.updateReview(
          reviewId: widget.existingReview!.id,
          rating: _rating,
          body: _bodyController.text,
          hasSpoilers: _hasSpoilers!,
        );
      } else {
        await controller.createReview(
          rating: _rating,
          body: _bodyController.text,
          hasSpoilers: _hasSpoilers!,
        );
      }
      if (!mounted) {
        return;
      }
      _allowPopWithoutConfirm = true;
      Navigator.of(context).pop(
        _isEditing ? l10n.reviewsUpdatedMessage : l10n.reviewsPublishedMessage,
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
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _confirmDelete() async {
    final existing = widget.existingReview;
    if (existing == null || _submitting) {
      return;
    }
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.reviewsDeleteDialogTitle),
          content: Text(l10n.reviewsDeleteDialogMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              key: const ValueKey<String>('confirm-delete-review-button'),
              style: FilledButton.styleFrom(
                backgroundColor: context.colorScheme.error,
                foregroundColor: context.colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.reviewsDeleteButton),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      await ref
          .read(gameReviewsProvider(widget.gameId).notifier)
          .deleteReview(reviewId: existing.id);
      if (!mounted) {
        return;
      }
      _allowPopWithoutConfirm = true;
      Navigator.of(context).pop(l10n.reviewsDeletedMessage);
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
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return PopScope(
      canPop: _allowPopWithoutConfirm || _submitting || !_hasUnsavedChanges,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          _handleCloseRequest();
        }
      },
      child: SingleChildScrollView(
        key: const ValueKey<String>('review-editor-sheet'),
        padding: EdgeInsets.fromLTRB(
          spacing.md,
          0,
          spacing.md,
          spacing.lg + bottomInset,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      _isEditing
                          ? l10n.reviewsEditorEditTitle
                          : l10n.reviewsEditorCreateTitle,
                      style: context.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    key: const ValueKey<String>('review-editor-close-button'),
                    tooltip: l10n.commonCancel,
                    icon: const Icon(Icons.close),
                    onPressed: _submitting ? null : _handleCloseRequest,
                  ),
                ],
              ),
            SizedBox(height: spacing.xs),
            Text(
              widget.gameTitle,
              style: context.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (_errorMessage != null) ...<Widget>[
              SizedBox(height: spacing.md),
              Container(
                padding: EdgeInsets.all(spacing.sm),
                decoration: BoxDecoration(
                  color: colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(spacing.radiusMd),
                ),
                child: Text(
                  _errorMessage!,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ],
            SizedBox(height: spacing.lg),
            HalfStarRatingSelector(
              rating: _rating,
              enabled: !_submitting,
              onChanged: (double value) => setState(() => _rating = value),
            ),
            SizedBox(height: spacing.lg),
            TextFormField(
              key: const ValueKey<String>('review-body-field'),
              controller: _bodyController,
              enabled: !_submitting,
              minLines: 4,
              maxLines: 8,
              maxLength: GameReview.maxBodyLength,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.reviewsBodyLabel,
                hintText: l10n.reviewsBodyHint,
                alignLabelWithHint: true,
              ),
              validator: (String? value) {
                if ((value ?? '').trim().length > GameReview.maxBodyLength) {
                  return l10n.reviewsErrorBodyTooLong;
                }
                return null;
              },
            ),
            SizedBox(height: spacing.md),
            Text(
              l10n.reviewsSpoilersSectionTitle,
              style: context.textTheme.titleSmall,
            ),
            SizedBox(height: spacing.sm),
            Wrap(
              spacing: spacing.sm,
              runSpacing: spacing.sm,
              children: <Widget>[
                ChoiceChip(
                  key: const ValueKey<String>('review-spoiler-free-chip'),
                  avatar: const Icon(Icons.verified_outlined),
                  label: Text(l10n.reviewsSpoilersFreeOption),
                  selected: _hasSpoilers == false,
                  onSelected: _submitting
                      ? null
                      : (_) => setState(() {
                            _hasSpoilers = false;
                            _spoilerValidationError = false;
                          }),
                ),
                ChoiceChip(
                  key: const ValueKey<String>('review-contains-spoilers-chip'),
                  avatar: const Icon(Icons.visibility_off_outlined),
                  label: Text(l10n.reviewsSpoilersContainsOption),
                  selected: _hasSpoilers == true,
                  onSelected: _submitting
                      ? null
                      : (_) => setState(() {
                            _hasSpoilers = true;
                            _spoilerValidationError = false;
                          }),
                ),
              ],
            ),
            if (_spoilerValidationError) ...<Widget>[
              SizedBox(height: spacing.xs),
              Text(
                l10n.reviewsSpoilersRequiredError,
                key: const ValueKey<String>('review-spoilers-error-text'),
                style: context.textTheme.bodySmall?.copyWith(
                  color: colorScheme.error,
                ),
              ),
            ],
            SizedBox(height: spacing.lg),
            FilledButton(
              key: const ValueKey<String>('review-submit-button'),
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? SizedBox(
                      width: spacing.iconSm,
                      height: spacing.iconSm,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      _isEditing
                          ? l10n.reviewsUpdateButton
                          : l10n.reviewsPublishButton,
                    ),
            ),
            if (_isEditing) ...<Widget>[
              SizedBox(height: spacing.sm),
              TextButton.icon(
                key: const ValueKey<String>('review-delete-button'),
                style: TextButton.styleFrom(
                  foregroundColor: colorScheme.error,
                ),
                onPressed: _submitting ? null : _confirmDelete,
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.reviewsDeleteButton),
              ),
            ],
          ],
        ),
      ),
      ),
    );
  }
}
