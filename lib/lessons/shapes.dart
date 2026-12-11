import 'package:flutter/material.dart';

import '../theme.dart';
import '../ui.dart';
import '../visuals.dart';

/// Tap every corner or side to count it.
class ShapeCountLesson extends StatefulWidget {
  const ShapeCountLesson({super.key});

  @override
  State<ShapeCountLesson> createState() => _ShapeCountLessonState();
}

class _ShapeCountLessonState extends State<ShapeCountLesson> {
  ShapeInfo shape = kShapes[1];
  bool corners = true;
  final Set<int> done = {};
  int party = 0;

  void _tap(int i, int total) {
    setState(() {
      if (done.add(i) && done.length == total) party++;
    });
  }

  @override
  Widget build(BuildContext context) {
    const size = 240.0;
    final v = shapeVertices(shape, size);
    final total = v.length;
    final points = corners ? v : [for (var i = 0; i < total; i++) (v[i] + v[(i + 1) % total]) / 2];
    final word = corners ? 'corners' : 'sides';
    final String msg;
    if (shape.circle) {
      msg = 'A circle is round: 0 sides and 0 corners!';
    } else if (done.length == total) {
      msg = 'All counted! A ${shape.name} has $total $word. 🎉';
    } else {
      msg = 'Tap each ${corners ? 'corner dot' : 'side marker'}. Counted: ${done.length}';
    }
    return PartyStack(
      trigger: party,
      child: Column(
        children: [
          const Lead('Pick a shape, then tap every corner or side to count it.'),
          Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
            for (final s in kShapes) ChipButton(label: s.name, selected: s == shape, onTap: () => setState(() { shape = s; done.clear(); })),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            ChipButton(label: 'Count corners', selected: corners, onTap: () => setState(() { corners = true; done.clear(); })),
            ChipButton(label: 'Count sides', selected: !corners, onTap: () => setState(() { corners = false; done.clear(); })),
          ]),
          const SizedBox(height: 8),
          SizedBox(
            width: size,
            height: size,
            child: Stack(
              children: [
                ShapeView(shape, size: size),
                for (var i = 0; i < points.length; i++)
                  Positioned(
                    left: points[i].dx - 17,
                    top: points[i].dy - 17,
                    child: GestureDetector(
                      onTap: () => _tap(i, total),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.elasticOut,
                        width: done.contains(i) ? 34 : 26,
                        height: done.contains(i) ? 34 : 26,
                        margin: EdgeInsets.all(done.contains(i) ? 0 : 4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: corners ? BoxShape.circle : BoxShape.rectangle,
                          borderRadius: corners ? null : BorderRadius.circular(8),
                          color: done.contains(i) ? kMint : Colors.white,
                          border: Border.all(color: kPink, width: 3),
                        ),
                        child: done.contains(i) ? Text('${done.toList().indexOf(i) + 1}', style: const TextStyle(fontWeight: FontWeight.w900)) : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Lead(msg, big: true),
        ],
      ),
    );
  }
}

const _clues = {
  'triangle': ['I have 3 sides.', 'I have 3 corners.', 'A slice of pizza looks like me.'],
  'square': ['I have 4 sides.', 'All my sides are the same length.', 'I have 4 right-angle corners.'],
  'rectangle': ['I have 4 sides.', 'My opposite sides are the same length.', 'A door looks like me.'],
  'pentagon': ['I have more sides than a square.', 'I have 5 corners.', 'I have exactly 5 sides.'],
  'hexagon': ['I have more than 5 sides.', 'I have 6 corners.', 'A honeycomb cell looks like me.'],
  'circle': ['I have no corners.', 'I have no straight sides.', 'A wheel looks like me.'],
};

/// Clues appear one by one; pick the mystery shape.
class ShapeDetectiveLesson extends StatefulWidget {
  const ShapeDetectiveLesson({super.key});

  @override
  State<ShapeDetectiveLesson> createState() => _ShapeDetectiveLessonState();
}

class _ShapeDetectiveLessonState extends State<ShapeDetectiveLesson> {
  late ShapeInfo mystery;
  int shown = 1;
  bool solved = false;
  String? chosen;
  int shake = 0;
  int party = 0;
  String msg = '';

  @override
  void initState() {
    super.initState();
    _newCase();
  }

  void _newCase() {
    mystery = pick(kShapes);
    shown = 1;
    solved = false;
    chosen = null;
    msg = '';
  }

  void _guess(ShapeInfo s) {
    if (solved) return;
    setState(() {
      chosen = s.name;
      if (s == mystery) {
        solved = true;
        party++;
        msg = 'Case solved! It is a ${mystery.name}. 🕵️';
      } else {
        shake++;
        msg = 'Not the ${s.name}. Read the clues again, or ask for another clue!';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final clues = _clues[mystery.name]!;
    return PartyStack(
      trigger: party,
      child: Column(
        children: [
          const Lead('I am a mystery shape. Who am I? 🕵️', big: true),
          for (var i = 0; i < shown; i++)
            PopIn(child: Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: SoftCard(color: kSoft, padding: const EdgeInsets.all(12), child: Text('Clue ${i + 1}: ${clues[i]}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))))),
          const SizedBox(height: 8),
          if (solved) PopIn(child: ShapeView(mystery, size: 120)),
          OptionGrid(children: [
            for (final s in kShapes)
              AnswerButton(
                label: s.name,
                state: chosen != s.name ? OptionState.idle : (s == mystery ? OptionState.correct : OptionState.wrong),
                shakeTrigger: chosen == s.name ? shake : 0,
                onTap: () => _guess(s),
              ),
          ]),
          Lead(msg, big: true),
          Wrap(spacing: 10, children: [
            if (!solved && shown < 3) OutlinedButton(onPressed: () => setState(() => shown++), child: const Text('Another clue')),
            if (solved) FilledButton(onPressed: () => setState(_newCase), child: const Text('New case ➜')),
          ]),
        ],
      ),
    );
  }
}
