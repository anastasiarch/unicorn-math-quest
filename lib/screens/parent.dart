import 'package:flutter/material.dart';

import '../progress.dart';
import '../topics.dart';
import '../ui.dart';
import 'shell.dart';

class ParentScreen extends StatelessWidget {
  const ParentScreen({super.key});

  String _status(List<int>? s) {
    if (s == null || s[1] == 0) return 'Not tried yet';
    final pct = 100 * s[0] / s[1];
    if (s[1] < 5) return 'Keep going';
    if (pct >= 80) return 'Strong';
    if (pct >= 60) return 'Getting there';
    return 'Needs practice';
  }

  @override
  Widget build(BuildContext context) {
    final p = ProgressScope.of(context);
    return PageShell(
      child: SoftCard(
        child: Column(
          children: [
            const Text('Parent corner', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            Lead('Stars: ${p.stars} · Missions: ${p.games} · Unicorns: ${p.unicorns.length}/${kUnicorns.length}'),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [DataColumn(label: Text('Topic')), DataColumn(label: Text('Accuracy')), DataColumn(label: Text('Correct')), DataColumn(label: Text('Status'))],
                rows: [
                  for (final t in topics)
                    DataRow(cells: [
                      DataCell(Text('${t.emoji} ${t.name}')),
                      DataCell(Text(p.stats[t.id] == null || p.stats[t.id]![1] == 0 ? '–' : '${(100 * p.stats[t.id]![0] / p.stats[t.id]![1]).round()}%')),
                      DataCell(Text('${p.stats[t.id]?[0] ?? 0}/${p.stats[t.id]?[1] ?? 0}')),
                      DataCell(Text(_status(p.stats[t.id]))),
                    ]),
                ],
              ),
            ),
            const Lead('Topics marked "Needs practice" are good to revisit together.'),
            OutlinedButton(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('Reset progress?'),
                    content: const Text('This removes all stars and unicorns.'),
                    actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Reset'))],
                  ),
                );
                if (ok == true) p.reset();
              },
              child: const Text('Reset progress'),
            ),
          ],
        ),
      ),
    );
  }
}
