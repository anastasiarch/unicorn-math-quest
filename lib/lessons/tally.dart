import 'package:flutter/material.dart';

import '../generators.dart';
import '../theme.dart';
import '../ui.dart';
import '../visuals.dart';

/// Tap fruit buttons to add tally marks.
class TallyBuildLesson extends StatefulWidget {
  const TallyBuildLesson({super.key});

  @override
  State<TallyBuildLesson> createState() => _TallyBuildLessonState();
}

class _TallyBuildLessonState extends State<TallyBuildLesson> {
  Map<String, int> counts = {'Apple': 0, 'Banana': 0, 'Pear': 0};
  int target = rand(6, 9);
  int party = 0;

  void _add(String f) {
    if (counts[f]! >= 15) return;
    setState(() {
      counts[f] = counts[f]! + 1;
      if (f == 'Apple' && counts[f] == target) party++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = counts['Apple']!;
    final goal = c == target
        ? 'Yes! ${c ~/ 5} bundle of 5 + ${c % 5} = $c. 🎉'
        : c > target
            ? 'Too many! Press Start over and try again.'
            : 'Keep going: $c so far.';
    return PartyStack(
      trigger: party,
      child: Column(
        children: [
          const Lead('Each child votes for a fruit. Tap a fruit to add one tally mark. Every 5th mark crosses the other four!'),
          Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
            for (final f in kFruits) FilledButton(onPressed: () => _add(f), child: Text('${TallyChart.emojis[f]} +1 $f')),
          ]),
          const SizedBox(height: 10),
          TallyChart(counts),
          const SizedBox(height: 10),
          SoftCard(color: kSoft, child: Lead('Challenge: make $target marks for Apple. $goal', big: true)),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: () => setState(() => counts = {'Apple': 0, 'Banana': 0, 'Pear': 0}), child: const Text('Start over')),
        ],
      ),
    );
  }
}

/// Three guided questions about one chart. Wrong answers get a hint and another try.
class TallyReadLesson extends StatefulWidget {
  const TallyReadLesson({super.key});

  @override
  State<TallyReadLesson> createState() => _TallyReadLessonState();
}

class _TallyReadLessonState extends State<TallyReadLesson> {
  late Map<String, int> counts;
  late List<({String prompt, List<String> options, String answer, String hint, String explain})> questions;
  int index = 0;
  bool solved = false;
  bool finished = false;
  String? chosen;
  String msg = '';
  int shake = 0;
  int party = 0;

  @override
  void initState() {
    super.initState();
    _make();
  }

  void _make() {
    counts = randomTallyCounts();
    final f = pick(kFruits);
    final most = kFruits.reduce((x, y) => counts[x]! >= counts[y]! ? x : y);
    final apple = counts['Apple']!, banana = counts['Banana']!;
    final big = apple > banana ? 'Apple' : 'Banana';
    final small = apple > banana ? 'Banana' : 'Apple';
    final diff = counts[big]! - counts[small]!;
    questions = [
      (prompt: 'How many children chose $f?', options: numericChoices(counts[f]!, [1, 2]), answer: '${counts[f]}', hint: 'Count the bundles of 5 first, then add the single marks.', explain: 'Bundles of 5 plus the leftovers: ${counts[f]}.'),
      (prompt: 'Which fruit is the most popular?', options: shuffled(kFruits), answer: most, hint: 'The most popular fruit has the longest row of marks.', explain: '$most has the most marks.'),
      (prompt: 'How many more children chose $big than $small?', options: numericChoices(diff, [1, 2, 3]), answer: '$diff', hint: '"How many more" means subtract: ${counts[big]} − ${counts[small]}.', explain: '${counts[big]} − ${counts[small]} = $diff.'),
    ];
    index = 0;
    solved = false;
    finished = false;
    chosen = null;
    msg = '';
  }

  void _pick(String o) {
    if (solved) return;
    final q = questions[index];
    setState(() {
      chosen = o;
      if (o == q.answer) {
        solved = true;
        msg = 'Yes! ${q.explain}';
        if (index == questions.length - 1) party++;
      } else {
        shake++;
        msg = 'Not quite. Hint: ${q.hint}';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = questions[index];
    return PartyStack(
      trigger: party,
      child: Column(
        children: [
          Lead('Read this chart. Question ${index + 1} of ${questions.length}. You can try again!'),
          TallyChart(counts),
          const SizedBox(height: 10),
          if (finished)
            const Lead('You are a tally chart expert! 🎉', big: true)
          else ...[
            Lead(q.prompt, big: true),
            OptionGrid(children: [
              for (final o in q.options)
                AnswerButton(
                  label: o,
                  state: chosen != o ? OptionState.idle : (o == q.answer ? OptionState.correct : OptionState.wrong),
                  shakeTrigger: chosen == o ? shake : 0,
                  onTap: () => _pick(o),
                ),
            ]),
            Lead(msg, big: true),
          ],
          if (solved && !finished)
            FilledButton(
              onPressed: () => setState(() {
                if (index == questions.length - 1) {
                  finished = true;
                } else {
                  index++;
                  solved = false;
                  chosen = null;
                  msg = '';
                }
              }),
              child: Text(index == questions.length - 1 ? 'Finish' : 'Next question ➜'),
            ),
          if (finished) FilledButton(onPressed: () => setState(_make), child: const Text('New chart ➜')),
        ],
      ),
    );
  }
}
