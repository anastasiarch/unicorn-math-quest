import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ui.dart';

const kUnicorns = ['Sparkle', 'Moonbeam', 'Rainbow Mane', 'Star Hoof', 'Glitter Tail', 'Cloud Dancer', 'Ruby Horn', 'Ocean Wish'];
const kPraise = ['Magical!', 'Super star!', 'You did it!', 'Unicorn-tastic!', 'Huntrix level: Expert!'];
const kRounds = 5;
const kUnlockMinScore = 3;

class Progress extends ChangeNotifier {
  Progress._(this._prefs);

  static const _key = 'unicornMathQuest.flutter.v1';
  final SharedPreferences _prefs;
  final FlutterTts _tts = FlutterTts();

  int stars = 0;
  int games = 0;
  bool speak = false;
  List<String> unicorns = [];
  Map<String, List<int>> stats = {};

  static Future<Progress> load() async {
    final p = Progress._(await SharedPreferences.getInstance());
    final raw = p._prefs.getString(_key);
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        p.stars = m['stars'] as int? ?? 0;
        p.games = m['games'] as int? ?? 0;
        p.speak = m['speak'] as bool? ?? false;
        p.unicorns = List<String>.from(m['unicorns'] as List? ?? const []);
        p.stats = {for (final e in (m['stats'] as Map? ?? const {}).entries) e.key as String: List<int>.from(e.value as List)};
      } catch (_) {
        // Corrupt saved data: start fresh.
      }
    }
    return p;
  }

  void _save() {
    _prefs.setString(_key, jsonEncode({'stars': stars, 'games': games, 'speak': speak, 'unicorns': unicorns, 'stats': stats}));
    notifyListeners();
  }

  void recordAnswer(String topicId, bool correct) {
    final s = stats[topicId] ?? [0, 0];
    s[1] += 1;
    if (correct) {
      s[0] += 1;
      stars += 1;
    }
    stats[topicId] = s;
    _save();
  }

  /// Returns the newly unlocked unicorn, if any.
  String? finishGame(int score) {
    games += 1;
    String? unlocked;
    if (score >= kUnlockMinScore) {
      final available = kUnicorns.where((u) => !unicorns.contains(u)).toList();
      if (available.isNotEmpty) {
        unlocked = pick<String>(available);
        unicorns.add(unlocked);
      }
    }
    _save();
    return unlocked;
  }

  void toggleSpeak() {
    speak = !speak;
    if (!speak) _tts.stop();
    _save();
  }

  void say(String text) {
    if (!speak) return;
    _tts.setSpeechRate(0.45);
    _tts.speak(text);
  }

  void reset() {
    stars = 0;
    games = 0;
    unicorns = [];
    stats = {};
    _save();
  }
}

class ProgressScope extends InheritedNotifier<Progress> {
  const ProgressScope({super.key, required Progress progress, required super.child}) : super(notifier: progress);

  static Progress of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<ProgressScope>()!.notifier!;
}
