import 'dart:math';

import 'package:flutter/material.dart';

import 'theme.dart';

final _rng = Random();

int rand(int min, int max) => min + _rng.nextInt(max - min + 1);
T pick<T>(List<T> items) => items[_rng.nextInt(items.length)];
List<T> shuffled<T>(Iterable<T> items) => items.toList()..shuffle(_rng);

class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE9D5FF), Color(0xFFFDE2F3), Color(0xFFD6F5FF)],
        ),
      ),
      child: child,
    );
  }
}

class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.color = Colors.white, this.padding = const EdgeInsets.all(20)});
  final Widget child;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: kLavender, offset: Offset(0, 6))],
      ),
      child: child,
    );
  }
}

class Lead extends StatelessWidget {
  const Lead(this.text, {super.key, this.big = false, this.center = true});
  final String text;
  final bool big;
  final bool center;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        text,
        textAlign: center ? TextAlign.center : TextAlign.start,
        style: TextStyle(fontSize: big ? 20 : 17, fontWeight: big ? FontWeight.w800 : FontWeight.w500, height: 1.4),
      ),
    );
  }
}

class BigNumber extends StatelessWidget {
  const BigNumber(this.text, {super.key, this.color = kPurple});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: color));
  }
}

class ChipButton extends StatelessWidget {
  const ChipButton({super.key, required this.label, required this.onTap, this.selected = false});
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return selected
        ? FilledButton(onPressed: onTap, style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)), child: Text(label))
        : OutlinedButton(onPressed: onTap, style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)), child: Text(label));
  }
}

/// Wiggles its child whenever [trigger] changes.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.trigger, required this.child});
  final int trigger;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) => Transform.translate(offset: Offset(sin(_c.value * pi * 6) * 9 * (1 - _c.value), 0), child: child),
    );
  }
}

/// Shows a burst of emoji over [child] whenever [trigger] changes.
class PartyStack extends StatefulWidget {
  const PartyStack({super.key, required this.trigger, required this.child});
  final int trigger;
  final Widget child;

  @override
  State<PartyStack> createState() => _PartyStackState();
}

class _PartyStackState extends State<PartyStack> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  static const _emoji = ['🦄', '⭐', '💖', '✨', '🌈'];
  List<Offset> _targets = const [];

  @override
  void didUpdateWidget(PartyStack old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) {
      _targets = List.generate(18, (_) => Offset(rand(-170, 170).toDouble(), rand(-190, -40).toDouble()));
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, _) {
                if (!_c.isAnimating) return const SizedBox.shrink();
                final t = Curves.easeOut.transform(_c.value);
                return Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < _targets.length; i++)
                      Transform.translate(
                        offset: Offset(_targets[i].dx * t, _targets[i].dy * t + 220 * _c.value * _c.value),
                        child: Opacity(
                          opacity: (1 - _c.value * _c.value).clamp(0, 1),
                          child: Text(_emoji[i % _emoji.length], style: const TextStyle(fontSize: 28)),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Scales in when first built, used for blocks and dots that "pop" onto the screen.
class PopIn extends StatelessWidget {
  const PopIn({super.key, required this.child, this.delayMs = 0});
  final Widget child;
  final int delayMs;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + delayMs),
      curve: Interval(delayMs / (350 + delayMs), 1, curve: Curves.elasticOut),
      builder: (_, v, c) => Transform.scale(scale: v, child: c),
      child: child,
    );
  }
}

/// Answer button used by quizzes and guided questions.
enum OptionState { idle, correct, wrong }

class AnswerButton extends StatelessWidget {
  const AnswerButton({super.key, required this.label, required this.onTap, this.state = OptionState.idle, this.shakeTrigger = 0});
  final String label;
  final VoidCallback? onTap;
  final OptionState state;
  final int shakeTrigger;

  @override
  Widget build(BuildContext context) {
    final bg = switch (state) {
      OptionState.correct => const Color(0xFFBBF7D0),
      OptionState.wrong => const Color(0xFFFECACA),
      OptionState.idle => Colors.white,
    };
    final border = switch (state) {
      OptionState.correct => const Color(0xFF16A34A),
      OptionState.wrong => const Color(0xFFDC2626),
      OptionState.idle => kLavender,
    };
    return Shake(
      trigger: shakeTrigger,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20), border: Border.all(color: border, width: 3)),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Center(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800))),
          ),
        ),
      ),
    );
  }
}

class OptionGrid extends StatelessWidget {
  const OptionGrid({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, box) {
      final cols = box.maxWidth > 420 ? 2 : 1;
      final w = (box.maxWidth - (cols - 1) * 12) / cols;
      return Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [for (final c in children) SizedBox(width: w, child: c)]);
    });
  }
}
