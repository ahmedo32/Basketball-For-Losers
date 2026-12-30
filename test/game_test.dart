import 'dart:math';

import 'package:basketball_for_losers/models/player_model.dart';
import 'package:basketball_for_losers/pages/match_page.dart';
import 'package:basketball_for_losers/services/event_service.dart';
import 'package:basketball_for_losers/services/match_moment_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Player newPlayer() => Player(
      name: 'Test',
      position: 'PG',
      background: 'Prison Transfer',
      stats: {
        for (final stat in [
          'Defense',
          'Shooting',
          'Rebounding',
          'Inside Scoring',
          'Game Sense',
          'Discipline',
          'Charisma',
        ])
          stat: 5
      },
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('final possession moment follows the score', () async {
    Future<String?> idFor(int quarter, int diff) async =>
        (await MatchMomentService.pick(quarter, diff, Random(1)))?['id'];

    expect(await idFor(4, -3), 'final_down');
    expect(await idFor(4, 0), 'final_tied');
    expect(await idFor(4, 2), 'final_up');
    expect(await idFor(4, -10), isNull);
    expect(await idFor(4, 10), isNull);
  });

  test('locker room drama only follows a loss', () async {
    final player = newPlayer()..currentWeek = 4;

    player.lastResult = 'win';
    expect(await EventService.getRandomEventForPlayer(player), isNull);

    player.lastResult = 'loss';
    final event = await EventService.getRandomEventForPlayer(player);
    expect(event?.id, 'locker_room_conflict');
  });

  test('a new player can gain a teammate relationship', () async {
    final events = await EventService.loadEvents();
    final choice = events
        .expand((e) => e.choices)
        .firstWhere((c) => c.relationshipEffects?['teammate_1'] != null);
    final player = newPlayer();

    EventService.applyEventChoice(player, choice, true);

    expect(player.relationships['teammate_1'], 1);
  });

  testWidgets('finishing a match advances and saves the week', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(() => MatchMomentService.pick(4, 0, Random()));
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final player = newPlayer();

    await tester.pumpWidget(MaterialApp(home: MatchPage(player: player)));
    await tester.tap(find.text('Start Game'));
    await tester.pump();

    for (var step = 0; step < 12 && find.text('Game Over!').evaluate().isEmpty; step++) {
      final simulate = find.textContaining('Simulate Quarter');
      if (simulate.evaluate().isNotEmpty) {
        await tester.tap(simulate);
        await tester.pump(const Duration(milliseconds: 900));
      } else {
        await tester.tap(find.byType(ElevatedButton).first);
      }
      await tester.pumpAndSettle();
    }

    expect(find.text('Game Over!'), findsOneWidget);
    expect(player.currentWeek, 2);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('saved_player'), contains('"currentWeek":2'));
  });
}
