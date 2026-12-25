// The Skin tab every companion app can show: the person's Véda skin results,
// read from Véda on this phone, kept in one place (the last tab before
// Profile) so skin is never the centre of an app that is about something
// else. On by default; Profile has the switch, with one gentle confirmation
// when turning it off. Without Véda it is still there, as a soft ghost chart
// and an invitation, because that is how a person learns Véda exists.

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_colors.dart';
import 'charts.dart';
import 'chart_carousel.dart';
import 'scaled_box.dart';
import 'chart_style.dart';
import 'common.dart';
import 'link_bridge.dart';
import 'metric_ghost.dart';
import 'metric_views.dart';
import 'open_veda.dart';
import 'score_ring.dart';
import 'theme.dart';
import 'veda_link.dart';

const _key = 'show_skin_tab';

/// Whether this app shows its Skin tab. Remembered on the phone.
class SkinTabPref {
  SkinTabPref._();

  static final instance = SkinTabPref._();

  final ValueNotifier<bool> shown = ValueNotifier(true);

  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      shown.value =
          (await SharedPreferences.getInstance()).getBool(_key) ?? true;
    } catch (_) {
      // On, as by default.
    }
  }

  Future<void> set(bool on) async {
    shown.value = on;
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, on);
    } catch (_) {
      // Still applies for this session.
    }
  }
}

/// Profile's "Show the Skin tab" row. Turning it off asks once.
class SkinTabSection extends StatelessWidget {
  const SkinTabSection({super.key, required this.loseOnOff});

  /// What the person would lose, in a few words, for the confirmation:
  /// "your skin by cycle phase and your Skin Score charts".
  final String loseOnOff;

  Future<void> _change(BuildContext context, bool on) async {
    if (on) {
      await SkinTabPref.instance.set(true);
      return;
    }
    final off = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Turn off the Skin tab?'),
        content: Text(
          "You'll lose $loseOnOff here. Your link with Véda stays as it is, "
          'and you can turn the tab back on any time in Profile.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Turn off'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Keep it'),
          ),
        ],
      ),
    );
    if (off == true) await SkinTabPref.instance.set(false);
  }

  @override
  Widget build(BuildContext context) {
    return CardBox(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      child: ValueListenableBuilder<bool>(
        valueListenable: SkinTabPref.instance.shown,
        builder: (context, on, _) => ProfileRow(
          icon: PhosphorIconsThin.sparkle,
          title: 'Show the Skin tab',
          subtitle:
              'Your Véda skin results, beside what you track here. They come '
              'from Véda on this phone.',
          trailing: Switch(value: on, onChanged: (v) => _change(context, v)),
        ),
      ),
    );
  }
}

/// The Skin tab itself.
/// Gates the Skin tab of an app sold on its own: only a member of the app (its
/// own plan, or Constellation) sees the person's Véda skin results here. Everyone else
/// sees a card that says so, that the tab is included with a membership, and how to get
/// Véda. Patron in Véda itself is not needed.
class SkinTabLock {
  const SkinTabLock({
    required this.unlocked,
    required this.ready,
    required this.onGetMembership,
  });

  /// Whether this person is a member of this app.
  final ValueListenable<bool> unlocked;

  /// Completes once the first membership check has run, so a member never sees
  /// the lock flash up first.
  final Future<void> ready;

  /// Opens the app's membership screen.
  final VoidCallback onGetMembership;
}

class SkinTabScreen extends StatelessWidget {
  const SkinTabScreen({
    super.key,
    required this.link,
    required this.bridge,
    this.cards = const [],
    this.more = const [],
    this.showTrend = true,
    this.ringSize = 148,
    this.hud = false,
    this.lock,
  });

  /// Set in an app sold on its own: the Skin tab then needs a membership.
  final SkinTabLock? lock;

  final VedaLinkStore link;
  final LinkBridge bridge;

  /// The app's own skin cards, straight after the score ring and before the
  /// metric rings and the 30-day trend ("Your skin by sleep", "Your skin by
  /// phase").
  final List<Widget> cards;

  /// More of the app's own cards, after the latest measurements (and the
  /// 30-day trend, when it is shown), before "Open Véda".
  final List<Widget> more;

  /// Whether the standard 30-day Skin Score chart is shown. An app whose own
  /// cards already chart the Skin Score over time can turn it off.
  final bool showTrend;

  /// How big the Skin Score ring is. An app with a busier tab can make it a
  /// little smaller so more of its own cards show without scrolling.
  final double ringSize;

  /// Bars in the readout look (Lifestyle).
  final bool hud;

