// The four who are drawn side-on can look straight out, and nobody else changes.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:veda_ui/src/forest_animals.dart';
import 'package:veda_ui/src/forest_bodies.dart';

Future<List<int>> _drawn(
  ForestAnimal animal,
  ForestPose pose, {
  bool baby = false,
}) async {
  final rec = ui.PictureRecorder();
  paintForestFriend(
    Canvas(rec),
    animal,
    const Offset(120, 210),
    60,
    pose: pose,
    baby: baby,
  );
  final image = await rec.endRecording().toImage(240, 240);
  return (await image.toByteData())!.buffer.asUint8List();
}

const _sideOn = [
  ForestAnimal.monal,
  ForestAnimal.crane,
  ForestAnimal.stork,
  ForestAnimal.dolphin,
];

void main() {
  const front = ForestPose(front: true);

  testWidgets('they turn to the front, and back again', (tester) async {
    await tester.runAsync(() async {
      for (final a in _sideOn) {
        final side = await _drawn(a, ForestPose.stand);
        final young = await _drawn(a, ForestPose.stand, baby: true);
        expect(await _drawn(a, front), isNot(side), reason: '$a');
        expect(await _drawn(a, front, baby: true), isNot(young), reason: '$a');
        expect(await _drawn(a, ForestPose.stand), side, reason: '$a');
        expect(await _drawn(a, ForestPose.stand, baby: true), young);
      }
    });
  });

  testWidgets('the long-necked birds and Thalassa walk side-on', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final a in _sideOn.skip(1)) {
        expect(
          await _drawn(a, const ForestPose(front: true, gait: 0.2)),
          await _drawn(a, const ForestPose(gait: 0.2)),
          reason: '$a',
        );
      }
    });
  });

  testWidgets('the other friends take no notice', (tester) async {
    await tester.runAsync(() async {
      for (final a in ForestAnimal.values.where(hasForestBody)) {
        if (_sideOn.contains(a)) continue;
        expect(
          await _drawn(a, front),
          await _drawn(a, ForestPose.stand),
          reason: '$a',
        );
      }
    });
  });

  test('the face is over the feet from the front', () {
    for (final a in _sideOn) {
      Offset head(ForestPose p) => forestHeadAt(Offset.zero, 1, p, animal: a);
      expect(head(front).dx, 0, reason: '$a');
      if (a == ForestAnimal.dolphin) continue; // hers is over her tail anyway
      expect(head(ForestPose.stand).dx, isNot(0), reason: '$a');
    }
  });
}
