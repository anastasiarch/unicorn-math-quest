import 'package:flutter/material.dart';

import 'progress.dart';
import 'screens/home.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(UnicornMathQuest(progress: await Progress.load()));
}

class UnicornMathQuest extends StatelessWidget {
  const UnicornMathQuest({super.key, required this.progress});
  final Progress progress;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unicorn Math Quest',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      builder: (context, child) => ProgressScope(progress: progress, child: child!),
      home: const HomeScreen(),
    );
  }
}
