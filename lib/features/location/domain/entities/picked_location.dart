import 'package:equatable/equatable.dart';

/// A resolved point on the map, however it was chosen (dragging the pin,
/// picking a search suggestion, or GPS) — always carries both the raw
/// coordinates and a short human-readable label (e.g. "Kartal, İstanbul").
class PickedLocation extends Equatable {
  const PickedLocation({required this.latitude, required this.longitude, required this.displayName});

  final double latitude;
  final double longitude;
  final String displayName;

  @override
  List<Object?> get props => [latitude, longitude, displayName];
}
