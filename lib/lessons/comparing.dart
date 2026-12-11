import 'package:flutter/material.dart';

import '../theme.dart';
import '../ui.dart';

/// Two sliders and a sign that always opens towards the bigger number.
class CompareCrocLesson extends StatefulWidget {
  const CompareCrocLesson({super.key});

  @override
  State<CompareCrocLesson> createState() => _CompareCrocLessonState();
}

class _CompareCrocLessonState extends State<CompareCrocLesson> {
  int a = 347;
  int b = 289;

  Widget _side(int v, ValueChanged<double> onChanged) => Expanded(
        child: Column(
          children: [
            BigNumber('$v'),
            Slider(value: v.toDouble(), min: 100, max: 999, divisions: 899, label: '$v', onChanged: onChanged),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final sign = a < b ? '<' : a > b ? '>' : '=';
    String text;
    if (a == b) {
      text = 'Same hundreds, same tens, same ones: the numbers are equal!';
    } else {
      final da = '$a', db = '$b';
      final i = [0, 1, 2].firstWhere((k) => da[k] != db[k]);
      text = 'Compare from the left. The first different place is ${['hundreds', 'tens', 'ones'][i]}: ${da[i]} vs ${db[i]}. So $a is ${a > b ? 'greater than' : 'less than'} $b.';
    }
    return Column(
      children: [
        const Lead('Slide both numbers. The crocodile always opens its mouth to eat the bigger number! 🐊'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _side(a, (v) => setState(() => a = v.round())),
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 6, right: 6),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (c, anim) => ScaleTransition(scale: CurvedAnimation(parent: anim, curve: Curves.elasticOut), child: c),
                child: Text(sign, key: ValueKey(sign), style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: kPink)),
              ),
            ),
            _side(b, (v) => setState(() => b = v.round())),
          ],
        ),
        Lead(text, big: true),
      ],
    );
  }
}

/// Tap four numbers in order, smallest first (or largest first).
class OrderingLesson extends StatefulWidget {
  const OrderingLesson({super.key});

  @override
  State<OrderingLesson> createState() => _OrderingLessonState();
}

class _OrderingLessonState extends State<OrderingLesson> {
  late List<int> nums;
  late bool asc;
  List<int> picked = [];
  int? wrongCard;
  int shake = 0;
  int party = 0;
  String msg = '';

  @override
  void initState() {
    super.initState();
    _newSet();
  }

  void _newSet() {
    final set = <int>{};
    while (set.length < 4) {
      set.add(rand(100, 999));
    }
    nums = shuffled(set);
    asc = rand(0, 1) == 0;
    picked = [];
    wrongCard = null;
    msg = '';
  }

  List<int> get _sorted => [...nums]..sort((x, y) => asc ? x - y : y - x);

  void _tap(int n) {
    setState(() {
      if (n == _sorted[picked.length]) {
        picked = [...picked, n];
        wrongCard = null;
        if (picked.length == 4) {
          party++;
          msg = 'Perfect order! ${picked.join(', ')} 🎉';
        } else {
          msg = 'Good! Next one?';
        }
      } else {
        wrongCard = n;
        shake++;
        msg = 'Not yet. Which number is the ${asc ? 'smallest' : 'largest'} left? Compare the hundreds first.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final remaining = nums.where((n) => !picked.contains(n)).toList();
    return PartyStack(
      trigger: party,
      child: Column(
        children: [
          Lead('Tap the numbers in order: ${asc ? 'smallest to largest' : 'largest to smallest'}.', big: true),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 4; i++)
                Container(
                  width: 74,
                  height: 56,
                  margin: const EdgeInsets.all(4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: kSoft, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFC4B5FD), width: 2)),
                  child: i < picked.length ? PopIn(child: Text('${picked[i]}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kPurple))) : Text('${i + 1}', style: const TextStyle(color: kLavender, fontSize: 24, fontWeight: FontWeight.w900)),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
            for (final n in remaining)
              SizedBox(
                width: 110,
                child: AnswerButton(label: '$n', state: wrongCard == n ? OptionState.wrong : OptionState.idle, shakeTrigger: wrongCard == n ? shake : 0, onTap: () => _tap(n)),
              ),
          ]),
          Lead(msg, big: true),
          if (picked.length == 4) FilledButton(onPressed: () => setState(_newSet), child: const Text('New numbers ➜')),
        ],
      ),
    );
  }
}
