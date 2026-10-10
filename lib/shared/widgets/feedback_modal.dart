import 'package:flutter/material.dart';

import '../../core/di/injector.dart';
import '../../l10n/generated/app_localizations.dart';
import '../domain/moderation_types.dart';
import '../domain/repositories/moderation_repository.dart';
import 'app_primary_button.dart';

class FeedbackModal extends StatefulWidget {
  const FeedbackModal({super.key});

  static Future<bool?> show(BuildContext context) =>
      showDialog<bool>(context: context, builder: (_) => const FeedbackModal());

  @override
  State<FeedbackModal> createState() => _FeedbackModalState();
}

class _FeedbackModalState extends State<FeedbackModal> {
  final _messageController = TextEditingController();
  FeedbackType _type = FeedbackType.general;
  bool _isSubmitting = false;
  bool _hasError = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final message = _messageController.text.trim();
    if (message.length < 10 || message.length > 2000) {
      setState(() => _hasError = true);
      return;
    }
    setState(() {
      _isSubmitting = true;
      _hasError = false;
    });
    final result = await sl<ModerationRepository>().createFeedback(
      message: message,
      type: _type,
    );
    if (!mounted) return;
    result.when(
      ok: (_) => Navigator.of(context).pop(true),
      err: (_) => setState(() {
        _isSubmitting = false;
        _hasError = true;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.feedbackModalTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<FeedbackType>(
              initialValue: _type,
              decoration: InputDecoration(
                labelText: l10n.feedbackCategoryLabel,
              ),
              items: [
                for (final type in FeedbackType.values)
                  DropdownMenuItem(
                    value: type,
                    child: Text(_labelForFeedbackType(l10n, type)),
                  ),
              ],
              onChanged: _isSubmitting
                  ? null
                  : (value) => setState(() => _type = value ?? _type),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _messageController,
              enabled: !_isSubmitting,
              minLines: 4,
              maxLines: 8,
              maxLength: 2000,
              decoration: InputDecoration(
                labelText: l10n.feedbackMessageLabel,
                helperText: l10n.feedbackMessageHelper,
                alignLabelWithHint: true,
              ),
            ),
            if (_hasError)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.feedbackValidationMessage,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting
              ? null
              : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelAction),
        ),
        SizedBox(
          width: 130,
          child: AppPrimaryButton(
            label: l10n.feedbackSubmitAction,
            isLoading: _isSubmitting,
            onPressed: _isSubmitting ? null : _submit,
          ),
        ),
      ],
    );
  }
}

String _labelForFeedbackType(AppLocalizations l10n, FeedbackType type) =>
    switch (type) {
      FeedbackType.general => l10n.feedbackTypeGeneral,
      FeedbackType.bug => l10n.feedbackTypeBug,
      FeedbackType.featureRequest => l10n.feedbackTypeFeatureRequest,
      FeedbackType.experience => l10n.feedbackTypeExperience,
      FeedbackType.other => l10n.feedbackTypeOther,
    };
