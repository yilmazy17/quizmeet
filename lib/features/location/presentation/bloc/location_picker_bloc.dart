import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/picked_location.dart';
import '../../domain/repositories/location_repository.dart';
import 'location_picker_event.dart';
import 'location_picker_state.dart';

class LocationPickerBloc extends Bloc<LocationPickerEvent, LocationPickerState> {
  LocationPickerBloc(this._repository) : super(const LocationPickerState()) {
    on<LocationPickerStarted>(_onStarted);
    on<LocationPickerCameraIdle>(_onCameraIdle);
    on<LocationPickerSearchChanged>(_onSearchChanged);
    on<LocationPickerSearchDebounceElapsed>(_onSearchDebounceElapsed);
    on<LocationPickerSuggestionSelected>(_onSuggestionSelected);
    on<LocationPickerCurrentLocationRequested>(_onCurrentLocationRequested);
    on<LocationPickerConfirmRequested>(_onConfirmRequested);
  }

  final LocationRepository _repository;
  Timer? _searchDebounce;

  Future<void> _onStarted(LocationPickerStarted event, Emitter<LocationPickerState> emit) async {
    emit(state.copyWith(isResolvingLocation: true));
    final result = await _repository.getCurrentDeviceLocation();
    result.when(
      ok: (location) => emit(state.copyWith(
        latitude: location.latitude,
        longitude: location.longitude,
        displayName: location.displayName,
        isResolvingLocation: false,
      )),
      // Silent — the default map center stands, and the GPS button lets the
      // user retry (with a visible error that time) whenever they want.
      err: (_) => emit(state.copyWith(isResolvingLocation: false)),
    );
  }

  Future<void> _onCameraIdle(LocationPickerCameraIdle event, Emitter<LocationPickerState> emit) async {
    emit(state.copyWith(latitude: event.latitude, longitude: event.longitude, isResolvingLocation: true));
    final result = await _repository.reverseGeocode(latitude: event.latitude, longitude: event.longitude);
    result.when(
      ok: (name) => emit(state.copyWith(displayName: name, isResolvingLocation: false)),
      err: (failure) => emit(state.copyWith(isResolvingLocation: false, actionFailure: failure)),
    );
  }

  void _onSearchChanged(LocationPickerSearchChanged event, Emitter<LocationPickerState> emit) {
    emit(state.copyWith(searchQuery: event.query, clearActionFailure: true));
    _searchDebounce?.cancel();
    if (event.query.trim().isEmpty) {
      emit(state.copyWith(suggestions: const []));
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 400), () => add(LocationPickerSearchDebounceElapsed(event.query)));
  }

  Future<void> _onSearchDebounceElapsed(
    LocationPickerSearchDebounceElapsed event,
    Emitter<LocationPickerState> emit,
  ) async {
    if (event.query != state.searchQuery) return;
    emit(state.copyWith(isSearching: true));
    final result = await _repository.searchPlaces(event.query);
    result.when(
      ok: (suggestions) => emit(state.copyWith(suggestions: suggestions, isSearching: false)),
      err: (failure) => emit(state.copyWith(isSearching: false, actionFailure: failure)),
    );
  }

  Future<void> _onSuggestionSelected(
    LocationPickerSuggestionSelected event,
    Emitter<LocationPickerState> emit,
  ) async {
    emit(state.copyWith(isResolvingLocation: true, suggestions: const [], searchQuery: ''));
    final result = await _repository.resolvePlace(event.placeId);
    result.when(
      ok: (location) => emit(state.copyWith(
        latitude: location.latitude,
        longitude: location.longitude,
        displayName: location.displayName,
        isResolvingLocation: false,
      )),
      err: (failure) => emit(state.copyWith(isResolvingLocation: false, actionFailure: failure)),
    );
  }

  Future<void> _onCurrentLocationRequested(
    LocationPickerCurrentLocationRequested event,
    Emitter<LocationPickerState> emit,
  ) async {
    emit(state.copyWith(isResolvingLocation: true, clearActionFailure: true));
    final result = await _repository.getCurrentDeviceLocation();
    result.when(
      ok: (location) => emit(state.copyWith(
        latitude: location.latitude,
        longitude: location.longitude,
        displayName: location.displayName,
        isResolvingLocation: false,
      )),
      err: (failure) => emit(state.copyWith(isResolvingLocation: false, actionFailure: failure)),
    );
  }

  Future<void> _onConfirmRequested(LocationPickerConfirmRequested event, Emitter<LocationPickerState> emit) async {
    if (!state.canConfirm) return;
    emit(state.copyWith(isSaving: true, clearActionFailure: true));
    final result = await _repository.saveLocation(
      PickedLocation(latitude: state.latitude, longitude: state.longitude, displayName: state.displayName),
    );
    result.when(
      ok: (_) => emit(state.copyWith(isSaving: false, isComplete: true)),
      err: (failure) => emit(state.copyWith(isSaving: false, actionFailure: failure)),
    );
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}
