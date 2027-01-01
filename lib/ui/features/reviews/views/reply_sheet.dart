import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../view_models/own_reviews.dart';

/// The longest reply that the database accepts.
const _maxLength = 1000;

/// Writes the only reply to a review, and tells the provider once it is
/// published.
Future<void> showReplySheet(BuildContext context, String reviewId) async {
  final isPublished = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _ReplySheet(reviewId: reviewId),
  );
  if (isPublished != true || !context.mounted) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(context.l10n.replyPublished)));
}

class _ReplySheet extends ConsumerStatefulWidget {
  const _ReplySheet({required this.reviewId});

  final String reviewId;

  @override
  ConsumerState<_ReplySheet> createState() => _ReplySheetState();
}

class _ReplySheetState extends ConsumerState<_ReplySheet> {
  final _body = TextEditingController();
  bool _isSending = false;
  DataFailure? _failure;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    final l10n = context.l10n;
    final isSure = await confirmInDialog(
      context,
      title: l10n.replyQuestion,
      message: l10n.replyFinal,
      confirmLabel: l10n.replyPublish,
    );
    if (!isSure || !mounted) return;
    setState(() {
      _isSending = true;
      _failure = null;
    });
    DataFailure? failure;
    try {
      await ref
          .read(ownReviewsProvider.notifier)
          .reply(widget.reviewId, _body.text.trim());
    } on DataFailure catch (error) {
      failure = error;
    }
    if (!mounted) return;
    if (failure == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _isSending = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isEmpty = _body.text.trim().isEmpty;
    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.lg,
        end: AppSpacing.lg,
        // Above the keyboard, or above the system bar without one.
        bottom:
            AppSpacing.lg +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          AppTextField(
            label: l10n.replyLabel,
            controller: _body,
            maxLines: 4,
            autofocus: true,
            enabled: !_isSending,
            inputFormatters: [LengthLimitingTextInputFormatter(_maxLength)],
            errorText: switch (_failure) {
              final failure? => failureMessage(
                SharedLocalizations.of(context),
                failure,
              ),
              null => null,
            },
            onChanged: (_) => setState(() => _failure = null),
          ),
          Text(l10n.replyFinal),
          AppButton(
            label: l10n.replyPublish,
            isLoading: _isSending,
            onPressed: isEmpty ? null : _publish,
          ),
        ],
      ),
    );
  }
}
