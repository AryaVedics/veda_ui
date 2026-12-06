// Controls that sit back while a full-screen room is left alone, as in Routine's
// Nature Mode: a few seconds after the last touch they fade to a quiet 30%,
// and any touch brings them back to full. They stay tappable the whole time.
//
// Wrap the room in [IdleFade] and each control (the player, the close button)
// in [SitsBack].

import 'dart:async';

import 'package:flutter/widgets.dart';

class IdleFade extends StatefulWidget {
  const IdleFade({
    super.key,
    required this.child,
    this.after = const Duration(seconds: 5),
  });

  final Widget child;

  /// How long the room must be left alone before the controls sit back.
  final Duration after;

  /// Whether the nearest [IdleFade] is idle (false when there is none).
  /// Listens, so the caller rebuilds when it changes.
  static bool idleOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_IdleScope>();
    return scope?.idle ?? false;
  }

  @override
  State<IdleFade> createState() => _IdleFadeState();
}

class _IdleFadeState extends State<IdleFade> {
  var _idle = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _wake();
  }

  void _wake() {
    _timer?.cancel();
    if (_idle) setState(() => _idle = false);
    _timer = Timer(widget.after, () {
      if (mounted) setState(() => _idle = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => _wake(),
    child: _IdleScope(idle: _idle, child: widget.child),
  );
}

class _IdleScope extends InheritedWidget {
  const _IdleScope({required this.idle, required super.child});

  final bool idle;

  @override
  bool updateShouldNotify(_IdleScope old) => old.idle != idle;
}

/// A control that sits back (to 30%) while its [IdleFade] is idle.
class SitsBack extends StatelessWidget {
  const SitsBack({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: IdleFade.idleOf(context) ? 0.3 : 1,
    duration: const Duration(milliseconds: 900),
    child: child,
  );
}
