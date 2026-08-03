import 'package:flutter/material.dart';

import '../../core/di/injector.dart';
import '../../l10n/generated/app_localizations.dart';
import '../domain/moderation_types.dart';
import '../domain/repositories/moderation_repository.dart';
import 'app_primary_button.dart';

class ReportModal extends StatefulWidget {
  const ReportModal({
    super.key,
    required this.targetUserId,
    required this.sourceScreen,
    required this.reportTypes,
    this.chatId,
    this.afterSubmit,
  });

  final String targetUserId;
  final ReportSource sourceScreen;
  final List<ReportType> reportTypes;
  final String? chatId;
  final Future<bool> Function()? afterSubmit;

  static Future<bool?> show(
    BuildContext context, {
    required String targetUserId,
    required ReportSource sourceScreen,
    required List<ReportType> reportTypes,
    String? chatId,
    Future<bool> Function()? afterSubmit,
  }) => showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => ReportModal(
      targetUserId: targetUserId,
      sourceScreen: sourceScreen,
      reportTypes: reportTypes,
      chatId: chatId,
      afterSubmit: afterSubmit,
    ),
  );

  @override
  State<ReportModal> createState() => _ReportModalState();
}

class _ReportModalState extends State<ReportModal> {
  final _explanationController = TextEditingController();
  ReportType? _selectedType;
  bool _isSubmitting = false;
  bool _hasError = false;
  bool _reportSubmitted = false;

  @override
  void dispose() {
    _explanationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final type = _selectedType;
    if (type == null) {
      setState(() => _hasError = true);
      return;
    }
    final l10n = AppLocalizations.of(context);
    final explanation = _explanationController.text.trim();
    final reason = explanation.isEmpty
        ? _labelForReportType(l10n, type)
        : explanation;
    setState(() {
      _isSubmitting = true;
      _hasError = false;
    });
    if (!_reportSubmitted) {
      final result = await sl<ModerationRepository>().createReport(
        reportedUserId: widget.targetUserId,
        type: type,
        reason: reason,
        sourceScreen: widget.sourceScreen,
        chatId: widget.chatId,
      );
      if (!mounted) return;
      final succeeded = result.when(ok: (_) => true, err: (_) => false);
      if (!succeeded) {
        setState(() {
          _isSubmitting = false;
          _hasError = true;
        });
        return;
      }
      _reportSubmitted = true;
    }

    final afterSubmit = widget.afterSubmit;
    if (afterSubmit != null && !await afterSubmit()) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _hasError = true;
      });
      return;
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: !_isSubmitting,
      child: AlertDialog(
        title: Text(l10n.reportModalTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<ReportType>(
                initialValue: _selectedType,
                decoration: InputDecoration(labelText: l10n.reportReasonLabel),
                items: [
                  for (final type in widget.reportTypes)
                    DropdownMenuItem(
                      value: type,
                      child: Text(_labelForReportType(l10n, type)),
                    ),
                ],
                onChanged: _isSubmitting
                    ? null
                    : (value) => setState(() {
                        _selectedType = value;
                        _hasError = false;
                      }),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _explanationController,
                enabled: !_isSubmitting,
                minLines: 3,
                maxLines: 6,
                maxLength: 2000,
                decoration: InputDecoration(
                  labelText: l10n.reportExplanationLabel,
                  alignLabelWithHint: true,
                ),
              ),
              if (_hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l10n.genericErrorTitle,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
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
              label: l10n.reportSubmitAction,
              isLoading: _isSubmitting,
              onPressed: _isSubmitting ? null : _submit,
            ),
          ),
        ],
      ),
    );
  }
}

String _labelForReportType(AppLocalizations l10n, ReportType type) =>
    switch (type) {
      ReportType.harassment => l10n.reportTypeHarassment,
      ReportType.inappropriateContent => l10n.reportTypeInappropriateContent,
      ReportType.impersonation => l10n.reportTypeImpersonation,
      ReportType.fakeAccount => l10n.reportTypeFakeAccount,
      ReportType.spam => l10n.reportTypeSpam,
      ReportType.scam => l10n.reportTypeScam,
      ReportType.hateSpeech => l10n.reportTypeHateSpeech,
      ReportType.other => l10n.reportTypeOther,
    };
