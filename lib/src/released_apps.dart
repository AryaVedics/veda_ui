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
