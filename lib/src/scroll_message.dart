// The text of a message in the box beside the ring. A short one sits still, as
// it always has; one too long for the box scrolls up and down, and fades out
// at the edge there is more behind, so it is plain that it goes on.
//
// (Véda's own app keeps a copy: flutter_app/lib/widgets/scroll_message.dart.)

import 'package:flutter/material.dart';

class ScrollMessage extends StatefulWidget {
  const ScrollMessage({super.key, required this.child});

  final Widget child;

  @override
  State<ScrollMessage> createState() => _ScrollMessageState();
}

class _ScrollMessageState extends State<ScrollMessage> {
  final _scroll = ScrollController();

  /// The scrolled text keeps its place when the fade comes or goes.
  final _text = GlobalKey();
  bool _above = false, _below = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _look(ScrollMetrics m) {
    final above = m.extentBefore > 1, below = m.extentAfter > 1;
    if (above != _above || below != _below) {
      setState(() {
        _above = above;
        _below = below;
      });
    }
    // the page behind has nothing to do with it
    return true;
  }

  /// Only a message with more to show is faded: the rest are drawn plainly.
  Widget _fade(Widget child) => !_above && !_below
      ? child
      : ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (box) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(_above ? 0x00000000 : 0xFF000000),
              const Color(0xFF000000),
              const Color(0xFF000000),
              Color(_below ? 0x00000000 : 0xFF000000),
            ],
            stops: const [0, 0.22, 0.78, 1],
          ).createShader(box),
          child: child,
        );

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _look(n.metrics),
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) => _look(n.metrics),
          child: _fade(
            SingleChildScrollView(
              key: _text,
              controller: _scroll,
              child: widget.child,
            ),
          ),
        ),
      );
}
