import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app_gate_cubit.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../bloc/location_picker_bloc.dart';
import '../bloc/location_picker_event.dart';
import '../bloc/location_picker_state.dart';

/// Hinge-style one-time location capture: drag the map under a fixed pin,
/// search a place, or use GPS. Its own gated route (`/location-setup`,
/// see `AppGateCubit.needsLocationSetup`/`routes.dart`) rather than an
/// onboarding step — a full-screen map isn't a form field.
class LocationPickerPage extends StatelessWidget {
  const LocationPickerPage({super.key, this.onSaved});

  /// Called once the location is saved, right before popping back (if this
  /// page was pushed, e.g. from Profile's "Change" link — null/no-op when
  /// reached via the onboarding gate route, which is the root of its own
  /// navigation stack and has nothing to pop to).
  final VoidCallback? onSaved;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LocationPickerBloc>()..add(const LocationPickerStarted()),
      child: _LocationPickerView(onSaved: onSaved),
    );
  }
}

class _LocationPickerView extends StatefulWidget {
  const _LocationPickerView({this.onSaved});

  final VoidCallback? onSaved;

  @override
  State<_LocationPickerView> createState() => _LocationPickerViewState();
}

class _LocationPickerViewState extends State<_LocationPickerView> {
  GoogleMapController? _mapController;
  CameraPosition? _pendingCamera;

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final initialState = context.read<LocationPickerBloc>().state;

    return Scaffold(
      body: MultiBlocListener(
        listeners: [
          BlocListener<LocationPickerBloc, LocationPickerState>(
            listenWhen: (previous, current) =>
                current.actionFailure != null &&
                current.actionFailure != previous.actionFailure,
            listener: (context, state) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(_messageFor(state.actionFailure!, l10n))));
            },
          ),
          BlocListener<LocationPickerBloc, LocationPickerState>(
            listenWhen: (previous, current) =>
                previous.latitude != current.latitude || previous.longitude != current.longitude,
            listener: (context, state) {
              _mapController?.animateCamera(CameraUpdate.newLatLng(LatLng(state.latitude, state.longitude)));
            },
          ),
          BlocListener<LocationPickerBloc, LocationPickerState>(
            listenWhen: (previous, current) => current.isComplete && !previous.isComplete,
            listener: (context, state) {
              context.read<AppGateCubit>().refresh();
              widget.onSaved?.call();
              if (Navigator.of(context).canPop()) Navigator.of(context).pop();
            },
          ),
        ],
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(initialState.latitude, initialState.longitude),
                zoom: 14,
              ),
              onMapCreated: (controller) => _mapController = controller,
              onCameraMove: (position) => _pendingCamera = position,
              onCameraIdle: () {
                final camera = _pendingCamera;
                if (camera == null) return;
                context.read<LocationPickerBloc>().add(
                      LocationPickerCameraIdle(
                        latitude: camera.target.latitude,
                        longitude: camera.target.longitude,
                      ),
                    );
              },
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
            ),
            const IgnorePointer(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 36),
                  child: Icon(Icons.location_on, size: 44, color: Colors.redAccent),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: _SearchBar(),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _ActionCard(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _messageFor(Failure failure, AppLocalizations l10n) {
    if (failure is PermissionFailure) {
      return switch (failure.message) {
        'location-permission-denied' => l10n.locationPermissionDeniedMessage,
        'location-services-disabled' => l10n.locationServicesDisabledMessage,
        _ => l10n.genericErrorTitle,
      };
    }
    return l10n.genericErrorTitle;
  }
}

class _SearchBar extends StatefulWidget {
  const _SearchBar();

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final state = context.watch<LocationPickerBloc>().state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: brand.elevatedSurface,
          borderRadius: AppRadii.input,
          elevation: 3,
          shadowColor: Colors.black.withValues(alpha: 0.2),
          child: TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: l10n.locationSearchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: state.isSearching
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  : null,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
            ),
            onChanged: (value) => context.read<LocationPickerBloc>().add(LocationPickerSearchChanged(value)),
          ),
        ),
        if (state.suggestions.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 6),
            constraints: const BoxConstraints(maxHeight: 240),
            decoration: BoxDecoration(color: brand.elevatedSurface, borderRadius: AppRadii.input),
            clipBehavior: Clip.antiAlias,
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 4),
              itemCount: state.suggestions.length,
              separatorBuilder: (_, _) => Divider(height: 1, color: brand.border),
              itemBuilder: (context, index) {
                final suggestion = state.suggestions[index];
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.place_outlined, size: 20),
                  title: Text(suggestion.description, style: Theme.of(context).textTheme.bodyMedium),
                  onTap: () {
                    _controller.clear();
                    FocusScope.of(context).unfocus();
                    context.read<LocationPickerBloc>().add(LocationPickerSuggestionSelected(suggestion.placeId));
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final state = context.watch<LocationPickerBloc>().state;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: brand.tintedSurface,
        borderRadius: AppRadii.card,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, -4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on, color: Theme.of(context).colorScheme.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.isResolvingLocation
                      ? l10n.resolvingLocationLabel
                      : (state.displayName.isEmpty ? '—' : state.displayName),
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppSecondaryButton(
            label: l10n.useCurrentLocationAction,
            leading: const Icon(Icons.my_location, size: 18),
            isLoading: state.isResolvingLocation,
            onPressed: () => context.read<LocationPickerBloc>().add(const LocationPickerCurrentLocationRequested()),
          ),
          const SizedBox(height: 10),
          AppPrimaryButton(
            label: l10n.confirmLocationAction,
            isLoading: state.isSaving,
            onPressed: state.canConfirm
                ? () => context.read<LocationPickerBloc>().add(const LocationPickerConfirmRequested())
                : null,
          ),
        ],
      ),
    );
  }
}
