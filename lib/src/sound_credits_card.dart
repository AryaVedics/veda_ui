// Thanks to the people whose recordings play in an app's sound page: who made
// each one, and the licence that let us use it. Folded away until you open it,
// so it never crowds the page. Shared by every app with a sound page; each
// gives its own words and its own list.

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart' show PhosphorIconsThin;

import 'app_colors.dart';
import 'common.dart';

/// One line of the credits: what the track is called, and who made it.
class SoundCredit {
  const SoundCredit(this.label, this.credit);

  final String label;
  final String credit;
}

class SoundCreditsCard extends StatefulWidget {
  const SoundCreditsCard({
    super.key,
    required this.semanticLabel,
    required this.intro,
    required this.credits,
  });

  /// What a screen reader says for the folded card, such as "Garden sounds
  /// credits".
  final String semanticLabel;

  /// The paragraph above the list: where the recordings come from and under
  /// what licence.
  final String intro;
  final List<SoundCredit> credits;

  @override
  State<SoundCreditsCard> createState() => _SoundCreditsCardState();
}

class _SoundCreditsCardState extends State<SoundCreditsCard> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            expanded: _open,
            label: widget.semanticLabel,
            child: InkWell(
              onTap: () => setState(() => _open = !_open),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Thanks to the people who recorded them',
                        style: TextStyle(
                          fontSize: 14,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: _open ? 0.5 : 0,
                      duration: const Duration(milliseconds: 220),
                      child: Icon(
                        PhosphorIconsThin.caretDown,
                        size: 20,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: _open
                ? _details(colors)
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _details(AppColors colors) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.intro,
          style: TextStyle(
            fontSize: 13.5,
            height: 1.5,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        for (final info in widget.credits)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: Text(
                    info.label,
                    style: TextStyle(fontSize: 13, color: colors.textPrimary),
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Text(
                    info.credit,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: colors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
