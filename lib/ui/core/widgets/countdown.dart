import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/services/clock.dart';

/// Builds again every second with the time that is left, which ends at zero.
class Countdown extends ConsumerStatefulWidget {
  const Countdown({
    super.key,
    required this.until,
    required this.longest,
    required this.builder,
  });

  final DateTime until;

  /// The most that can be left, because the clock of the phone can be behind
  /// the server.
  final Duration longest;
  final Widget Function(Duration left) builder;

  @override
  ConsumerState<Countdown> createState() => _CountdownState();
}

class _CountdownState extends ConsumerState<Countdown> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.until.difference(ref.watch(clockProvider)());
    return widget.builder(switch (left) {
      Duration(isNegative: true) => Duration.zero,
      _ when left > widget.longest => widget.longest,
      _ => left,
    });
  }
}

/// For example `1:05`.
String formatCountdown(Duration left) =>
    '${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}';
