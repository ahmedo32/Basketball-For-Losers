class Event {
  final String id;
  final String title;
  final String description;
  final List<String> backgroundTriggers;
  final List<int> weekRange;
  final List<EventChoice> choices;
  final String? requiresLastResult;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.backgroundTriggers,
    required this.weekRange,
    required this.choices,
    this.requiresLastResult,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      backgroundTriggers: List<String>.from(json['backgroundTriggers'] ?? ['all']),
      weekRange: List<int>.from(json['weekRange'] ?? [1, 10]),
      choices: (json['choices'] as List)
          .map((choice) => EventChoice.fromJson(choice))
          .toList(),
      requiresLastResult: json['requiresLastResult'],
    );
  }
}

class EventChoice {
  final String text;
  final String? statCheck;
  final int? successThreshold;
  final String successText;
  final String failText;
  final Map<String, int> statEffects;
  final Map<String, int>? relationshipEffects;
  final Map<String, int>? failEffects;
  final String? unlockStoryline;

  EventChoice({
    required this.text,
    this.statCheck,
    this.successThreshold,
    required this.successText,
    required this.failText,
    this.statEffects = const {},
    this.relationshipEffects,
    this.failEffects,
    this.unlockStoryline,
  });

  factory EventChoice.fromJson(Map<String, dynamic> json) {
    return EventChoice(
      text: json['text'],
      statCheck: json['statCheck'],
      successThreshold: json['successThreshold'],
      successText: json['successText'],
      failText: json['failText'],
      statEffects: Map<String, int>.from(json['statEffects'] ?? {}),
      relationshipEffects: json['relationshipEffects'] != null 
          ? Map<String, int>.from(json['relationshipEffects']) 
          : null,
      failEffects: json['failEffects'] != null 
          ? Map<String, int>.from(json['failEffects']) 
          : null,
      unlockStoryline: json['unlockStoryline'],
    );
  }
}
