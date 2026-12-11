import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unicorn_math_quest/topics.dart';

void main() {
  for (final topic in topics) {
    for (final lesson in topic.lessons) {
      for (final width in [360.0, 1000.0]) {
        testWidgets('${topic.id} / ${lesson.title} builds at width $width', (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: lesson.build()))));
          await tester.pump(const Duration(milliseconds: 600));

          // Tap every filled/outlined button and icon button once to exercise the handlers.
          for (final finder in [find.byType(FilledButton), find.byType(OutlinedButton), find.byType(IconButton)]) {
            for (var i = 0; i < finder.evaluate().length; i++) {
              await tester.ensureVisible(finder.at(i));
              await tester.tap(finder.at(i), warnIfMissed: false);
              await tester.pump(const Duration(milliseconds: 600));
            }
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
