import 'package:flutter/material.dart';

import '../theme.dart';
import '../ui.dart';

({int lo, int hi, int digit, String where, bool up}) _roundInfo(int n, int p) {
  final lo = n ~/ p * p;
  final digit = p == 10 ? n % 10 : n ~/ 10 % 10;
  return (lo: lo, hi: lo + p, digit: digit, where: p == 10 ? 'ones' : 'tens', up: n != lo && digit >= 5);
}

/// Slide a unicorn along a number line and see which end it is closer to.
class RoundingLineLesson extends StatefulWidget {
  const RoundingLineLesson({super.key});

  @override
  State<RoundingLineLesson> createState() => _RoundingLineLessonState();
}

class _RoundingLineLessonState extends State<RoundingLineLesson> {
  int p = 10;
  int n = 47;
  bool jumped = false;

  @override
  Widget build(BuildContext context) {
    final r = _roundInfo(n, p);
    final frac = jumped ? (r.up ? 1.0 : 0.0) : (n - r.lo) / p;
    final String text;
    if (n == r.lo) {
      text = '$n is already a round number!';
    } else if (r.digit >= 5) {
      text = 'The ${r.where} digit is ${r.digit}: 5 or more, so $n is closer to ${r.hi}. Round UP to ${r.hi}.';
    } else {
      text = 'The ${r.where} digit is ${r.digit}: less than 5, so $n is closer to ${r.lo}. Round DOWN to ${r.lo}.';
    }
    return Column(
      children: [
        const Lead('Slide the unicorn along the number line. Which end is it closer to?'),
        Wrap(spacing: 8, children: [
          ChipButton(label: 'Nearest 10', selected: p == 10, onTap: () => setState(() { p = 10; n = rand(11, 99); jumped = false; })),
          ChipButton(label: 'Nearest 100', selected: p == 100, onTap: () => setState(() { p = 100; n = rand(110, 990); jumped = false; })),
        ]),
        Slider(
          value: n.toDouble(),
          min: 0,
          max: p * 10.0,
          divisions: p * 10,
          label: '$n',
          onChanged: (v) => setState(() { n = v.round(); jumped = false; }),
        ),
        LayoutBuilder(builder: (_, box) {
          const pin = 40.0;
          final w = box.maxWidth - pin;
          return SizedBox(
            height: 80,
            child: Stack(
              children: [
                Positioned(left: pin / 2, right: pin / 2, top: 50, child: Container(height: 10, decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), gradient: const LinearGradient(colors: [kBlue, kPink])))),
                Positioned(left: box.maxWidth / 2 - 2, top: 42, child: Container(width: 4, height: 26, color: kInk)),
                AnimatedPositioned(duration: const Duration(milliseconds: 500), curve: Curves.easeOutBack, left: frac * w, top: 6, child: const Text('🦄', style: TextStyle(fontSize: 34))),
              ],
            ),
          );
        }),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${r.lo}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            Text('halfway: ${r.lo + p ~/ 2}', style: const TextStyle(fontSize: 14)),
            Text('${r.hi}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          ],
        ),
        Lead('$n → $text', big: true),
        FilledButton(onPressed: () => setState(() => jumped = true), child: const Text('Round it! 🦄')),
      ],
    );
  }
}

/// Quick game: choose to round up or down.
class RoundingGameLesson extends StatefulWidget {
  const RoundingGameLesson({super.key});

  @override
  State<RoundingGameLesson> createState() => _RoundingGameLessonState();
}

class _RoundingGameLessonState extends State<RoundingGameLesson> {
  late int p;
  late int n;
  int streak = 0;
  bool solved = false;
  bool? chosenUp;
  int shake = 0;
  String msg = '';
  int party = 0;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    p = pick([10, 100]);
    do {
      n = rand(11, 998);
    } while (n % p == 0);
    solved = false;
    chosenUp = null;
    msg = '';
  }

  void _answer(bool up) {
    if (solved) return;
    final r = _roundInfo(n, p);
    setState(() {
      chosenUp = up;
      if (up == r.up) {
        solved = true;
        streak++;
        party++;
        msg = 'Yes! The ${r.where} digit is ${r.digit}, so round ${r.up ? 'up' : 'down'} to ${r.up ? r.hi : r.lo}.';
      } else {
        streak = 0;
        shake++;
        msg = 'Hmm, not that way. The ${r.where} digit is ${r.digit}. Is that 5 or more?';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = _roundInfo(n, p);
    OptionState stateFor(bool up) => chosenUp != up ? OptionState.idle : (up == r.up ? OptionState.correct : OptionState.wrong);
    return PartyStack(
      trigger: party,
      child: Column(
        children: [
          Lead('Round to the nearest $p. Look at the ${r.where} digit!'),
          BigNumber('$n'),
          const SizedBox(height: 10),
          OptionGrid(children: [
            AnswerButton(label: '⬇ Down to ${r.lo}', state: stateFor(false), shakeTrigger: chosenUp == false ? shake : 0, onTap: () => _answer(false)),
            AnswerButton(label: '⬆ Up to ${r.hi}', state: stateFor(true), shakeTrigger: chosenUp == true ? shake : 0, onTap: () => _answer(true)),
          ]),
          Lead(msg, big: true),
          Text('🔥 Streak: $streak', style: const TextStyle(fontWeight: FontWeight.w800)),
          if (solved) Padding(padding: const EdgeInsets.only(top: 10), child: FilledButton(onPressed: () => setState(_next), child: const Text('Next number ➜'))),
        ],
      ),
    );
  }
}
