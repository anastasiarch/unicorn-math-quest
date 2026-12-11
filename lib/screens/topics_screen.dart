import 'package:flutter/material.dart';

import '../progress.dart';
import '../theme.dart';
import '../topics.dart';
import '../ui.dart';
import 'lesson_screen.dart';
import 'shell.dart';

class TopicsScreen extends StatelessWidget {
  const TopicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = ProgressScope.of(context);
    return PageShell(
      child: SoftCard(
        child: Column(
          children: [
            const Text('Choose a mission', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            const Lead('Each mission has fun lessons first, then a $kRounds-question quiz. Get $kUnlockMinScore or more right to unlock a unicorn!'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              children: [
                for (final t in topics)
                  SizedBox(
                    width: 190,
                    child: Material(
                      color: Colors.white,
                      elevation: 3,
                      shadowColor: kLavender,
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => navigate(context, LessonScreen(topic: t)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Text(t.emoji, style: const TextStyle(fontSize: 42)),
                              Text(t.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                              Text(t.blurb, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF6B5A85))),
                              const SizedBox(height: 8),
                              Chip(label: Text(_label(p.stats[t.id]))),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _label(List<int>? s) => s == null || s[1] == 0 ? 'New' : '${(100 * s[0] / s[1]).round()}%';
}
