// Which Véda apps are out in the stores. A store build names only these (the
// Véda Link list, Today's clock). Debug builds and tests show every app, and so
// do private test builds made with --dart-define=SHOW_UNRELEASED=true.

import 'package:flutter/foundation.dart' show visibleForTesting;

/// Flip on release day: add the app's id here ('learn', 'today', ...).
const kReleasedAppIds = {'skin', 'routine', 'learn', 'today'};

const kShowUnreleased = bool.fromEnvironment(
  'SHOW_UNRELEASED',
  defaultValue: !bool.fromEnvironment('dart.vm.product'),
);

/// A test sets this to false to see what a store build shows.
@visibleForTesting
bool? showUnreleasedOverride;

/// Whether the app with this id may be named to the person.
bool appShown(String id) =>
    (showUnreleasedOverride ?? kShowUnreleased) || kReleasedAppIds.contains(id);

/// What an app gives to the others, as one line: "a, b, and c". Leave out the
/// part that is for an app that is not out yet (see [appShown]).
String sharedParts(List<String> parts) => switch (parts.length) {
  0 => 'nothing yet',
  1 => parts.single,
  2 => '${parts.first}, and ${parts.last}',
  _ => '${parts.sublist(0, parts.length - 1).join(', ')}, and ${parts.last}',
};
