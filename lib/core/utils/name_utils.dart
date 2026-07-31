/// The stored `name` field is a full name (see `OnboardingRepositoryImpl`),
/// but last names are never shown anywhere in the app — browse cards, the
/// candidate profile preview, and anywhere else a name renders should all
/// go through this rather than displaying the raw field.
String firstNameOf(String fullName) {
  final trimmed = fullName.trim();
  if (trimmed.isEmpty) return trimmed;
  return trimmed.split(RegExp(r'\s+')).first;
}
