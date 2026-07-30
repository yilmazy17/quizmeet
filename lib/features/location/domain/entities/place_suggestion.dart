import 'package:equatable/equatable.dart';

/// One row from Google Places Autocomplete — just enough to show in a list
/// and resolve to a [PickedLocation] on tap via `LocationRepository.resolvePlace`.
class PlaceSuggestion extends Equatable {
  const PlaceSuggestion({required this.placeId, required this.description});

  final String placeId;
  final String description;

  @override
  List<Object?> get props => [placeId, description];
}
