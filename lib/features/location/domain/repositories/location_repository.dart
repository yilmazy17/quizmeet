import '../../../../core/utils/result.dart';
import '../entities/picked_location.dart';
import '../entities/place_suggestion.dart';

abstract class LocationRepository {
  /// Resolves the device's current GPS position and reverse-geocodes it
  /// into a display name. Requests location permission if needed.
  Future<Result<PickedLocation>> getCurrentDeviceLocation();

  /// Reverse-geocodes a raw coordinate (e.g. wherever the user dragged the
  /// map pin to) into a "District, City"-style display name.
  Future<Result<String>> reverseGeocode({required double latitude, required double longitude});

  /// Google Places Autocomplete for the search bar.
  Future<Result<List<PlaceSuggestion>>> searchPlaces(String query);

  /// Resolves a tapped autocomplete suggestion into real coordinates.
  Future<Result<PickedLocation>> resolvePlace(String placeId);

  /// Persists the confirmed location onto the current user's Firestore doc.
  Future<Result<void>> saveLocation(PickedLocation location);

  /// Whether the current user already has a saved location — drives the
  /// app-level routing gate between onboarding/link-accounts and quiz setup.
  Future<Result<bool>> hasSavedLocation(String uid);
}
