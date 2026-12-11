import 'package:flutter/material.dart';

const kPink = Color(0xFFFF6EC7);
const kPurple = Color(0xFF7C3AED);
const kBlue = Color(0xFF38BDF8);
const kMint = Color(0xFF34D399);
const kInk = Color(0xFF3B1D5C);
const kLavender = Color(0xFFE9D5FF);
const kSoft = Color(0xFFFDF4FF);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: kPurple, primary: kPurple, secondary: kPink);
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: Colors.transparent,
    textTheme: ThemeData.light().textTheme.apply(bodyColor: kInk, displayColor: kInk, fontFamily: 'Trebuchet MS'),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kPurple,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kPurple,
        side: const BorderSide(color: kPurple, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    ),
  );
}
