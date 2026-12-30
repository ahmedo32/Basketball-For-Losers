import 'package:material_ui/material_ui.dart';

import '../models/player_model.dart';
import 'home_page.dart';
import '../widgets/radar_chart.dart';
import '../widgets/stat_slider.dart';

class CharacterCreationPage extends StatefulWidget {
  const CharacterCreationPage({super.key});

  @override
  _CharacterCreationPageState createState() => _CharacterCreationPageState();
}

class _CharacterCreationPageState extends State<CharacterCreationPage> {
  final _nameController = TextEditingController();
  String _position = '';
  String _background = 'The Street Rat';
  String _era = '20s';
  String _hairStyle = 'Short';
  bool _hasCompressionSleeves = false;
  bool _hasBandana = false;

  final int totalPoints = 45;
  Map<String, int> stats = {
    'Defense': 5,
    'Shooting': 5,
    'Rebounding': 5,
    'Inside Scoring': 5,
    'Stealing': 5,
    'Free Throw': 5,
    'Charisma': 5,
    'Discipline': 5,
    'Game Sense': 5,
  };

  int pointsLeft = 0;

  @override
  void initState() {
    super.initState();
    pointsLeft = totalPoints - stats.values.reduce((a, b) => a + b);
  }

  void _updateStat(String key, int value) {
    int currentTotal =
        stats.values.reduce((a, b) => a + b) - stats[key]! + value;
    if (currentTotal <= totalPoints && value >= 1 && value <= 20) {
      setState(() {
        stats[key] = value;
        pointsLeft = totalPoints - currentTotal;
      });
    }
  }

  void _applyBackgroundBonus() {
    // Reset stats to base 5
    stats.forEach((key, value) => stats[key] = 5);
    
    // Apply background bonuses
    switch (_background) {
      case 'The Street Rat':
        stats['Stealing'] = 7;
        stats['Discipline'] = 3;
        break;
      case "Coach's Kid":
        stats['Game Sense'] = 7;
        stats['Charisma'] = 3;
        break;
      case 'Prison Transfer':
        stats['Defense'] = 7;
        stats['Free Throw'] = 3;
        break;
      case 'Washed-Up Has-Been':
        stats['Inside Scoring'] = 7;
        stats['Shooting'] = 3;
        break;
    }
    
    // Recalculate points left
    pointsLeft = totalPoints - stats.values.reduce((a, b) => a + b);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Your Player'),
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Player Name'),
              ),
              SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _position.isEmpty ? null : _position,
                items: [
                  DropdownMenuItem(value: 'PG', child: Text('PG - Point Guard (Playmaker, Ball Handler)')),
                  DropdownMenuItem(value: 'SG', child: Text('SG - Shooting Guard (Scorer, Shooter)')),
                  DropdownMenuItem(value: 'SF', child: Text('SF - Small Forward (Versatile, Wing)')),
                  DropdownMenuItem(value: 'PF', child: Text('PF - Power Forward (Strong, Paint)')),
                  DropdownMenuItem(value: 'C', child: Text('C - Center (Big Man, Rebounder)')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _position = v);
                },
                decoration: InputDecoration(
                  labelText: 'Position',
                  hintText: 'Select Position',
                ),
              ),
              SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _background,
                items: [
                  'The Street Rat',
                  "Coach's Kid", 
                  'Prison Transfer',
                  'Washed-Up Has-Been'
                ]
                    .map((b) => DropdownMenuItem(
                          value: b,
                          child: Text(b),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() {
                      _background = v;
                      _applyBackgroundBonus();
                    });
                  }
                },
                decoration: InputDecoration(labelText: 'Background'),
              ),
              SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _era,
                items: ['80s', '00s', '20s']
                    .map((e) => DropdownMenuItem(
                          value: e,
                          child: Text(e),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _era = v);
                },
                decoration: InputDecoration(labelText: 'Era'),
              ),
              SizedBox(height: 12),
              Text('Appearance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _hairStyle,
                items: ['Short', 'Long', 'Buzzcut', 'Afro', 'Bald']
                    .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _hairStyle = v);
                },
                decoration: InputDecoration(labelText: 'Hair Style'),
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Checkbox(
                    value: _hasCompressionSleeves,
                    onChanged: (v) => setState(() => _hasCompressionSleeves = v ?? false),
                  ),
                  Text('Compression Sleeves'),
                  SizedBox(width: 20),
                  Checkbox(
                    value: _hasBandana,
                    onChanged: (v) => setState(() => _hasBandana = v ?? false),
                  ),
                  Text('Bandana'),
                ],
              ),
              SizedBox(height: 24),
              Text('Distribute your stat points. Points left: $pointsLeft'),
              SizedBox(height: 12),
              Column(
                children: stats.entries.map((entry) {
                  return StatSlider(
                      statName: entry.key,
                      value: entry.value,
                      onChanged: (val) {
                        _updateStat(entry.key, val);
                      });
                }).toList(),
              ),
              SizedBox(height: 24),
              RadarChart(stats: stats),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: pointsLeft == 0 && _nameController.text.isNotEmpty && _position.isNotEmpty
                    ? () {
                        Player player = Player(
                          name: _nameController.text,
                          position: _position,
                          background: _background,
                          era: _era,
                          stats: Map.from(stats),
                          hairStyle: _hairStyle,
                          hasCompressionSleeves: _hasCompressionSleeves,
                          hasBandana: _hasBandana,
                        );
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => HomePage(player: player)));
                      }
                    : null,
                child: Text('Start Career'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
