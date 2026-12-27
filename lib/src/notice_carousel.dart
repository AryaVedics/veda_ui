// The swipeable notice carousel the Véda apps share: short, honest messages
// on the bare canvas, one at a time, each with its own × to dismiss it for
// good. The same rules as Véda's Today tab: a message is shown once it
// first appears, stays for fourteen days from then, and is gone for good once
// dismissed. Each app passes in its own messages, keyed by [appKey].

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_colors.dart';
import 'backup.dart' show BackupController;
import 'mini_ring.dart';
import 'scroll_message.dart';
import 'ui_scale.dart';

/// How long a message stays after it is first shown.
const kNoticeLifetime = Duration(days: 14);

/// One message: a stable [id] (what its dismissal and first showing are
/// remembered under), its icon, and its text. With [onTap] the message is a
/// button (the "Did you know?" note opens its page).
class NoticeMessage {
  const NoticeMessage(this.id, this.icon, this.text, {this.onTap});

  final String id;
  final IconData icon;
  final String text;
  final void Function(BuildContext context)? onTap;
}

/// Which of [messages] should show now, in order. Records the first showing of
/// each one it shows, so the fourteen days start then.
Future<List<NoticeMessage>> visibleNotices(
  String appKey,
  List<NoticeMessage> messages, {
  required DateTime now,
  SharedPreferences? prefs,
}) async {
  final store = prefs ?? await SharedPreferences.getInstance();
  final out = <NoticeMessage>[];
  for (final m in messages) {
    final dismissedKey = 'notice.$appKey.${m.id}.dismissed';
    if (store.getBool(dismissedKey) ?? false) continue;
    final shownKey = 'notice.$appKey.${m.id}.shownAt';
    final shownMs = store.getInt(shownKey);
    if (shownMs == null) {
      await store.setInt(shownKey, now.millisecondsSinceEpoch);
    } else if (now.difference(DateTime.fromMillisecondsSinceEpoch(shownMs)) >=
        kNoticeLifetime) {
      continue;
    }
    out.add(m);
  }
  return out;
}

/// Marks [m] dismissed for good in [appKey]'s messages.
Future<void> dismissNotice(
  String appKey,
  NoticeMessage m, {
  SharedPreferences? prefs,
}) async {
  final store = prefs ?? await SharedPreferences.getInstance();
  await store.setBool('notice.$appKey.${m.id}.dismissed', true);
}

/// The carousel itself.
///
/// Where it goes, in every Véda app (the rule, from Véda's own Today tab):
/// - At the top of Today, directly under the header and the date, and above the
///   centrepiece. Never at the bottom of the page and never in the scrolling
///   cards. Véda draws it in the row beside its Skin Score ring.
/// - Its size is Véda's: the app's mark on the left (about a third of the
///   width), then a message box 112 high with a 3px track beneath it,
///   no card behind it, an icon and a line of text, and a × to dismiss.
/// - New user messages go into this carousel, never into a card of their own
///   (see NOTICES.md). Shows nothing until its messages are worked out, and
/// takes no room at all when none are left to show.
class NoticeCarousel extends StatefulWidget {
  const NoticeCarousel({
    super.key,
    required this.appKey,
    required this.messages,
    required this.leading,
    this.now,
    this.greeting,
    this.backup,
  });

  /// When given, the monthly backup reminder is the first message in the box
  /// while a backup is due: tap it to back up, × to be reminded in two weeks.
  final BackupController? backup;

  /// What sits at the left of the message box: the app's own ring, with its
  /// number for today (see MiniRing).
  final Widget leading;

  /// Which app these messages belong to, so their dismissals stay apart.
  final String appKey;
  final List<NoticeMessage> messages;

  /// The clock; tests pass a fixed one. Null means the real time.
  final DateTime? now;

  /// The greeting that stays when every message has been dismissed, by the
  /// time of day. It has no ×, so it never goes away: the box is never left
  /// empty, as on Véda's own Today. Null leaves just the ring.
  final String Function(DateTime now)? greeting;

  /// The message box is 100 high on a screen 411 dp wide (scaled to the phone:
  /// see ui_scale.dart), with a 3px track under it. On a short screen (under
  /// 700 high) the box is smaller, with smaller text, so the page keeps its
  /// room for the things that matter on it: the centrepiece.
  static const _cardHeight = 100.0;
  static const _compactCardHeight = 76.0;
  static const _trackHeight = 3.0;
  static const _shortScreen = 700.0;

  @override
  State<NoticeCarousel> createState() => _NoticeCarouselState();
}

class _NoticeCarouselState extends State<NoticeCarousel> {
  List<NoticeMessage>? _shown;
  int _page = 0;
  final _controller = PageController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(NoticeCarousel old) {
    super.didUpdateWidget(old);
    if (old.appKey != widget.appKey ||
        old.messages != widget.messages ||
        (old.backup == null) != (widget.backup == null)) {
      _load();
    }
  }

