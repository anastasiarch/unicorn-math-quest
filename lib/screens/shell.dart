import 'package:flutter/material.dart';

import '../progress.dart';
import '../theme.dart';
import '../ui.dart';
import 'home.dart';
import 'parent.dart';
import 'topics_screen.dart';

/// Replace the whole navigation stack with [screen].
void navigate(BuildContext context, Widget screen) {
  Navigator.of(context).pushAndRemoveUntil(
    PageRouteBuilder(
      pageBuilder: (_, _, _) => screen,
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 250),
    ),
    (_) => false,
  );
}

class PageShell extends StatelessWidget {
  const PageShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    return AppBackground(
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(72),
          child: Container(
            decoration: const BoxDecoration(gradient: LinearGradient(colors: [kPurple, kPink])),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SafeArea(
              child: Align(
                alignment: Alignment.centerLeft,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const Text('🦄 Unicorn Math Quest', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                      const SizedBox(width: 16),
                      _NavButton('Home', () => navigate(context, const HomeScreen())),
                      _NavButton('Missions', () => navigate(context, const TopicsScreen())),
                      _NavButton('Parent corner', () => navigate(context, const ParentScreen())),
                      _NavButton(progress.speak ? '🔊 Read aloud: on' : '🔇 Read aloud: off', progress.toggleSpeak),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 860), child: child),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(foregroundColor: Colors.white, backgroundColor: Colors.white24, shape: const StadiumBorder(), textStyle: const TextStyle(fontWeight: FontWeight.w800)),
        child: Text(label),
      ),
    );
  }
}
