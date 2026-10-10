enum ReportSource {
  chat('chat'),
  discover('discover');

  const ReportSource(this.value);
  final String value;
}

enum ReportType {
  harassment('harassment'),
  inappropriateContent('inappropriate_content'),
  impersonation('impersonation'),
  fakeAccount('fake_account'),
  spam('spam'),
  scam('scam'),
  hateSpeech('hate_speech'),
  other('other');

  const ReportType(this.value);
  final String value;
}

enum FeedbackType {
  general('general'),
  bug('bug'),
  featureRequest('feature_request'),
  experience('experience'),
  other('other');

  const FeedbackType(this.value);
  final String value;
}
