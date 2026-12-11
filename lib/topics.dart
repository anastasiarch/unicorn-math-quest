import 'package:flutter/material.dart';

import 'generators.dart';
import 'lessons/addition.dart';
import 'lessons/comparing.dart';
import 'lessons/estimating.dart';
import 'lessons/place.dart';
import 'lessons/rounding.dart';
import 'lessons/shapes.dart';
import 'lessons/tally.dart';

class Lesson {
  const Lesson(this.title, this.build);
  final String title;
  final Widget Function() build;
}

class Topic {
  const Topic({required this.id, required this.name, required this.emoji, required this.blurb, required this.generate, required this.lessons, required this.steps, required this.example});
  final String id;
  final String name;
  final String emoji;
  final String blurb;
  final Question Function() generate;
  final List<Lesson> lessons;
  final List<String> steps;
  final String example;
}

final topics = <Topic>[
  Topic(
    id: 'place',
    name: 'Place Value',
    emoji: '🔢',
    blurb: 'Hundreds, tens and ones',
    generate: genPlaceValue,
    lessons: [Lesson('Build with blocks', () => const PlaceBlocksLesson()), Lesson('10 more, 10 less', () => const PlaceShiftLesson())],
    steps: const [
      'Every number has three places: hundreds, tens and ones.',
      'Read from the left: the first digit is hundreds, the second is tens, the last is ones.',
      '10 ones make 1 ten. 10 tens make 1 hundred.',
    ],
    example: '352 has 3 hundreds, 5 tens and 2 ones, so 352 = 300 + 50 + 2.',
  ),
  Topic(
    id: 'rounding',
    name: 'Rounding',
    emoji: '🎯',
    blurb: 'Nearest 10 and 100',
    generate: genRounding,
    lessons: [Lesson('The number line', () => const RoundingLineLesson()), Lesson('Up or down?', () => const RoundingGameLesson())],
    steps: const [
      'Find the two tens (or hundreds) the number sits between, like 40 and 50.',
      'Look at the digit that shows the difference: ones for tens, tens for hundreds.',
      '5 or more: round up. Less than 5: round down.',
    ],
    example: '47: the ones digit is 7 (5 or more, so round up) → 50. For 320 to the nearest 100, the tens digit is 2 (round down) → 300.',
  ),
  Topic(
    id: 'estimating',
    name: 'Estimating',
    emoji: '🌈',
    blurb: 'Guess how many dots',
    generate: genEstimating,
    lessons: [Lesson('Groups of 5', () => const EstimateGroupsLesson()), Lesson('Smart guessing', () => const EstimateGuessLesson())],
    steps: const [
      'Do not count every dot one by one at first. Look for groups.',
      'Count in 5s or 10s: 5, 10, 15, 20… and see how far you get.',
      'Choose the number that is closest to your count.',
    ],
    example: 'Counting by 5s: 5, 10, 15, 20, 25 … about 25 dots. Pick the closest answer.',
  ),
  Topic(
    id: 'addition',
    name: 'Column Addition',
    emoji: '🦄',
    blurb: 'Add with regrouping',
    generate: genAddition,
    lessons: [Lesson('Step by step', () => const AdditionStepsLesson()), Lesson('Make a ten', () => const MakeTenLesson())],
    steps: const [
      'Write the numbers under each other: ones under ones, tens under tens.',
      'Add the ones first. If the answer is 10 or more, write the ones digit and carry 1 to the tens.',
      'Then add the tens (and hundreds, if there are any).',
    ],
    example: '47 + 35: 7 + 5 = 12, write 2 and carry 1. Then 4 + 3 + 1 = 8. Answer: 82.',
  ),
  Topic(
    id: 'shapes',
    name: '2D Shapes',
    emoji: '⚔️',
    blurb: 'Sides, corners and names',
    generate: genShapes,
    lessons: [Lesson('Count sides and corners', () => const ShapeCountLesson()), Lesson('Shape detective', () => const ShapeDetectiveLesson())],
    steps: const [
      'Sides are the straight lines around a shape. Corners are where two sides meet.',
      'Count sides and corners by touching each one with your finger.',
      'Triangle 3, square and rectangle 4, pentagon 5, hexagon 6. A circle has no sides and no corners.',
    ],
    example: 'A square has 4 equal sides and 4 right-angle corners. A rectangle also has 4 sides, but two of them are longer.',
  ),
  Topic(
    id: 'comparing',
    name: 'Comparing & Ordering',
    emoji: '⚖️',
    blurb: 'Bigger, smaller, in order',
    generate: genComparing,
    lessons: [Lesson('The crocodile sign', () => const CompareCrocLesson()), Lesson('Put in order', () => const OrderingLesson())],
    steps: const [
      '< means less than (the small point faces the smaller number). > means greater than. = means equal.',
      'Compare the hundreds first. If they match, compare the tens, then the ones.',
      'To put numbers in order, find the smallest first, then the next one, and so on.',
      'A number between two others is bigger than the first and smaller than the second.',
    ],
    example: '582 and 597: both have 5 hundreds, then 8 tens against 9 tens. So 582 < 597.',
  ),
  Topic(
    id: 'tally',
    name: 'Tally Charts',
    emoji: '📊',
    blurb: 'Count with tally marks',
    generate: genTally,
    lessons: [Lesson('Make tally marks', () => const TallyBuildLesson()), Lesson('Read a chart', () => const TallyReadLesson())],
    steps: const [
      'Each mark is one child. Four lines and a slash make a bundle of 5.',
      'Count the bundles of 5 first, then add the single marks.',
      'The most popular fruit has the most marks. "How many more" means subtract.',
    ],
    example: 'Two bundles of 5 and 2 more marks = 5 + 5 + 2 = 12.',
  ),
];
