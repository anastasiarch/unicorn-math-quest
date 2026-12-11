import 'package:flutter/material.dart';

import '../theme.dart';
import '../ui.dart';

class _Counter extends StatelessWidget {
  const _Counter({required this.label, required this.count, required this.block, required this.onPlus, required this.onMinus, required this.flash});
  final String label;
  final int count;
  final Widget block;
  final VoidCallback onPlus;
  final VoidCallback onMinus;
  final bool flash;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: flash ? const Color(0xFFFEF08A) : kSoft, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          SizedBox(
            height: 130,
            child: SingleChildScrollView(
              child: Wrap(spacing: 4, runSpacing: 4, alignment: WrapAlignment.center, children: [for (var i = 0; i < count; i++) PopIn(child: block)]),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.outlined(visualDensity: VisualDensity.compact, onPressed: count > 0 ? onMinus : null, icon: const Icon(Icons.remove), tooltip: 'Remove one'),
              const SizedBox(width: 2),
              IconButton.filled(visualDensity: VisualDensity.compact, onPressed: onPlus, icon: const Icon(Icons.add), tooltip: 'Add one'),
            ],
          ),
        ],
      ),
    );
  }
}

Widget _block(double w, double h, Color fill, Color border) =>
    Container(width: w, height: h, decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(4), border: Border.all(color: border, width: 2)));

/// Build numbers with blocks; 10 ones trade up into a ten, 10 tens into a hundred.
class PlaceBlocksLesson extends StatefulWidget {
  const PlaceBlocksLesson({super.key});

  @override
  State<PlaceBlocksLesson> createState() => _PlaceBlocksLessonState();
}

class _PlaceBlocksLessonState extends State<PlaceBlocksLesson> {
  int h = 0, t = 0, o = 0;
  int target = rand(110, 899);
  String note = '';
  String msg = '';
  String? flash;
  int party = 0;

  int get value => h * 100 + t * 10 + o;

  void _flash(String k) {
    flash = k;
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => flash = null);
    });
  }

  void _plus(String k) {
    setState(() {
      note = '';
      if (k == 'h') {
        if (h < 9) h++;
      } else if (k == 't') {
        t++;
      } else {
        o++;
      }
      if (o == 10) {
        o = 0;
        t++;
        note = '10 ones = 1 ten! The ones got traded for a ten rod.';
        _flash('t');
      }
      if (t == 10) {
        t = 0;
        h = h < 9 ? h + 1 : 9;
        note = '10 tens = 1 hundred! The tens got traded for a hundred square.';
        _flash('h');
      }
    });
  }

  void _minus(String k) {
    setState(() {
      note = '';
      if (k == 'h' && h > 0) h--;
      if (k == 't' && t > 0) t--;
      if (k == 'o' && o > 0) o--;
    });
  }

  void _check() {
    setState(() {
      if (value == target) {
        msg = 'Yes! $target has ${target ~/ 100} hundreds, ${target ~/ 10 % 10} tens and ${target % 10} ones.';
        target = rand(110, 899);
        party++;
      } else {
        msg = 'Not yet. You have $value. Look at each digit of $target: hundreds, tens, ones.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PartyStack(
      trigger: party,
      child: Column(
        children: [
          const Lead('Tap + to add blocks and build a number. Watch what happens when you reach 10!'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Counter(label: 'Hundreds', count: h, block: _block(34, 34, const Color(0xFFC4B5FD), kPurple), onPlus: () => _plus('h'), onMinus: () => _minus('h'), flash: flash == 'h')),
              const SizedBox(width: 8),
              Expanded(child: _Counter(label: 'Tens', count: t, block: _block(10, 40, const Color(0xFFF9A8D4), kPink), onPlus: () => _plus('t'), onMinus: () => _minus('t'), flash: flash == 't')),
              const SizedBox(width: 8),
              Expanded(child: _Counter(label: 'Ones', count: o, block: _block(14, 14, const Color(0xFF86EFAC), const Color(0xFF16A34A)), onPlus: () => _plus('o'), onMinus: () => _minus('o'), flash: false)),
            ],
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
            child: Text('$value = ${h * 100} + ${t * 10} + $o', key: ValueKey(value), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
          ),
          SizedBox(height: 28, child: Text(note, textAlign: TextAlign.center, style: const TextStyle(color: kPurple, fontWeight: FontWeight.w800))),
          SoftCard(
            color: kSoft,
            child: Column(
              children: [
                Lead('Challenge: build $target', big: true),
                FilledButton(onPressed: _check, child: const Text('Check')),
                if (msg.isNotEmpty) Lead(msg),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// +10 / -10 / +100 buttons that flip the digits that change.
class PlaceShiftLesson extends StatefulWidget {
  const PlaceShiftLesson({super.key});

  @override
  State<PlaceShiftLesson> createState() => _PlaceShiftLessonState();
}

class _PlaceShiftLessonState extends State<PlaceShiftLesson> {
  int n = rand(300, 700);
  late int goal = _newGoal();
  String text = 'Press a button. The digits that change will flip!';
  int party = 0;

  int _newGoal() {
    while (true) {
      final g = n + 10 * rand(-3, 3) + 100 * rand(-1, 1);
      if (g != n && g >= 100 && g <= 999) return g;
    }
  }

  void _step(int d) {
    final next = n + d;
    if (next < 100 || next > 999) {
      setState(() => text = 'Stay between 100 and 999!');
      return;
    }
    final prev = '$n';
    final now = '$next';
    const names = ['hundreds', 'tens', 'ones'];
    final changed = [for (var i = 0; i < 3; i++) if (prev[i] != now[i]) names[i]];
    setState(() {
      n = next;
      text = '${d > 0 ? '+' : '−'}${d.abs()}: $prev → $now. The ${changed.join(' and ')} ${changed.length > 1 ? 'digits changed (a trade happened!)' : 'digit changed.'}';
      if (n == goal) {
        party++;
        text = 'You made $goal! 🎉';
        goal = _newGoal();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final digits = '$n'.split('');
    const labels = ['Hundreds', 'Tens', 'Ones'];
    return PartyStack(
      trigger: party,
      child: Column(
        children: [
          const Lead('Use the buttons and watch which digit changes!'),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    children: [
                      Text(labels[i], style: const TextStyle(fontWeight: FontWeight.w800)),
                      Container(
                        width: 74,
                        height: 90,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: kSoft, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFC4B5FD), width: 3)),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: RotationTransition(turns: Tween(begin: -.1, end: 0.0).animate(a), child: c)),
                          child: Text(digits[i], key: ValueKey('$i-${digits[i]}'), style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: kPurple)),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final d in [-100, -10, -1, 1, 10, 100]) ChipButton(label: d > 0 ? '+$d' : '−${d.abs()}', onTap: () => _step(d), selected: d.abs() == 10),
            ],
          ),
          Lead(text, big: true),
          SoftCard(color: kSoft, child: Lead('Challenge: turn the number into $goal', big: true)),
        ],
      ),
    );
  }
}
