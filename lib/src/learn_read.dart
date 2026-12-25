// Copy of Véda's template (flutter_app/lib/data/learn_read.dart). Keep in step.
//
// Kept only on this phone: nothing is sent anywhere. Only Véda Learn puts it in
// a backup, one the person makes by hand.

import 'package:flutter/foundation.dart';

import 'kept_list.dart';

class LearnRead {
  LearnRead._();

  static final _kept = KeptList('learn_read');

  /// The ids of the notes opened, the last one opened at the end.
  static final ValueNotifier<Set<String>> ids = ValueNotifier(<String>{});

  /// Goes up each time a note is opened, one read before too.
  static final ValueNotifier<int> opened = ValueNotifier(0);

  static bool _loaded = false;

  /// Reads what was kept. Safe to call again.
  static Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final saved = await _kept.load();
      ids.value = {...saved, ...ids.value};
    } catch (_) {
      // none kept, as if new
    }
  }

  /// Notes that this note has been opened. Kept only on this phone.
  static Future<void> mark(String id) async {
    opened.value++;
    if (ids.value.isNotEmpty && ids.value.last == id) return;
    ids.value = {...ids.value.where((other) => other != id), id};
    try {
      await _kept.save(ids.value);
    } catch (_) {
      // kept for this run
    }
  }

  /// Lets every note go, here and on the phone.
  static Future<void> forget() async {
    ids.value = <String>{};
    try {
      await _kept.forget();
    } catch (_) {}
  }

  /// Puts back what a backup held, in its order, in place of what is here.
  static Future<void> restore(Iterable<String> kept) async {
    _loaded = true;
    ids.value = {...kept};
    try {
      await _kept.save(ids.value);
    } catch (_) {
      // kept for this run
    }
  }

  /// For tests: back to nothing saved and not yet loaded.
  @visibleForTesting
  static void reset() {
    _loaded = false;
    ids.value = <String>{};
  }
}
