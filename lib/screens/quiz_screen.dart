import 'package:flutter/material.dart';

import '../generators.dart';
import '../progress.dart';
import '../theme.dart';
import '../topics.dart';
import '../ui.dart';
import 'home.dart';
import 'lesson_screen.dart';
import 'shell.dart';
import 'topics_screen.dart';

const _timeLimit = Duration(seconds: 25);

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.topic});
  final Topic topic;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with SingleTickerProviderStateMixin {
  late final List<Question> questions = List.generate(kRounds, (_) => widget.topic.generate());
  late final AnimationController _timer = AnimationController(vsync: this, duration: _timeLimit)..addStatusListener(_onTimer);
  int index = 0;
  int score = 0;
  bool answered = false;
  int? chosen;
  int shake = 0;
  int party = 0;
  String message = '';
  bool finished = false;
  String? unlocked;

  Question get q => questions[index];

  @override
  void initState() {
    super.initState();
    _timer.forward();
  }

  @override
  void dispose() {
    _timer.dispose();
    super.dispose();
  }

  void _onTimer(AnimationStatus s) {
    if (s != AnimationStatus.completed || answered) return;
    final progress = ProgressScope.of(context);
    progress.recordAnswer(widget.topic.id, false);
    setState(() {
      answered = true;
      message = "Time's up! ${q.explain}";
    });
    progress.say(message);
  }

  void _answer(int i) {
    if (answered) return;
    _timer.stop();
    final progress = ProgressScope.of(context);
    final ok = q.options[i] == q.answer;
    progress.recordAnswer(widget.topic.id, ok);
    setState(() {
      answered = true;
      chosen = i;
      if (ok) {
        score++;
        party++;
        message = pick(kPraise);
      } else {
        shake++;
        message = 'Not quite. ${q.explain}';
      }
    });
    progress.say(message);
  }

  void _next() {
    if (index + 1 >= kRounds) {
      setState(() {
        finished = true;
        unlocked = ProgressScope.of(context).finishGame(score);
      });
      return;
    }
    setState(() {
      index++;
      answered = false;
      chosen = null;
      message = '';
    });
    _timer.forward(from: 0);
    ProgressScope.of(context).say(q.prompt);
  }

  OptionState _stateFor(int i) {
    if (!answered) return OptionState.idle;
    if (q.options[i] == q.answer) return OptionState.correct;
    return i == chosen ? OptionState.wrong : OptionState.idle;
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.topic;
    if (finished) return PageShell(child: _results(context));
    return PageShell(
      child: PartyStack(
        trigger: party,
        child: SoftCard(
          child: Column(
            children: [
              Wrap(spacing: 8, children: [
                Chip(label: Text('${t.emoji} ${t.name}')),
                Chip(label: Text('${index + 1} / $kRounds')),
                Chip(label: Text('⭐ $score')),
              ]),
              AnimatedBuilder(
                animation: _timer,
                builder: (_, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: 1 - _timer.value, minHeight: 12, color: _timer.value > .75 ? Colors.redAccent : kPink, backgroundColor: kLavender),
                ),
              ),
              const SizedBox(height: 16),
              if (q.visual != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: q.visual!),
              Text(q.prompt, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 16),
              OptionGrid(children: [
                for (var i = 0; i < q.options.length; i++)
                  AnswerButton(label: q.options[i], state: _stateFor(i), shakeTrigger: chosen == i ? shake : 0, onTap: answered ? null : () => _answer(i)),
              ]),
              Lead(message, big: true),
              Wrap(spacing: 10, children: [
                OutlinedButton(onPressed: () => navigate(context, const TopicsScreen()), child: const Text('Quit')),
                if (answered) FilledButton(onPressed: _next, child: Text(index + 1 < kRounds ? 'Next ➜' : 'See my results')),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _results(BuildContext context) {
    final good = score >= kUnlockMinScore;
    final headline = score == kRounds ? 'Perfect score!' : good ? 'Great job, hunter!' : 'Keep practicing!';
    return PartyStack(
      trigger: good ? 1 : 0,
      child: SoftCard(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              Text(good ? '🦄' : '🌱', style: const TextStyle(fontSize: 80)),
              Text(headline, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
              Lead('You got $score of $kRounds right in ${widget.topic.name}.'),
              Text('⭐' * score, style: const TextStyle(fontSize: 28)),
              if (unlocked != null) Lead('New unicorn unlocked: $unlocked!', big: true),
              if (!good) const Lead('Try the lessons again. Playing with them makes the quiz easier!'),
              const SizedBox(height: 10),
              Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
                FilledButton(onPressed: () => navigate(context, QuizScreen(topic: widget.topic)), child: const Text('Play again')),
                OutlinedButton(onPressed: () => navigate(context, LessonScreen(topic: widget.topic)), child: const Text('Review lessons')),
                OutlinedButton(onPressed: () => navigate(context, const TopicsScreen()), child: const Text('Other missions')),
                TextButton(onPressed: () => navigate(context, const HomeScreen()), child: const Text('Home')),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
