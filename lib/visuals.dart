import 'dart:math';

import 'package:flutter/material.dart';

import 'theme.dart';
import 'ui.dart';

class ShapeInfo {
  const ShapeInfo(this.name, this.sides, {this.rect = false, this.circle = false});
  final String name;
  final int sides;
  final bool rect;
  final bool circle;

  int get corners => circle ? 0 : sides;
}

const kShapes = [
  ShapeInfo('triangle', 3),
  ShapeInfo('square', 4),
  ShapeInfo('rectangle', 4, rect: true),
  ShapeInfo('pentagon', 5),
  ShapeInfo('hexagon', 6),
  ShapeInfo('circle', 0, circle: true),
];

/// Corner points of a shape inside a square of side [size].
List<Offset> shapeVertices(ShapeInfo s, double size) {
  if (s.circle) return const [];
  if (s.rect) {
    return [Offset(.12, .30), Offset(.88, .30), Offset(.88, .70), Offset(.12, .70)].map((o) => o * size).toList();
  }
  return List.generate(s.sides, (i) {
    final a = -pi / 2 + 2 * pi * i / s.sides;
    return Offset(size / 2 + size * .4 * cos(a), size / 2 + size * .4 * sin(a));
  });
}

class _ShapePainter extends CustomPainter {
  _ShapePainter(this.shape);
  final ShapeInfo shape;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = const Color(0xFFF5D0FE);
    final line = Paint()
      ..color = kPurple
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round;
    if (shape.circle) {
      final c = size.center(Offset.zero);
      canvas.drawCircle(c, size.width * .4, fill);
      canvas.drawCircle(c, size.width * .4, line);
      return;
    }
    final path = Path()..addPolygon(shapeVertices(shape, size.width), true);
    canvas.drawPath(path, fill);
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(_ShapePainter old) => old.shape != shape;
}

class ShapeView extends StatelessWidget {
  const ShapeView(this.shape, {super.key, this.size = 180});
  final ShapeInfo shape;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _ShapePainter(shape));
}

/// Dots scattered in a box; with [grouped] they are coloured in bundles of 5.
class DotCloud extends StatelessWidget {
  const DotCloud({super.key, required this.count, this.grouped = false});
  final int count;
  final bool grouped;

  static const _palette = [kPink, kPurple, kBlue, kMint];

  @override
  Widget build(BuildContext context) {
    const w = 290.0;
    const h = 200.0;
    final jitter = Random(count);
    const cols = 8;
    final rows = (count / cols).ceil();
    final full = count ~/ 5 * 5;
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFC4B5FD), width: 2)),
      child: Stack(
        children: [
          for (var i = 0; i < count; i++)
            Positioned(
              left: ((i % cols) + .5) / cols * w - 8 + jitter.nextInt(7) - 3,
              top: ((i ~/ cols) + .5) / rows * h - 8 + jitter.nextInt(7) - 3,
              child: PopIn(
                delayMs: i * 12,
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300 + i * 20),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: grouped && i < full ? _palette[i ~/ 5 % _palette.length] : const Color(0xFFCBD5E1)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ColumnSum extends StatelessWidget {
  const ColumnSum(this.a, this.b, {super.key});
  final int a;
  final int b;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 40, fontWeight: FontWeight.w800, fontFeatures: [FontFeature.tabularFigures()]);
    return IntrinsicWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('$a', style: style),
          Text('+ $b', style: style),
          const Divider(thickness: 3, color: kInk),
        ],
      ),
    );
  }
}

class _TallyPainter extends CustomPainter {
  _TallyPainter(this.count);
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = kInk
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final bars = min(count, 4);
    for (var i = 0; i < bars; i++) {
      final x = 6.0 + i * 11;
      canvas.drawLine(Offset(x, 2), Offset(x, size.height - 2), p);
    }
    if (count == 5) canvas.drawLine(Offset(0, size.height - 6), Offset(size.width, 6), p);
  }

  @override
  bool shouldRepaint(_TallyPainter old) => old.count != count;
}

/// Tally marks for [n], drawn as bundles of five with a diagonal slash.
class TallyMarks extends StatelessWidget {
  const TallyMarks(this.n, {super.key});
  final int n;

  @override
  Widget build(BuildContext context) {
    final groups = [for (var i = 0; i < n ~/ 5; i++) 5, if (n % 5 > 0) n % 5];
    return Wrap(
      spacing: 10,
      children: [
        for (final g in groups) PopIn(child: CustomPaint(size: Size(g == 5 ? 46 : g * 11 + 2, 32), painter: _TallyPainter(g))),
      ],
    );
  }
}

class TallyChart extends StatelessWidget {
  const TallyChart(this.counts, {super.key});
  final Map<String, int> counts;

  static const emojis = {'Apple': '🍎', 'Banana': '🍌', 'Pear': '🍐'};

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Table(
        columnWidths: const {0: FixedColumnWidth(110), 1: FlexColumnWidth(), 2: FixedColumnWidth(36)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        border: const TableBorder(horizontalInside: BorderSide(color: kLavender, width: 2)),
        children: [
          for (final e in counts.entries)
            TableRow(children: [
              Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('${emojis[e.key] ?? ''} ${e.key}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
              Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: TallyMarks(e.value)),
              Text('${e.value}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            ]),
        ],
      ),
    );
  }
}
