import 'package:flutter/material.dart';

import '../ui.dart';
import '../visuals.dart';

int _newCount() {
  while (true) {
    final c = rand(12, 40);
    if (c % 10 != 5) return c;
  }
}

/// Group dots into bundles of 5 to count quickly.
class EstimateGroupsLesson extends StatefulWidget {
  const EstimateGroupsLesson({super.key});

  @override
  State<EstimateGroupsLesson> createState() => _EstimateGroupsLessonState();
}

class _EstimateGroupsLessonState extends State<EstimateGroupsLesson> {
  int count = _newCount();
  bool grouped = false;
  int picture = 0;

  @override
  Widget build(BuildContext context) {
    final groups = count ~/ 5;
    return Column(
      children: [
        const Lead("Counting every dot is slow. Let's count in groups of 5 instead!"),
        DotCloud(key: ValueKey(picture), count: count, grouped: grouped),
        Lead(
          grouped
              ? '$groups groups of 5 = ${groups * 5}, and ${count - groups * 5} left over. So there are about ${(count / 5).round() * 5}.'
              : 'How many do you think? Tap the button to check.',
          big: true,
        ),
        Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
          FilledButton(onPressed: () => setState(() => grouped = !grouped), child: Text(grouped ? 'Hide groups' : 'Show groups of 5')),
          OutlinedButton(onPressed: () => setState(() { count = _newCount(); grouped = false; picture++; }), child: const Text('New picture')),
        ]),
      ],
    );
  }
}

/// Guess to the nearest 10; wrong guesses reveal the groups as a hint.
class EstimateGuessLesson extends StatefulWidget {
  const EstimateGuessLesson({super.key});

  @override
  State<EstimateGuessLesson> createState() => _EstimateGuessLessonState();
}

class _EstimateGuessLessonState extends State<EstimateGuessLesson> {
  late int count;
  late int answer;
  late List<int> options;
  int picture = 0;
  bool revealed = false;
  bool solved = false;
  int? chosen;
  int shake = 0;
  int party = 0;
  String msg = '';

  @override
  void initState() {
    super.initState();
    _newPicture();
  }

  void _newPicture() {
    count = _newCount();
    answer = (count / 10).round() * 10;
    options = shuffled({answer, answer + 10, answer + 20, answer - 10 > 0 ? answer - 10 : answer + 30});
    revealed = solved = false;
    chosen = null;
    msg = '';
    picture++;
  }

  void _guess(int v) {
    if (solved) return;
    setState(() {
      chosen = v;
      revealed = true;
      if (v == answer) {
        solved = true;
        party++;
        msg = 'Yes! About $answer. The groups of 5 make it easy.';
      } else {
        shake++;
        msg = 'Not quite. Look at the coloured groups of 5 and try again!';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PartyStack(
      trigger: party,
      child: Column(
        children: [
          const Lead('About how many dots are there? Guess to the nearest 10.'),
          DotCloud(key: ValueKey(picture), count: count, grouped: revealed),
          const SizedBox(height: 10),
          OptionGrid(children: [
            for (final o in options)
              AnswerButton(
                label: '$o',
                state: chosen != o ? OptionState.idle : (o == answer ? OptionState.correct : OptionState.wrong),
                shakeTrigger: chosen == o ? shake : 0,
                onTap: () => _guess(o),
              ),
          ]),
          Lead(msg, big: true),
          if (solved) FilledButton(onPressed: () => setState(_newPicture), child: const Text('New picture ➜')),
        ],
      ),
    );
  }
}
