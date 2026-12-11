import 'package:flutter/material.dart';

import '../theme.dart';
import '../ui.dart';

class _Cell extends StatelessWidget {
  const _Cell(this.text, {this.hi = false, this.small = false, this.color = kInk});
  final String text;
  final bool hi;
  final bool small;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 64,
      height: small ? 34 : 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: hi ? const Color(0xFFFEF08A) : Colors.transparent, borderRadius: BorderRadius.circular(10)),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (c, a) => ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.elasticOut), child: c),
        child: Text(text, key: ValueKey(text), style: TextStyle(fontSize: small ? 24 : 38, fontWeight: FontWeight.w800, color: color)),
      ),
    );
  }
}

/// Column addition, one step at a time: ones, carry, tens.
class AdditionStepsLesson extends StatefulWidget {
  const AdditionStepsLesson({super.key});

  @override
  State<AdditionStepsLesson> createState() => _AdditionStepsLessonState();
}

class _AdditionStepsLessonState extends State<AdditionStepsLesson> {
  late int o1, o2, t1, t2;
  int step = 0;
  int party = 0;

  @override
  void initState() {
    super.initState();
    _newExample();
  }

  void _newExample() {
    o1 = rand(3, 9);
    o2 = rand(10 - o1, 9);
    t1 = rand(1, 4);
    t2 = rand(1, 4);
    step = 0;
  }

  int get ones => o1 + o2;
  int get tens => t1 + t2 + ones ~/ 10;

  @override
  Widget build(BuildContext context) {
    final texts = [
      'Line the numbers up: ones under ones, tens under tens.',
      'Add the ONES: $o1 + $o2 = $ones. That is more than 9, so write ${ones % 10} and carry 1 ten up.',
      'Add the TENS: $t1 + $t2 + the 1 we carried = $tens.',
      'Done! ${t1 * 10 + o1} + ${t2 * 10 + o2} = ${t1 * 10 + o1 + t2 * 10 + o2}.',
    ];
    return PartyStack(
      trigger: party,
      child: Column(
        children: [
          const Lead('Press Next step and watch how we add in a column.'),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [const SizedBox(width: 40), _Cell(step >= 1 ? '1' : '', small: true, color: kPink), const SizedBox(width: 64)]),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [const SizedBox(width: 40), _Cell('$t1', hi: step == 2), _Cell('$o1', hi: step == 1)]),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [const SizedBox(width: 40, child: Text('+', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800))), _Cell('$t2', hi: step == 2), _Cell('$o2', hi: step == 1)]),
          const Padding(padding: EdgeInsets.symmetric(vertical: 4), child: SizedBox(width: 170, child: Divider(thickness: 3, color: kInk, height: 3))),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [const SizedBox(width: 40), _Cell(step >= 2 ? '$tens' : '', hi: step == 2, color: kPurple), _Cell(step >= 1 ? '${ones % 10}' : '', hi: step == 1, color: kPurple)]),
          Lead(texts[step], big: true),
          FilledButton(
            onPressed: () => setState(() {
              if (step < 3) {
                step++;
                if (step == 3) party++;
              } else {
                _newExample();
              }
            }),
            child: Text(step < 3 ? 'Next step' : 'Try another'),
          ),
        ],
      ),
    );
  }
}

/// Make-a-ten trick: move dots from one group to complete a ten frame.
class MakeTenLesson extends StatefulWidget {
  const MakeTenLesson({super.key});

  @override
  State<MakeTenLesson> createState() => _MakeTenLessonState();
}

class _MakeTenLessonState extends State<MakeTenLesson> {
  late int a, b;
  int step = 0;
  int party = 0;

  @override
  void initState() {
    super.initState();
    _newExample();
  }

  void _newExample() {
    a = rand(6, 9);
    b = rand(11 - a, 9);
    step = 0;
  }

  Widget _dot(Color c) => Container(width: 26, height: 26, margin: const EdgeInsets.all(3), decoration: BoxDecoration(shape: BoxShape.circle, color: c));

  @override
  Widget build(BuildContext context) {
    final need = 10 - a;
    final texts = [
      '$a + $b is a bit tricky. Let us make a ten first!',
      '$a needs $need more to make 10. Take $need from the $b!',
      'Now we have 10 + ${b - need} = ${a + b}. Easy!',
    ];
    final frame = Wrap(
      children: [
        for (var i = 0; i < 10; i++)
          SizedBox(
            width: 32,
            height: 32,
            child: i < a
                ? _dot(const Color(0xFF34D399))
                : (step >= 1 ? PopIn(child: _dot(kPink)) : Container(margin: const EdgeInsets.all(3), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kLavender, width: 3)))),
          ),
      ],
    );
    final rest = Wrap(children: [for (var i = 0; i < (step >= 1 ? b - need : b); i++) _dot(kPink)]);
    return PartyStack(
      trigger: party,
      child: Column(
        children: [
          const Lead('Making a ten first makes adding easier.'),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 20,
            runSpacing: 10,
            children: [
              SizedBox(width: 164, child: frame),
              const Text('+', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
              SizedBox(width: 164, child: AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: KeyedSubtree(key: ValueKey(step >= 1), child: rest))),
            ],
          ),
          Lead(texts[step], big: true),
          FilledButton(
            onPressed: () => setState(() {
              if (step < 2) {
                step++;
                if (step == 2) party++;
              } else {
                _newExample();
              }
            }),
            child: Text(step < 2 ? 'Next step' : 'Try another'),
          ),
        ],
      ),
    );
  }
}
