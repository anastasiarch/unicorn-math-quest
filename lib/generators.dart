import 'package:flutter/material.dart';

import 'ui.dart';
import 'visuals.dart';

class Question {
  const Question({required this.prompt, required this.options, required this.answer, required this.explain, this.visual});
  final String prompt;
  final Widget? visual;
  final List<String> options;
  final String answer;
  final String explain;
}

List<int> _nearbyWrongs(int correct, int count, List<int> steps) {
  final wrongs = <int>{};
  var guard = 0;
  while (wrongs.length < count && guard++ < 500) {
    final c = correct + pick<int>([-1, 1]) * pick<int>(steps);
    if (c >= 0 && c != correct) wrongs.add(c);
  }
  return wrongs.toList();
}

List<String> numericChoices(int correct, [List<int> steps = const [1, 2, 3, 5, 10, 20, 100]]) =>
    shuffled([correct, ..._nearbyWrongs(correct, 3, steps)]).map((e) => '$e').toList();

List<String> _digitChoices(int answer) {
  final set = <int>{answer};
  while (set.length < 4) {
    set.add(rand(0, 9));
  }
  return shuffled(set).map((e) => '$e').toList();
}

Widget _big(String text) => BigNumber(text);

Question genPlaceValue() {
  switch (pick(['digit', 'expanded', 'write', 'tenMore'])) {
    case 'digit':
      final n = rand(100, 999);
      final place = pick(['hundreds', 'tens', 'ones']);
      final answer = switch (place) { 'hundreds' => n ~/ 100, 'tens' => n ~/ 10 % 10, _ => n % 10 };
      return Question(
        prompt: 'How many $place are in $n?',
        visual: _big('$n'),
        options: _digitChoices(answer),
        answer: '$answer',
        explain: '$n has ${n ~/ 100} hundreds, ${n ~/ 10 % 10} tens and ${n % 10} ones.',
      );
    case 'expanded':
      final d = shuffled([1, 2, 3, 4, 5, 6, 7, 8, 9]);
      final h = d[0], t = d[1], o = d[2];
      String form(int a, int b, int c) => '${a * 100} + ${b * 10} + $c';
      final answer = form(h, t, o);
      return Question(
        prompt: 'Which is ${h * 100 + t * 10 + o} in expanded form?',
        visual: _big('${h * 100 + t * 10 + o}'),
        options: shuffled([answer, form(h, o, t), form(t, h, o), form(o, t, h)]),
        answer: answer,
        explain: '${h * 100 + t * 10 + o} = $answer.',
      );
    case 'write':
      final d = shuffled([1, 2, 3, 4, 5, 6, 7, 8, 9]);
      final n = d[0] * 100 + d[1] * 10 + d[2];
      return Question(
        prompt: 'Write the number: ${d[0] * 100} + ${d[1] * 10} + ${d[2]}',
        options: numericChoices(n, [1, 10, 100]),
        answer: '$n',
        explain: '${d[0] * 100} + ${d[1] * 10} + ${d[2]} = $n.',
      );
    default:
      final start = rand(100, 980);
      return Question(
        prompt: 'What number is 10 more than $start?',
        visual: _big('$start'),
        options: numericChoices(start + 10, [10, 20, 100]),
        answer: '${start + 10}',
        explain: '$start + 10 = ${start + 10}.',
      );
  }
}

Question genRounding() {
  final place = pick([10, 100]);
  final n = rand(11, 998);
  final answer = (n / place).round() * place;
  final digit = place == 10 ? n % 10 : n ~/ 10 % 10;
  final digitName = place == 10 ? 'ones' : 'tens';
  return Question(
    prompt: 'Round $n to the nearest $place.',
    visual: _big('$n'),
    options: numericChoices(answer, [place, 2 * place]),
    answer: '$answer',
    explain: 'Look at the $digitName digit ($digit). ${digit >= 5 ? '5 or more rounds up' : 'Less than 5 rounds down'} to $answer.',
  );
}

Question genEstimating() {
  var count = rand(12, 40);
  while (count % 10 == 5) {
    count = rand(12, 40);
  }
  final base = (count / 10).round() * 10;
  final opts = <int>{base, base + 10, base + 20, base - 10 > 0 ? base - 10 : base + 30};
  return Question(
    prompt: 'About how many dots are there? Estimate first, then choose.',
    visual: DotCloud(count: count),
    options: shuffled(opts).map((e) => '$e').toList(),
    answer: '$base',
    explain: 'There are $count dots. Counting by 5s or 10s helps you estimate, so about $base.',
  );
}

Question genAddition() {
  final kind = pick(['column', 'column', 'word']);
  if (kind == 'word') {
    final name = pick(['Mia', 'Luna', 'Ava', 'Zoe']);
    final item = pick(['stickers', 'unicorn cards', 'gems']);
    final a = rand(10, 40), b = rand(10, 40);
    return Question(
      prompt: '$name has $a $item. She gets $b more. How many $item does she have altogether?',
      options: numericChoices(a + b, [1, 2, 5, 10]),
      answer: '${a + b}',
      explain: '$a + $b = ${a + b}.',
    );
  }
  final three = rand(0, 1) == 0;
  final a = three ? rand(100, 499) : rand(10, 69);
  final b = three ? rand(100, 499) : rand(10, 49);
  return Question(
    prompt: 'Add the numbers. Line up the ones, tens and hundreds.',
    visual: ColumnSum(a, b),
    options: numericChoices(a + b, [1, 2, 5, 10, 20]),
    answer: '${a + b}',
    explain: '$a + $b = ${a + b}. Add the ones first, then the tens${three ? ', then the hundreds' : ''}.',
  );
}

