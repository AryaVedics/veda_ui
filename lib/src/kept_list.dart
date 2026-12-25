// A short list of words kept on this phone, such as the ids of the notes read.
//
// On Android it is in the phone's preferences. On an iPhone the preferences go
// into iCloud and computer backups and cannot be left out, so there it is a small
// file in the app's support folder, which every Véda app keeps out of backups
// (AppDelegate.swift). A list an older version left in the preferences is moved.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KeptList {
  KeptList(this.key);

  /// The preferences key, and the file's name on an iPhone.
  final String key;

  static bool get _inFile =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> _queue = Future.value();

  /// One thing at a time, in order, so an older list never lands last. (The
  /// preferences see to that by themselves.)
  Future<T> _inTurn<T>(Future<T> Function() job) {
    if (!_inFile) return job();
    final done = _queue.then((_) => job());
    _queue = done.then<void>((_) {}, onError: (Object _) {});
    return done;
  }

  Future<File> get _file async {
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    return File('${dir.path}/$key.json');
  }

  /// What was kept; nothing when there is none.
  Future<List<String>> load() => _inTurn(() async {
    final prefs = await SharedPreferences.getInstance();
    final old = prefs.getStringList(key) ?? const <String>[];
    if (!_inFile) return old;
    final f = await _file;
    var kept = const <String>[];
    try {
      if (await f.exists()) {
        kept = (jsonDecode(await f.readAsString()) as List).cast<String>();
      }
    } catch (_) {
      // damaged: as if none
    }
    if (old.isEmpty) return kept;
    final all = <String>{...old, ...kept}.toList();
    try {
      await _write(f, all);
      await prefs.remove(key);
    } catch (_) {
      // still in the preferences, for the next try
    }
    return all;
  });

  Future<void> save(Iterable<String> items) {
    final list = items.toList();
    return _inTurn(() async {
      if (_inFile) {
        await _write(await _file, list);
      } else {
        await (await SharedPreferences.getInstance()).setStringList(key, list);
      }
    });
  }

  Future<void> forget() => _inTurn(() async {
    await (await SharedPreferences.getInstance()).remove(key);
    if (!_inFile) return;
    final f = await _file;
    if (await f.exists()) await f.delete();
  });

  static Future<void> _write(File f, List<String> items) async {
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(jsonEncode(items), flush: true);
    await tmp.rename(f.path);
  }
}
