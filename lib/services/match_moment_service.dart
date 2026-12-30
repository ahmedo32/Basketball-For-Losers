import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';

class MatchMomentService {
  static List<Map<String, dynamic>>? _moments;

  /// Picks a moment that fits the quarter and score difference (yours minus
  /// theirs), or null if nothing happens.
  static Future<Map<String, dynamic>?> pick(int quarter, int diff, Random random) async {
    _moments ??= List<Map<String, dynamic>>.from(jsonDecode(
        await rootBundle.loadString('assets/match_moments.json'))['moments']);

    final eligible = _moments!
        .where((m) =>
            (m['quarters'] as List).contains(quarter) &&
            diff >= (m['minDiff'] ?? -999) &&
            diff <= (m['maxDiff'] ?? 999))
        .toList();
    if (eligible.isEmpty) return null;

    final moment = eligible[random.nextInt(eligible.length)];
    return random.nextDouble() < (moment['chance'] ?? 1) ? moment : null;
  }
}