Question genShapes() {
  final kind = pick(['name', 'sides', 'corners', 'mystery']);
  if (kind == 'mystery') {
    return Question(
      prompt: 'Which shape has 4 equal straight sides and 4 right angles?',
      options: shuffled(['square', ...shuffled(['triangle', 'pentagon', 'hexagon', 'circle']).take(3)]),
      answer: 'square',
      explain: 'A square has 4 equal sides and 4 right angles.',
    );
  }
  final shape = pick(kShapes);
  if (kind == 'name') {
    final others = shuffled(kShapes.map((s) => s.name).where((n) => n != shape.name)).take(3);
    return Question(
      prompt: 'What is this shape called?',
      visual: ShapeView(shape),
      options: shuffled([shape.name, ...others]),
      answer: shape.name,
      explain: 'This is a ${shape.name}.',
    );
  }
  final value = kind == 'sides' ? shape.sides : shape.corners;
  final set = <int>{value};
  while (set.length < 4) {
    set.add(rand(0, 6));
  }
  return Question(
    prompt: kind == 'sides' ? 'How many straight sides does this shape have?' : 'How many corners does this shape have?',
    visual: ShapeView(shape),
    options: shuffled(set).map((e) => '$e').toList(),
    answer: '$value',
    explain: 'A ${shape.name} has $value ${kind == 'sides' ? 'straight sides' : 'corners'}.',
  );
}

Question _genCompare() {
  final a = rand(100, 999);
  final b = rand(0, 3) == 0 ? a : rand(100, 999);
  final sign = a < b ? '<' : a > b ? '>' : '=';
  final word = a < b ? 'less than' : a > b ? 'greater than' : 'equal to';
  return Question(
    prompt: 'Which sign goes in the gap?',
    visual: _big('$a ? $b'),
    options: const ['<', '>', '='],
    answer: sign,
    explain: '$a is $word $b.',
  );
}

Question _genOrdering() {
  final nums = <int>{};
  while (nums.length < 4) {
    nums.add(rand(100, 999));
  }
  final asc = rand(0, 1) == 0;
  final sorted = nums.toList()..sort();
  final right = asc ? sorted : sorted.reversed.toList();
  final answer = right.join(', ');
  final wrongs = [0, 1, 2].map((i) {
    final s = [...right];
    final tmp = s[i];
    s[i] = s[i + 1];
    s[i + 1] = tmp;
    return s.join(', ');
  });
  return Question(
    prompt: 'Order from ${asc ? 'smallest to largest' : 'largest to smallest'}: ${nums.join(', ')}',
    options: shuffled([answer, ...wrongs]),
    answer: answer,
    explain: 'The order is $answer.',
  );
}

Question _genBetween() {
  final lo = rand(100, 900);
  final hi = lo + 20;
  final answer = rand(lo + 1, hi - 1);
  final outside = <int>{};
  while (outside.length < 3) {
    outside.add(rand(0, 1) == 0 ? lo - rand(5, 40) : hi + rand(5, 40));
  }
  return Question(
    prompt: 'Which number is between $lo and $hi?',
    options: shuffled([answer, ...outside]).map((e) => '$e').toList(),
    answer: '$answer',
    explain: '$answer is more than $lo and less than $hi.',
  );
}

Question genComparing() => pick([_genCompare, _genOrdering, _genBetween])();

const kFruits = ['Apple', 'Banana', 'Pear'];

/// Random chart of 15 votes with one clear winner and Apple != Banana.
Map<String, int> randomTallyCounts() {
  while (true) {
    final a = rand(3, 7), b = rand(2, 6), c = 15 - a - b;
    if (c < 1 || a == b) continue;
    final max = [a, b, c].reduce((x, y) => x > y ? x : y);
    if ([a, b, c].where((v) => v == max).length == 1) return {'Apple': a, 'Banana': b, 'Pear': c};
  }
}

Question genTally() {
  final counts = randomTallyCounts();
  final most = kFruits.reduce((x, y) => counts[x]! >= counts[y]! ? x : y);
  final chart = TallyChart(counts);
  switch (pick(['count', 'most', 'total', 'more'])) {
    case 'most':
      return Question(prompt: 'Which fruit is the most popular?', visual: chart, options: shuffled(kFruits), answer: most, explain: '$most has the most, with ${counts[most]} children.');
    case 'total':
      final answer = counts['Apple']! + counts['Pear']!;
      return Question(prompt: 'How many children chose Apple or Pear?', visual: chart, options: numericChoices(answer, [1, 2, 3]), answer: '$answer', explain: '${counts['Apple']} + ${counts['Pear']} = $answer.');
    case 'more':
      final apple = counts['Apple']!, banana = counts['Banana']!;
      final big = apple > banana ? 'Apple' : 'Banana';
      final small = apple > banana ? 'Banana' : 'Apple';
      final answer = counts[big]! - counts[small]!;
      return Question(prompt: 'How many more children chose $big than $small?', visual: chart, options: numericChoices(answer, [1, 2, 3]), answer: '$answer', explain: '${counts[big]} - ${counts[small]} = $answer.');
    default:
      final f = pick(kFruits);
      return Question(prompt: 'How many children chose $f?', visual: chart, options: numericChoices(counts[f]!, [1, 2]), answer: '${counts[f]}', explain: 'Count the $f tally marks: ${counts[f]}.');
  }
}
