import 'package:flutter/material.dart';

import '../progress.dart';
import '../theme.dart';
import '../ui.dart';
import 'shell.dart';
import 'topics_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = ProgressScope.of(context);
    return PageShell(
      child: Column(
        children: [
          SoftCard(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  const _Bounce(child: Text('🦄', style: TextStyle(fontSize: 80))),
                  const Text('Welcome, Unicorn Hunter!', textAlign: TextAlign.center, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                  const Lead('Learn each skill with fun games, then take the quiz. Earn stars and unlock unicorns for your Huntrix squad!'),
                  Text('⭐ ${p.stars} stars · ${p.games} missions done', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                  const SizedBox(height: 14),
                  FilledButton(onPressed: () => navigate(context, const TopicsScreen()), style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20)), child: const Text('Start an adventure')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SoftCard(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  Text('Your unicorn collection (${p.unicorns.length}/${kUnicorns.length})', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final u in kUnicorns)
                        Opacity(
                          opacity: p.unicorns.contains(u) ? 1 : .35,
                          child: Container(
                            width: 110,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: kSoft, borderRadius: BorderRadius.circular(18)),
                            child: Column(children: [
                              ColorFiltered(
                                colorFilter: p.unicorns.contains(u) ? const ColorFilter.mode(Colors.transparent, BlendMode.dst) : const ColorFilter.mode(Colors.grey, BlendMode.saturation),
                                child: const Text('🦄', style: TextStyle(fontSize: 38)),
                              ),
                              Text(p.unicorns.contains(u) ? u : '???', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
                            ]),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bounce extends StatefulWidget {
  const _Bounce({required this.child});
  final Widget child;

  @override
  State<_Bounce> createState() => _BounceState();
}

class _BounceState extends State<_Bounce> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);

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
      builder: (_, child) => Transform.translate(offset: Offset(0, -12 * Curves.easeInOut.transform(_c.value)), child: child),
    );
  }
}