  /// The average Skin Score of the last seven days, and of the seven before.
  ({double? now, double? before}) _weeks(DateTime today) {
    double? avg(int fromAgo, int toAgo) {
      final scores = <double>[];
      for (var i = fromAgo; i <= toAgo; i++) {
        final s = link.data.skinScoreOn(
          DateTime(today.year, today.month, today.day - i),
        );
        if (s != null) scores.add(s);
      }
      return scores.isEmpty
          ? null
          : scores.reduce((a, b) => a + b) / scores.length;
    }

    return (now: avg(0, 6), before: avg(7, 13));
  }

  @override
  Widget build(BuildContext context) {
    final gate = lock;
    if (gate == null) return _body(context, included: false);
    return FutureBuilder<void>(
      future: gate.ready,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        return ValueListenableBuilder<bool>(
          valueListenable: gate.unlocked,
          builder: (context, member, _) => member
              ? _body(context, included: true)
              : PinnedHeaderList(
                  header: const ScreenHeader(title: 'Skin'),
                  children: [
                    const SizedBox(height: 8),
                    _Locked(
                      bridge: bridge,
                      onGetMembership: gate.onGetMembership,
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _body(BuildContext context, {required bool included}) {
    final colors = context.colors;
    final readings = link.data.readings;
    final children = <Widget>[const SizedBox(height: 8)];
    if (readings.isEmpty) {
      children.add(_Invite(bridge: bridge, included: included));
    } else {
      final today = DateTime.now();
      final latest =
          (readings.toList()..sort((a, b) => a.takenAt.compareTo(b.takenAt)))
              .last;
      final w = _weeks(today);
      final change = w.now == null || w.before == null
          ? null
          : (w.now! - w.before!).round();
      children
        ..add(
          _Hero(
            score: latest.skinScore,
            change: change,
            on: latest.takenAt,
            size: ringSize,
          ),
        )
        ..add(const SizedBox(height: 16));
      // The app's own charts come straight after the score ring, so the first
      // chart a person sees is one of theirs.
      for (final c in cards) {
        children
          ..add(c)
          ..add(const SizedBox(height: 14));
      }
      children.add(_Latest(scores: latest.scores, hud: hud));
      if (showTrend) {
        children
          ..add(const SizedBox(height: 14))
          ..add(
            ChartCard(
              title: 'Skin Score, last 30 days',
              subtitle: 'From your Véda readings',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TrendChart(
                    days: [
                      for (var i = 29; i >= 0; i--)
                        () {
                          final d = DateTime(
                            today.year,
                            today.month,
                            today.day - i,
                          );
                          return TrendDay(d, score: link.data.skinScoreOn(d));
                        }(),
                    ],
                  ),
                  const ChartCaveat(
                    'A reading, not a diagnosis.',
                    difference: false,
                  ),
                ],
              ),
            ),
          );
      }
      for (final c in more) {
        children
          ..add(const SizedBox(height: 14))
          ..add(c);
      }
      children
        ..add(const SizedBox(height: 18))
        ..add(
          Center(
            child: TextButton(
              onPressed: openVeda,
              child: Text(
                'Open Véda for a new reading',
                style: TextStyle(color: colors.accentText),
              ),
            ),
          ),
        );
    }
    return PinnedHeaderList(
      header: const ScreenHeader(title: 'Skin'),
      children: children,
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.score,
    required this.change,
    required this.on,
    required this.size,
  });

  final double? score;
  final int? change;
  final DateTime on;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shown = score;
    final line = change == null
        ? 'Latest reading ${dayMonth(on)}'
        : change == 0
        ? 'About the same as the week before'
        : change! > 0
        ? 'Up $change on the week before'
        : 'Down ${-change!} on the week before';
    return Column(
      children: [
        // The same ring as Véda's own Today tab, so the score looks the same
        // wherever it is shown.
        ScoreRing(
          value: shown ?? 0,
          label: shown == null ? 'Waiting for\n1st Skin Score' : 'Skin Score',
          trackColor: colors.accentDim,
          fillColor: colors.accent,
          edgeColor: colors.accentText,
          valueColor: shown == null ? colors.textMuted : colors.textPrimary,
          labelColor: colors.textMuted,
          size: size,
          hasReading: shown != null,
          // the same glass look as Véda's own Skin Score ring
          glass: true,
        ),
        const SizedBox(height: 10),
        Text(
          line,
          style: TextStyle(fontSize: 13.5, color: colors.textSecondary),
        ),
      ],
    );
  }
}

/// The latest reading's measurements, in the app's chosen chart style.
class _Latest extends StatelessWidget {
  const _Latest({required this.scores, required this.hud});

  final Map<String, double> scores;
  final bool hud;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shown = {
      for (final k in kVedaMetrics)
        if (scores[k] != null) k: scores[k]!,
    };
    return ValueListenableBuilder<MetricStyle>(
      valueListenable: ChartStylePref.instance.style,
      builder: (context, style, _) => CardBox(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your latest measurements',
              style: TextStyle(
                fontSize: 18,
                fontFamily: kDisplayFont,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            MetricStyleToggle(
              value: style,
              onChanged: ChartStylePref.instance.set,
            ),
            const SizedBox(height: 10),
            ScaledBox(
              designWidth: 350,
              designHeight: 285,
              child: SwipeableChartPager<MetricStyle>(
                swipeable: !ChartCarouselScope.of(context),
                value: style,
                values: const [
                  MetricStyle.rings,
                  MetricStyle.petals,
                  MetricStyle.bars,
                ],
                onChanged: ChartStylePref.instance.set,
                builder: (s) => Center(
                  child: switch (s) {
                    MetricStyle.bars => MetricBarsView(
                      scores: shown,
                      colors: colors,
                      onTap: (_) {},
                      hud: hud,
                    ),
                    MetricStyle.rings => MetricRingsView(
                      scores: shown,
                      colors: colors,
                      onTap: (_) {},
                    ),
                    MetricStyle.petals => MetricPetalsView(
                      scores: shown,
                      colors: colors,
                      onTap: (_) {},
                    ),
                  },
                ),
              ),
            ),
            const ChartCaveat(
              'Taken from your latest Véda reading.',
              difference: false,
            ),
          ],
        ),
      ),
    );
  }
}

/// Without any Véda readings here yet: a ghost of the chart and what to do.
/// Whether Véda is on this phone: what the phone says, or, where it cannot be
/// asked, what reading Véda's feed came back with.
bool _vedaHere(LinkBridge bridge) {
  final status = bridge.readOf(LinkApp.skin).status;
  if (status == LinkStatus.connected) return true;
  return bridge.isInstalled(LinkApp.skin) ??
      (status != LinkStatus.notInstalled && status != LinkStatus.unknown);
}

class _Invite extends StatelessWidget {
  const _Invite({required this.bridge, this.included = false});