  /// Shows [next], staying on the message the person has swiped to (or, when
  /// that one has gone, on the one that takes its place). Someone who has not
  /// swiped sees whatever comes first now. The track and the page always agree.
  void _show(List<NoticeMessage> next) {
    final now = _shown;
    final id = now != null && _page < now.length ? now[_page].id : null;
    var at = _page == 0 ? 0 : next.indexWhere((m) => m.id == id);
    if (at < 0) at = next.isEmpty ? 0 : _page.clamp(0, next.length - 1);
    setState(() {
      _shown = next;
      _page = at;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      if (_controller.page?.round() != _page) _controller.jumpToPage(_page);
    });
  }

  int _loads = 0;

  Future<void> _load() async {
    final mine = ++_loads;
    final shown = await visibleNotices(
      widget.appKey,
      widget.messages,
      now: widget.now ?? DateTime.now(),
    );
    var due = false;
    try {
      due = await widget.backup?.reminderDue() ?? false;
    } catch (_) {}
    if (!mounted || mine != _loads) return;
    _show([if (due) _backupNotice, ...shown]);
  }

  /// The monthly backup reminder, as a message of the box rather than a card.
  NoticeMessage get _backupNotice => NoticeMessage(
    'backup',
    PhosphorIconsThin.archive,
    'Time for a backup? Tap here to make one. Your data is kept only on this '
        'phone.',
    onTap: (context) async {
      final done = await widget.backup!.backUp(context);
      if (done && mounted) _removeShown('backup');
    },
  );

  void _removeShown(String id) => _show([
    for (final s in _shown ?? const <NoticeMessage>[])
      if (s.id != id) s,
  ]);

  Future<void> _dismiss(NoticeMessage m) async {
    if (m.id == 'backup') {
      // not for good: the reminder comes back in two weeks
      await widget.backup?.snooze();
      if (mounted) _removeShown('backup');
      return;
    }
    await dismissNotice(widget.appKey, m);
    if (mounted) _removeShown(m.id);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shown = _shown;
    // Nothing until the first answer. Once every message is closed the ring
    // stays, on its own: it is the app's number for today, not part of a
    // message.
    if (shown == null) return const SizedBox.shrink();
    final greet = widget.greeting;
    final ring = miniRingSizeOf(context);
    final scale = uiScaleOf(context);
    if (shown.isEmpty && greet == null) {
      return Center(
        child: SizedBox.square(dimension: ring, child: widget.leading),
      );
    }
    // With nothing left to show, the greeting is the one message.
    final isGreeting = shown.isEmpty;
    final msgs = isGreeting
        ? [
            NoticeMessage(
              'greeting',
              PhosphorIconsThin.sparkle,
              greet!(widget.now ?? DateTime.now()),
            ),
          ]
        : shown;
    final showTrack = msgs.length > 1;
    final compact =
        MediaQuery.sizeOf(context).height < NoticeCarousel._shortScreen;
    // Véda's own layout: the ring at the left edge, a 20 gap, and the message
    // box in the rest of the row, both centred on the same line.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox.square(dimension: ring, child: widget.leading),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            children: [
              SizedBox(
                height:
                    scale *
                    (compact
                        ? NoticeCarousel._compactCardHeight
                        : NoticeCarousel._cardHeight),
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    for (final m in msgs)
                      _card(colors, m, compact, dismissible: !isGreeting),
                  ],
                ),
              ),
              if (showTrack) ...[
                const SizedBox(height: 8),
                _track(colors, msgs.length),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _card(
    AppColors colors,
    NoticeMessage m,
    bool compact, {
    bool dismissible = true,
  }) => Container(
    // no side inset: the icon lines up with the title and the date above it,
    // and the × with the right edge
    padding: EdgeInsets.symmetric(vertical: compact ? 4 : 7),
    alignment: Alignment.centerLeft,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(m.icon, size: 14, color: colors.accentText),
        const SizedBox(width: 7),
        Expanded(
          child: GestureDetector(
            key: Key('notice-${m.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: m.onTap == null ? null : () => m.onTap!(context),
            child: ScrollMessage(
              key: ValueKey(m.id),
              child: Text(
                m.text,
                style: TextStyle(
                  fontSize: compact ? 10.5 : 11.5,
                  color: colors.textSecondary,
                  height: compact ? 1.3 : 1.4,
                ),
              ),
            ),
          ),
        ),
        if (dismissible) ...[
          const SizedBox(width: 5),
          GestureDetector(
            onTap: () => _dismiss(m),
            child: Icon(PhosphorIconsThin.x, size: 14, color: colors.textMuted),
          ),
        ],
      ],
    ),
  );

  // One continuous track, not a dot per message, so it never gets busier.
  Widget _track(AppColors colors, int total) => LayoutBuilder(
    builder: (context, constraints) {
      final segmentWidth = constraints.maxWidth * (1 / total).clamp(0.12, 1.0);
      final maxLeft = constraints.maxWidth - segmentWidth;
      final left = maxLeft * (_page / (total - 1));
      return Stack(
        children: [
          Container(
            height: NoticeCarousel._trackHeight,
            decoration: BoxDecoration(
              color: colors.divider,
              borderRadius: BorderRadius.circular(NoticeCarousel._trackHeight),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
            left: left,
            child: Container(
              width: segmentWidth,
              height: NoticeCarousel._trackHeight,
              decoration: BoxDecoration(
                color: colors.accent,
                borderRadius: BorderRadius.circular(
                  NoticeCarousel._trackHeight,
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
