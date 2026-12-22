// What a person sees when their data could not be read or saved. Every app with
// a JsonStore shows this at the top of Today: without it the app opens empty,
// takes new entries and keeps none of them, and nobody is told.

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'app_colors.dart';
import 'common.dart';
import 'json_store.dart';
import 'restore_inbox.dart' show vedaMessengerKey;

/// Shows nothing while all is well. Listens to [store] itself, so it appears
/// the moment a save fails and goes away when one works again.
class StoreWarning extends StatelessWidget {
  const StoreWarning({super.key, required this.store, required this.what});

  final JsonStore store;

  /// "check-ins", "recipes": fits "Your saved ... could not be read".
  final String what;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      if (!store.loadFailed && !store.saveFailed) {
        return const SizedBox.shrink();
      }
      final colors = context.colors;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: CardBox(
          key: const Key('storeWarning'),
          child: Row(
            children: [
              Icon(
                PhosphorIconsThin.warningCircle,
                size: 22,
                color: colors.accentText,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  store.loadFailed
                      ? 'Your saved $what could not be read, so nothing new is '
                            'being saved. Restore a backup in Profile, or '
                            'contact support before deleting anything.'
                      : 'Your latest changes could not be saved. Check that the '
                            'phone has free storage.',
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// [exportJson]'s text, or null after saying why there is none: the data could
/// not be read, so a file made now would be empty and look like a good one.
String? exportOrSay(String Function() exportJson) {
  try {
    return exportJson();
  } on DataUnreadable catch (e) {
    vedaMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(e.message)),
    );
    return null;
  }
}
