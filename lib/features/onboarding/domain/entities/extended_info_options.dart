/// Optional extended-profile fields per spec §2.1. All of these stay hidden
/// from other users until the reveal triggers in §2.1/§4 fire; onboarding
/// only collects them.
enum RelationshipGoal { serious, casual, notSureYet }

enum SmokingDrinkingStatus { notUsing, social, regular }

enum ZodiacSign {
  aries,
  taurus,
  gemini,
  cancer,
  leo,
  virgo,
  libra,
  scorpio,
  sagittarius,
  capricorn,
  aquarius,
  pisces,
}
