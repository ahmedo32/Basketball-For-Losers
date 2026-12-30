class Player {
  String name;
  String? nickname;
  String position;
  String background;
  String era;
  Map<String, int> stats;
  
  // Hidden stats
  int injury;
  int popularity;
  int teamLoyalty;
  
  // Game state
  int currentWeek;
  int energyPoints;
  List<String> unlockedStorylines;
  Map<String, int> relationships; // teammate name -> relationship level
  String? lastResult; // 'win', 'loss' or 'tie'; null before the first game
  
  // Appearance
  String hairStyle;
  bool hasCompressionSleeves;
  bool hasBandana;

  Player({
    required this.name,
    this.nickname,
    required this.position,
    required this.background,
    this.era = '20s',
    required this.stats,
    this.injury = 0,
    this.popularity = 5,
    this.teamLoyalty = 5,
    this.currentWeek = 1,
    this.energyPoints = 5,
    this.unlockedStorylines = const [],
    Map<String, int>? relationships,
    this.lastResult,
    this.hairStyle = 'Short',
    this.hasCompressionSleeves = false,
    this.hasBandana = false,
  }) : relationships = relationships ?? {};

  // Helper methods
  int get totalRating => stats.values.reduce((a, b) => a + b);
  
  String get displayName => nickname != null ? '"$nickname"' : name;
  
  String get teamMood {
    if (teamLoyalty >= 8) return 'Great';
    if (teamLoyalty >= 6) return 'Good';
    if (teamLoyalty >= 4) return 'Neutral';
    if (teamLoyalty >= 2) return 'Tense';
    return 'Hostile';
  }
  
  bool get isInjured => injury > 3;

  // Serialization methods for saving/loading
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'nickname': nickname,
      'position': position,
      'background': background,
      'era': era,
      'stats': stats,
      'injury': injury,
      'popularity': popularity,
      'teamLoyalty': teamLoyalty,
      'currentWeek': currentWeek,
      'energyPoints': energyPoints,
      'unlockedStorylines': unlockedStorylines,
      'relationships': relationships,
      'lastResult': lastResult,      'hairStyle': hairStyle,
      'hasCompressionSleeves': hasCompressionSleeves,
      'hasBandana': hasBandana,
    };
  }

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      name: json['name'],
      nickname: json['nickname'],
      position: json['position'],
      background: json['background'],
      era: json['era'] ?? '20s',
      stats: Map<String, int>.from(json['stats']),
      injury: json['injury'] ?? 0,
      popularity: json['popularity'] ?? 5,
      teamLoyalty: json['teamLoyalty'] ?? 5,
      currentWeek: json['currentWeek'] ?? 1,
      energyPoints: json['energyPoints'] ?? 5,
      unlockedStorylines: List<String>.from(json['unlockedStorylines'] ?? []),
      relationships: Map<String, int>.from(json['relationships'] ?? {}),
      lastResult: json['lastResult'],
      hairStyle: json['hairStyle'] ?? 'Short',
      hasCompressionSleeves: json['hasCompressionSleeves'] ?? false,
      hasBandana: json['hasBandana'] ?? false,
    );
  }
}
