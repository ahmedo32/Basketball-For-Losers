import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import '../models/event_model.dart';
import '../models/player_model.dart';

class EventService {
  static List<Event>? _allEvents;
  static final Random _random = Random();

  static Future<List<Event>> loadEvents() async {
    if (_allEvents != null) return _allEvents!;

    try {
      final String jsonString = await rootBundle.loadString('assets/events.json');
      final Map<String, dynamic> jsonData = jsonDecode(jsonString);
      
      _allEvents = (jsonData['events'] as List)
          .map((eventJson) => Event.fromJson(eventJson))
          .toList();
      
      return _allEvents!;
    } catch (e) {
      print('Error loading events: $e');
      return [];
    }
  }

  static Future<Event?> getRandomEventForPlayer(Player player) async {
    final events = await loadEvents();
    
    // Filter events based on player's background and current week
    final availableEvents = events.where((event) {
      // Check if event is suitable for player's background
      bool backgroundMatch = event.backgroundTriggers.contains('all') ||
          event.backgroundTriggers.contains(player.background);
      
      // Check if event is suitable for current week
      bool weekMatch = player.currentWeek >= event.weekRange[0] &&
          player.currentWeek <= event.weekRange[1];
      
      // Check if player has already experienced this event (optional)
      bool notExperienced = !player.unlockedStorylines.contains(event.id);
      
      bool resultMatch = event.requiresLastResult == null ||
          event.requiresLastResult == player.lastResult;
      
      return backgroundMatch && weekMatch && notExperienced && resultMatch;
    }).toList();

    if (availableEvents.isEmpty) {
      return null;
    }

    // Return random event from available ones
    return availableEvents[_random.nextInt(availableEvents.length)];
  }

  static void applyEventChoice(Player player, EventChoice choice, bool success) {
    if (success) {
      // Apply positive stat effects
      choice.statEffects.forEach((stat, bonus) {
        if (player.stats.containsKey(stat)) {
          player.stats[stat] = (player.stats[stat]! + bonus).clamp(1, 20);
        }
      });

      // Apply relationship effects
      choice.relationshipEffects?.forEach((relationship, bonus) {
        if (relationship == 'team') {
          player.teamLoyalty = (player.teamLoyalty + bonus).clamp(0, 10);
        } else {
          player.relationships[relationship] = 
              (player.relationships[relationship] ?? 0) + bonus;
        }
      });

      // Unlock storylines
      if (choice.unlockStoryline != null) {
        player.unlockedStorylines = [
          ...player.unlockedStorylines,
          choice.unlockStoryline!
        ];
      }
    } else {
      // Apply failure effects
      choice.failEffects?.forEach((effect, value) {
        switch (effect) {
          case 'teamLoyalty':
            player.teamLoyalty = (player.teamLoyalty + value).clamp(0, 10);
            break;
          case 'popularity':
            player.popularity = (player.popularity + value).clamp(0, 10);
            break;
          case 'injury':
            player.injury = (player.injury + value).clamp(0, 10);
            break;
          default:
            // Handle stat effects
            if (player.stats.containsKey(effect)) {
              player.stats[effect] = (player.stats[effect]! + value).clamp(1, 20);
            }
        }
      });
    }
  }
}
