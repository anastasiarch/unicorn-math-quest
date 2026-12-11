import 'package:flutter_test/flutter_test.dart';
import 'package:unicorn_math_quest/generators.dart';
import 'package:unicorn_math_quest/topics.dart';

void main() {
  test('every generated question has its answer among distinct options', () {
    for (final topic in topics) {
      for (var i = 0; i < 300; i++) {
        final q = topic.generate();
        expect(q.options, contains(q.answer), reason: '${topic.id}: ${q.prompt}');
        expect(q.options.toSet().length, q.options.length, reason: '${topic.id}: duplicate options in ${q.prompt}');
      }
    }
  });

  test('tally charts always have one winner and total 15', () {
    for (var i = 0; i < 300; i++) {
      final c = randomTallyCounts();
      expect(c.values.reduce((a, b) => a + b), 15);
      final max = c.values.reduce((a, b) => a > b ? a : b);
      expect(c.values.where((v) => v == max).length, 1);
    }
  });
}
