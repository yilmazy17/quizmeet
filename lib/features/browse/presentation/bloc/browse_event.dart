import 'package:equatable/equatable.dart';

sealed class BrowseEvent extends Equatable {
  const BrowseEvent();

  @override
  List<Object?> get props => [];
}

class BrowseStarted extends BrowseEvent {
  const BrowseStarted();
}

class BrowseRefreshRequested extends BrowseEvent {
  const BrowseRefreshRequested();
}