  final LinkBridge bridge;

  /// In an app sold on its own, for a member: says the Skin tab comes with the membership.
  final bool included;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: bridge,
      builder: (context, _) {
        final status = bridge.readOf(LinkApp.skin).status;
        final installed = _vedaHere(bridge);
        final unlinked = installed && status == LinkStatus.unlinked;
        return CardBox(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'See your skin here too',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: kDisplayFont,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                unlinked
                    ? 'You have unlinked Véda from this app. Switch it back on in '
                          'Profile, under "My other Véda apps", and your Skin Score '
                          'and measurements appear here.'
                    : status == LinkStatus.connected
                    ? 'Connected to Véda. Your Skin Score and measurements '
                          'appear here after your next reading there.'
                    : installed
                    ? 'Véda is on this phone. Turn on "Connect all my Véda '
                          'apps" in Profile here, and in Profile in Véda '
                          'too. Your Skin Score and measurements then appear '
                          'beside what you track.'
                    : 'Véda is our skin app. It reads your skin from a quick '
                          'photo, and its results show up here, beside what '
                          'you track. Nothing leaves your phone.'
                          '${included ? ' This tab is included with your '
                                    'membership, at no extra cost.' : ''}',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 230,
                child: ValueListenableBuilder<MetricStyle>(
                  valueListenable: ChartStylePref.instance.style,
                  builder: (context, style, _) => GhostMetricChart(
                    style: style,
                    keys: const ['redness', 'texture', 'pores', 'spots'],
                    colors: colors,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(
                  onPressed: openVeda,
                  child: Text(installed ? 'Open Véda' : 'Get Véda'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// What a person who is not a member sees in the Skin tab of an app sold on its own.
class _Locked extends StatelessWidget {
  const _Locked({required this.bridge, required this.onGetMembership});

  final LinkBridge bridge;
  final VoidCallback onGetMembership;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: bridge,
      builder: (context, _) {
        final installed = _vedaHere(bridge);
        return CardBox(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your skin, beside everything you track',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: kDisplayFont,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Véda reads your skin from a quick photo, and its results '
                'appear here. This tab is included '
                'with your membership, at no extra cost. Nothing leaves your '
                'phone.',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 200,
                child: ValueListenableBuilder<MetricStyle>(
                  valueListenable: ChartStylePref.instance.style,
                  builder: (context, style, _) => GhostMetricChart(
                    style: style,
                    keys: const ['redness', 'texture', 'pores', 'spots'],
                    colors: colors,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              GoldButton(
                key: const Key('skinGetMembership'),
                label: 'Get a membership',
                onPressed: onGetMembership,
                quiet: false,
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(
                  onPressed: openVeda,
                  child: Text(installed ? 'Open Véda' : 'Get Véda'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
