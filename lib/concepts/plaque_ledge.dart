// The ledge built into the foot of a centrepiece on Today: the app's own earth
// or stone edged in gold, with two plaques set into it, the timer and the day's
// note, and a line under them saying when a day was last noted. It is part of
// the picture, not a pair of buttons under it. Each app gives it its own
// colours; Smile, Mind and Eyes share it.

import 'package:flutter/material.dart';

import '../veda_ui.dart';
import 'model.dart';
import 'screens.dart';

/// How tall the ledge is, and how far it laps up over the picture's foot.
const kPlaqueLedgeHeight = 104.0;

/// The left plaque, when it is not the app's timer.
class PlaqueAction {
  const PlaqueAction({
    required this.icon,
    required this.label,
    required this.done,
    required this.onTap,
  });

  final IconData icon;
  final String label;

  /// Lit, as done today.
  final bool done;
  final void Function(BuildContext context) onTap;
}

/// The colours of one app's ledge.
class PlaqueLook {
  const PlaqueLook({
    required this.bank,
    required this.plaque,
    required this.plaqueDone,
    required this.glow,
    this.ink = const Color(0xFFF4EEDC),
  });

  /// The bank, top to bottom.
  final List<Color> bank;

  /// A plaque, top to bottom, and the same once its thing is done today.
  final List<Color> plaque, plaqueDone;

  /// The light round a plaque that is done, and its check mark.
  final Color glow;

  /// The words and icons on a plaque.
  final Color ink;
}

class PlaqueLedge extends StatelessWidget {
  const PlaqueLedge({
    super.key,
    required this.app,
    required this.store,
    required this.now,
    required this.look,
    this.first,
  });

  /// The left plaque in place of the timer's (an app with no timer).
  final PlaqueAction? first;

  final ConceptApp app;
  final ConceptStore store;
  final DateTime now;
  final PlaqueLook look;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final today = store.data.days[dayKey(now)];
    final first = this.first;
    final timer = first == null ? app.timer! : null;
    final timerDone =
        timer?.check != null && (today?.checks.contains(timer!.check) ?? false);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: look.bank,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
        border: Border.all(color: colors.accent.withValues(alpha: 0.7)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: first != null
                        ? _Plaque(
                            look: look,
                            key: const Key('firstPlaque'),
                            icon: first.icon,
                            label: first.label,
                            done: first.done,
                            onTap: () => first.onTap(context),
                          )
                        : _Plaque(
                            look: look,
                            key: const Key('timerTile'),
                            icon: timer!.icon,
                            label: timer.title,
                            done: timerDone,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    TimerPage(spec: timer, store: store),
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Plaque(
                      look: look,
                      key: const Key('noteToday'),
                      icon: PhosphorIconsThin.notePencil,
                      label: today == null ? 'Note today' : 'Change today',
                      done: today != null,
                      onTap: () => showDaySheet(context, app, store, now),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                app.since(store.data, now),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: look.ink.withValues(alpha: 0.75),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A plaque in a gold frame; it lights once its thing is done today.
class _Plaque extends StatelessWidget {
  const _Plaque({
    super.key,
    required this.look,
    required this.icon,
    required this.label,
    required this.done,
    required this.onTap,
  });

  final PlaqueLook look;
  final IconData icon;
  final String label;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.accent;
    final cream = look.ink;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: done ? look.plaqueDone : look.plaque,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Color.lerp(accent, Colors.white, done ? 0.35 : 0.1)!,
            width: done ? 1.6 : 1.1,
          ),
          boxShadow: done
              ? [
                  BoxShadow(
                    color: look.glow.withValues(alpha: 0.30),
                    blurRadius: 14,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            // grows with the text size, then shrinks to fit the plaque
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    done ? PhosphorIconsThin.checkCircle : icon,
                    size: 20,
                    color: done ? look.glow : cream,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontFamily: kDisplayFont,
                      color: cream,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
