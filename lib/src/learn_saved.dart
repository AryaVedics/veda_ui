// Copy of Véda's template (flutter_app/lib/data/learn_saved.dart). Keep in step.
//
// Kept only on this phone: nothing is sent anywhere. Only Véda Learn puts it in
// a backup, one the person makes by hand.

import 'package:flutter/foundation.dart';

import 'kept_list.dart';

class LearnSaved {
  LearnSaved._();

  static final _kept = KeptList('learn_saved');

  /// The ids of the saved notes. A listener hears when a note is saved or let go.
  static final ValueNotifier<Set<String>> ids = ValueNotifier(<String>{});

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

  /// Saves the note, or lets it go if it was saved.
  static Future<void> toggle(String id) async {
    final next = {...ids.value};
    if (!next.remove(id)) next.add(id);
    ids.value = next;
    try {
      await _kept.save(next);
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
