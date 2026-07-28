/// The user's own gender, collected in onboarding step 1.
enum Gender { male, female, unspecified }

/// Used for both `interestedInGender` (who the user wants to see) and
/// `meetableByGender` (who can see the user) — a 3-way gender filter,
/// distinct from [Gender] because it includes an "everyone" option.
enum GenderFilter { male, female, everyone }
