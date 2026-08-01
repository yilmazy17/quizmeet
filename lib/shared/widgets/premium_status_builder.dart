import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/di/injector.dart';
import '../../features/premium/domain/entities/premium_status.dart';
import '../../features/premium/domain/repositories/premium_repository.dart';

/// Subscribes to `PremiumRepository.watchStatus()` for as long as this
/// widget is mounted and rebuilds [builder] with just the `isPremium` bool
/// whenever it changes — the shared plumbing behind every bit of premium
/// chrome (bottom nav bar, app bars) so each call site doesn't hand-roll
/// its own `StreamSubscription`/`setState`/`dispose` boilerplate.
class PremiumStatusBuilder extends StatefulWidget {
  const PremiumStatusBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, bool isPremium) builder;

  @override
  State<PremiumStatusBuilder> createState() => _PremiumStatusBuilderState();
}

class _PremiumStatusBuilderState extends State<PremiumStatusBuilder> {
  bool _isPremium = false;
  late final StreamSubscription<PremiumStatus> _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = sl<PremiumRepository>().watchStatus().listen((status) {
      if (mounted) setState(() => _isPremium = status.isPremium);
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _isPremium);
}
