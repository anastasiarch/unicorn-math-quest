import 'package:flutter/material.dart';

import '../theme.dart';
import '../topics.dart';
import '../ui.dart';
import 'quiz_screen.dart';
import 'shell.dart';
import 'topics_screen.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.topic});
  final Topic topic;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final t = widget.topic;
    final lesson = t.lessons[index];
    final last = index == t.lessons.length - 1;
    return PageShell(
      child: SoftCard(
        child: Column(
          children: [
            Text(t.emoji, style: const TextStyle(fontSize: 56)),
            Text(t.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < t.lessons.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == index ? 34 : 14,
                    height: 14,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: i <= index ? kPink : kLavender),
                  ),
              ],
            ),
            Lead('Lesson ${index + 1} of ${t.lessons.length}: ${lesson.title}', big: true),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: kLavender, width: 3)),
              child: AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: KeyedSubtree(key: ValueKey(index), child: lesson.build())),
            ),
            ExpansionTile(
              title: const Text('Remember the steps', style: TextStyle(fontWeight: FontWeight.w800, color: kPurple)),
              children: [
                for (var i = 0; i < t.steps.length; i++) Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text('${i + 1}. ${t.steps[i]}', style: const TextStyle(fontSize: 16, height: 1.4)))),
                const SizedBox(height: 8),
                SoftCard(color: kSoft, padding: const EdgeInsets.all(12), child: Text('Example: ${t.example}', style: const TextStyle(fontSize: 16, height: 1.4))),
                const SizedBox(height: 8),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: () => index == 0 ? navigate(context, const TopicsScreen()) : setState(() => index--),
                  child: Text(index == 0 ? 'Back' : '⬅ Previous lesson'),
                ),
                FilledButton(
                  onPressed: () => last ? navigate(context, QuizScreen(topic: t)) : setState(() => index++),
                  child: Text(last ? "I'm ready! Start the quiz ➜" : 'Next lesson ➜'),
                ),
                if (!last) TextButton(onPressed: () => navigate(context, QuizScreen(topic: t)), child: const Text('Skip to quiz')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
