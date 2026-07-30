import 'package:equatable/equatable.dart';

sealed class LocationPickerEvent extends Equatable {
  const LocationPickerEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched once when the screen opens — tries to center the map on the
/// device's current location; silently keeps the default center if that
/// fails (permission denied, no GPS fix, etc.), since the user can still
/// search or drag the pin manually, or retry via the GPS button.
class LocationPickerStarted extends LocationPickerEvent {
  const LocationPickerStarted();
}

/// Fired once the map settles after a drag — `GoogleMap.onCameraIdle` is
/// already a single, final event (not a per-frame stream), so this needs no
/// extra debouncing of its own.
class LocationPickerCameraIdle extends LocationPickerEvent {
  const LocationPickerCameraIdle({required this.latitude, required this.longitude});
  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}

class LocationPickerSearchChanged extends LocationPickerEvent {
  const LocationPickerSearchChanged(this.query);
  final String query;

  @override
  List<Object?> get props => [query];
}

/// Internal: fired after [LocationPickerSearchChanged]'s debounce timer
/// elapses without a newer query superseding it.
class LocationPickerSearchDebounceElapsed extends LocationPickerEvent {
  const LocationPickerSearchDebounceElapsed(this.query);
  final String query;

  @override
  List<Object?> get props => [query];
}

class LocationPickerSuggestionSelected extends LocationPickerEvent {
  const LocationPickerSuggestionSelected(this.placeId);
  final String placeId;

  @override
  List<Object?> get props => [placeId];
}

class LocationPickerCurrentLocationRequested extends LocationPickerEvent {
  const LocationPickerCurrentLocationRequested();
}

class LocationPickerConfirmRequested extends LocationPickerEvent {
  const LocationPickerConfirmRequested();
}
