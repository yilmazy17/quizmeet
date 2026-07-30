import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../../../../core/error/failure.dart';
import '../../../../core/error/friendly_error.dart';
import '../../../../core/utils/result.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/firestore_paths.dart';
import '../../domain/entities/picked_location.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../domain/repositories/location_repository.dart';

/// Comes from `GOOGLE_MAPS_API_KEY` in `env.json` (gitignored) via
/// `--dart-define-from-file=env.json` — never hardcoded in source. Needs
/// "Places API" and "Geocoding API" enabled and billing active on the
/// project. The matching Maps SDK key for rendering the map itself is
/// separate, native config: `android/local.properties` (mapsApiKey) and
/// `ios/Flutter/Secrets.xcconfig` (GOOGLE_MAPS_API_KEY) — see their
/// `.example` counterparts.
const _placesApiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');

class LocationRepositoryImpl implements LocationRepository {
  LocationRepositoryImpl({required AuthService authService, FirebaseFirestore? firestore, http.Client? httpClient})
      : _authService = authService,
        _firestore = firestore ?? FirestorePaths.instance,
        _httpClient = httpClient ?? http.Client();

  final AuthService _authService;
  final FirebaseFirestore _firestore;
  final http.Client _httpClient;

  @override
  Future<Result<PickedLocation>> getCurrentDeviceLocation() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        return const Err(PermissionFailure('location-permission-denied'));
      }
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const Err(PermissionFailure('location-services-disabled'));
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
      );
      final name = await _reverseGeocodeOrFallback(position.latitude, position.longitude);
      return Ok(PickedLocation(latitude: position.latitude, longitude: position.longitude, displayName: name));
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'get-current-location'));
    }
  }

  @override
  Future<Result<String>> reverseGeocode({required double latitude, required double longitude}) async {
    try {
      return Ok(await _reverseGeocodeOrFallback(latitude, longitude));
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'reverse-geocode'));
    }
  }

  /// Never throws — falls back to a plain coordinates label if the device
  /// can't resolve a placemark (offline, unsupported region, etc.), since a
  /// failed reverse-geocode shouldn't block picking a location.
  Future<String> _reverseGeocodeOrFallback(double latitude, double longitude) async {
    try {
      final placemarks = await geocoding.Geocoding().placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) return _coordinatesLabel(latitude, longitude);
      final placemark = placemarks.first;
      final district = (placemark.subLocality?.isNotEmpty ?? false) ? placemark.subLocality : placemark.locality;
      final city = placemark.administrativeArea;
      final parts = [district, city].whereType<String>().where((s) => s.isNotEmpty).toSet().toList();
      return parts.isEmpty ? _coordinatesLabel(latitude, longitude) : parts.join(', ');
    } catch (_) {
      return _coordinatesLabel(latitude, longitude);
    }
  }

  String _coordinatesLabel(double latitude, double longitude) =>
      '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';

  @override
  Future<Result<List<PlaceSuggestion>>> searchPlaces(String query) async {
    if (query.trim().isEmpty) return const Ok([]);
    try {
      final uri = Uri.https('maps.googleapis.com', '/maps/api/place/autocomplete/json', {
        'input': query,
        'key': _placesApiKey,
        'language': 'tr',
        'components': 'country:tr',
      });
      final response = await _httpClient.get(uri);
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final status = body['status'] as String?;
      if (status != 'OK' && status != 'ZERO_RESULTS') {
        return Err(UnknownFailure(body['error_message'] as String? ?? status ?? 'places-autocomplete-failed'));
      }
      final predictions = (body['predictions'] as List<dynamic>? ?? const [])
          .map((p) => PlaceSuggestion(
                placeId: p['place_id'] as String,
                description: p['description'] as String,
              ))
          .toList();
      return Ok(predictions);
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'search-places'));
    }
  }

  @override
  Future<Result<PickedLocation>> resolvePlace(String placeId) async {
    try {
      final uri = Uri.https('maps.googleapis.com', '/maps/api/place/details/json', {
        'place_id': placeId,
        'fields': 'geometry,formatted_address,name',
        'key': _placesApiKey,
        'language': 'tr',
      });
      final response = await _httpClient.get(uri);
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final status = body['status'] as String?;
      if (status != 'OK') {
        return Err(UnknownFailure(body['error_message'] as String? ?? status ?? 'place-details-failed'));
      }
      final result = body['result'] as Map<String, dynamic>;
      final location = (result['geometry'] as Map<String, dynamic>)['location'] as Map<String, dynamic>;
      final lat = (location['lat'] as num).toDouble();
      final lng = (location['lng'] as num).toDouble();
      final name =
          (result['name'] as String?) ?? (result['formatted_address'] as String?) ?? _coordinatesLabel(lat, lng);
      return Ok(PickedLocation(latitude: lat, longitude: lng, displayName: name));
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'resolve-place'));
    }
  }

  @override
  Future<Result<void>> saveLocation(PickedLocation location) async {
    try {
      final uid = _authService.currentUser!.uid;
      await FirestorePaths.userDoc(_firestore, uid).set({
        'location': GeoPoint(location.latitude, location.longitude),
        'locationDisplayName': location.displayName,
      }, SetOptions(merge: true));
      return const Ok(null);
    } on FirebaseException catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'save-location', fallback: UnknownFailure(e.message ?? e.code)));
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'save-location-failed'));
    }
  }

  @override
  Future<Result<bool>> hasSavedLocation(String uid) async {
    try {
      final snapshot = await FirestorePaths.userDoc(_firestore, uid).get();
      return Ok(snapshot.data()?['location'] != null);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'has-saved-location', fallback: UnknownFailure(e.message ?? e.code)),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'has-saved-location-failed'));
    }
  }
}
