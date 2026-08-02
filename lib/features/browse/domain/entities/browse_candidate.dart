import 'package:equatable/equatable.dart';

import '../../../onboarding/domain/entities/extended_info_options.dart';

/// Outer bounds of the distance-range filter's slider (a two-handed range,
/// not a single "up to X km" cap) — the user narrows this down to their own
/// [min, max] band, e.g. "20-100 km", and only candidates whose distance
/// falls inside that band are included at all.
const kDistanceSliderMinKm = 0;
const kDistanceSliderMaxKm = 300;
const kDefaultMinDistanceKm = 0;
const kDefaultMaxDistanceKm = 100;

/// Same two-handed range idea as the distance filter, for age — a
/// candidate with no saved birthday skips this filter entirely rather than
/// being excluded (see `BrowseRepositoryImpl.fetchCandidates`).
const kAgeSliderMinYears = 18;
const kAgeSliderMaxYears = 50;
const kDefaultMinAgeYears = 18;
const kDefaultMaxAgeYears = 50;

/// One row in the browse list — spec §4.2: MVP shows no photo, just name
/// and shared top-level category count against the viewer's own active
/// quiz (subcategory overlap doesn't count).
class BrowseCandidate extends Equatable {
  const BrowseCandidate({
    required this.uid,
    required this.displayName,
    required this.commonCategoryCount,
    required this.activeQuizId,
    required this.categoryIds,
    this.mainPhotoUrl,
    this.photoUrls = const [],
    this.distanceKm,
    this.locationDisplayName,
    this.age,
    this.job,
    this.school,
    this.height,
    this.relationshipGoal,
    this.smoking,
    this.drinking,
    this.religion,
    this.zodiacSign,
  });

  final String uid;

  /// First name only — see `firstNameOf`, applied where this is built.
  final String displayName;
  final int commonCategoryCount;
  final String activeQuizId;

  /// This candidate's own top-level quiz categories (not just the count
  /// shared with the viewer) — shown on the pre-solve profile preview.
  final List<String> categoryIds;

  /// Null if they have no photos saved. Shown blurred on the profile
  /// preview — photos only reveal once a chat reply happens (spec §2.1),
  /// not built yet, so nothing unblurs this today.
  final String? mainPhotoUrl;

  /// All of their saved photos, in order (`mainPhotoUrl` is `photoUrls.first`
  /// when non-empty) — only used once matched (`alreadyMatched: true` on
  /// `CandidateProfilePreviewPage`) for the swipeable gallery; Browse's own
  /// blurred single-photo preview ignores this.
  final List<String> photoUrls;

  /// Null when either the viewer or the candidate has no saved location —
  /// distance filtering is skipped in that case (see
  /// `BrowseRepositoryImpl.fetchCandidates`).
  final double? distanceKm;

  /// "District, City" saved via the Location Picker (spec-adjacent, not
  /// part of onboarding's extended-info block) — null if they haven't set
  /// one, though the location gate makes that unlikely for any post-gate
  /// account.
  final String? locationDisplayName;

  // Onboarding's extended-info fields — spec §2.1 says these should stay
  // hidden until a solve-match/reply reveal fires (no reveal mechanism
  // exists yet, since Chat hasn't shipped), but the profile preview shows
  // them unconditionally per explicit product direction (2026-08-01).
  // Revisit once Chat lands the real reveal timing.
  final int? age;
  final String? job;
  final String? school;
  final int? height;
  final RelationshipGoal? relationshipGoal;
  final SmokingStatus? smoking;
  final DrinkingStatus? drinking;
  final String? religion;
  final ZodiacSign? zodiacSign;

  @override
  List<Object?> get props => [
        uid,
        displayName,
        commonCategoryCount,
        activeQuizId,
        categoryIds,
        mainPhotoUrl,
        photoUrls,
        distanceKm,
        locationDisplayName,
        age,
        job,
        school,
        height,
        relationshipGoal,
        smoking,
        drinking,
        religion,
        zodiacSign,
      ];
}
