// The list of an app's quiet sounds, laid out like a music playlist: a small
// cover for each, its name, a highlighted row with moving bars for the one that
// is playing. Tapping a row plays it. Shared by Routine's Nature Mode and
// Mind's Meditation Garden, and ready for a study mode.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'theme.dart';
import 'sound_player.dart';

/// What the playlist shows for one track.
class SoundListing {
  const SoundListing({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

/// Opens the playlist over the current page. Tapping outside it closes the
/// sheet only. [listing] says what each of [sound]'s tracks looks like.
void showSoundPlaylist<T extends Object>(
  BuildContext context,
  SoundPlayer<T> sound, {
  required String title,
  required SoundListing Function(T track) listing,
}) {
  final colors = context.colors;
  showModalBottomSheet<void>(
    context: context,
    // as tall as the list needs; it scrolls on a very short phone
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: colors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheet) => SafeArea(
      child: ListenableBuilder(
        listenable: sound,
        builder: (context, _) => Padding(
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 21,
                    fontFamily: kDisplayFont,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final track in sound.tracks)
                      _Row(
                        key: Key('sound_${_keyOf(track)}'),
                        icon: listing(track).icon,
                        label: listing(track).label,
                        selected: track == sound.current,
                        playing: sound.playing && track == sound.current,
                        onTap: () {
                          sound.choose(track);
                          Navigator.of(sheet).pop();
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The row's key: an enum's name, else the track's own text.
String _keyOf(Object track) => track is Enum ? track.name : track.toString();

/// A track's cover: a small rounded tile in two colours of the app's light,
/// with a symbol. Used in the playlist and in player bars.
class SoundCover extends StatelessWidget {
  const SoundCover({super.key, required this.icon, this.size = 46});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.card, colors.accentDim.withValues(alpha: 0.55)],
        ),
        border: Border.all(color: colors.accentDim.withValues(alpha: 0.6)),
      ),
      child: Icon(icon, size: size * 0.5, color: colors.accentText),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.playing,
    required this.onTap,
  });

  final IconData icon;
  final String label;

  /// The row that is chosen, whether or not it is making sound right now.
  final bool selected;
  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: playing ? '$label, playing' : label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected ? colors.accent.withValues(alpha: 0.10) : null,
          ),
          child: Row(
            children: [
              SoundCover(icon: icon, size: 46),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15.5,
                    color: selected ? colors.accentText : colors.textPrimary,
                  ),
                ),
              ),
              if (playing) _Bars(color: colors.accentText),
            ],
          ),
        ),
      ),
    );
  }
}

/// Three small bars that rise and fall, the sign of what is playing. Still
/// when the phone asks for reduced motion.
class _Bars extends StatefulWidget {
  const _Bars({required this.color});

  final Color color;

  @override
  State<_Bars> createState() => _BarsState();
}

class _BarsState extends State<_Bars> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c
        ..stop()
        ..value = 0.3;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 20,
    height: 18,
    child: AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              width: 4,
              height:
                  5 +
                  13 *
                      (0.5 +
                          0.5 *
                              math.sin(
                                2 *
                                    math.pi *
                                    (_c.value * (1 + i * 0.35) + i * 0.3),
                              )),
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    ),
  );
}
