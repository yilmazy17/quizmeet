import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/place_suggestion.dart';

/// Istanbul — a reasonable default center for this (Turkey-focused) app
/// before the device's real location resolves.
const kDefaultMapLatitude = 41.0082;
const kDefaultMapLongitude = 28.9784;

class LocationPickerState extends Equatable {
  const LocationPickerState({
    this.latitude = kDefaultMapLatitude,
    this.longitude = kDefaultMapLongitude,
    this.displayName = '',
    this.searchQuery = '',
    this.suggestions = const [],
    this.isSearching = false,
    this.isResolvingLocation = false,
    this.isSaving = false,
    this.actionFailure,
    this.isComplete = false,
  });

  final double latitude;
  final double longitude;
  final String displayName;
  final String searchQuery;
  final List<PlaceSuggestion> suggestions;
  final bool isSearching;

  /// True while resolving GPS or reverse-geocoding a dropped pin.
  final bool isResolvingLocation;
  final bool isSaving;

  /// One-shot; the page shows it once (snackbar) then clears it.
  final Failure? actionFailure;
  final bool isComplete;

  bool get canConfirm => displayName.trim().isNotEmpty && !isSaving;

  LocationPickerState copyWith({
    double? latitude,
    double? longitude,
    String? displayName,
    String? searchQuery,
    List<PlaceSuggestion>? suggestions,
    bool? isSearching,
    bool? isResolvingLocation,
    bool? isSaving,
    Failure? actionFailure,
    bool clearActionFailure = false,
    bool? isComplete,
  }) {
    return LocationPickerState(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      displayName: displayName ?? this.displayName,
      searchQuery: searchQuery ?? this.searchQuery,
      suggestions: suggestions ?? this.suggestions,
      isSearching: isSearching ?? this.isSearching,
      isResolvingLocation: isResolvingLocation ?? this.isResolvingLocation,
      isSaving: isSaving ?? this.isSaving,
      actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
      isComplete: isComplete ?? this.isComplete,
    );
  }

  @override
  List<Object?> get props => [
        latitude,
        longitude,
        displayName,
        searchQuery,
        suggestions,
        isSearching,
        isResolvingLocation,
        isSaving,
        actionFailure,
        isComplete,
      ];
}
