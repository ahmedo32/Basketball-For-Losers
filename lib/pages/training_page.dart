import 'package:material_ui/material_ui.dart';
import '../models/player_model.dart';

class TrainingPage extends StatefulWidget {
  final Player player;

  const TrainingPage({super.key, required this.player});

  @override
  _TrainingPageState createState() => _TrainingPageState();
}

class _TrainingPageState extends State<TrainingPage> with SingleTickerProviderStateMixin {
  String? selectedActivity;
  late AnimationController _listAnimController;
  
  final Map<String, Map<String, dynamic>> trainingActivities = {
    'Gym Workout': {
      'description': 'Hit the weights and work on strength',
      'energyCost': 2,
      'statEffects': {'Defense': 1, 'Inside Scoring': 1},
      'emoji': '💪',
      'color': Colors.red,
    },
    'Film Study': {
      'description': 'Watch game tape and study plays',
      'energyCost': 1,
      'statEffects': {'Game Sense': 1, 'Discipline': 1},
      'emoji': '📺',
      'color': Colors.blue,
    },
    'Shooting Practice': {
      'description': 'Work on your jump shot',
      'energyCost': 2,
      'statEffects': {'Shooting': 1, 'Free Throw': 1},
      'emoji': '🎯',
      'color': Colors.orange,
    },
    'Team Bonding': {
      'description': 'Hang out with teammates',
      'energyCost': 1,
      'statEffects': {'Charisma': 1},
      'extraEffects': {'Team Loyalty': 1},
      'emoji': '👥',
      'color': Colors.green,
    },
    'Therapy Session': {
      'description': 'Work on mental health',
      'energyCost': 1,
      'statEffects': {'Charisma': 1, 'Discipline': 1},
      'extraEffects': {'Injury': -1},
      'emoji': '🧠',
      'color': Colors.purple,
    },
    'Rest Day': {
      'description': 'Take it easy and recover',
      'energyCost': -1,
      'statEffects': {},
      'extraEffects': {'Injury': -2},
      'emoji': '😴',
      'color': Colors.grey,
    },
  };

  @override
  void initState() {
    super.initState();
    _listAnimController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    _listAnimController.forward();
  }

  @override
  void dispose() {
    _listAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Training', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildEnergyCard(),
              SizedBox(height: 24),
              Text(
                'TRAINING ACTIVITIES',
                style: TextStyle(fontSize: 14, color: Color(0xFFF57C00), fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
              SizedBox(height: 12),
              ...List.generate(trainingActivities.length, (index) {
                String activityName = trainingActivities.keys.elementAt(index);
                Map<String, dynamic> activity = trainingActivities[activityName]!;
                bool canAfford = widget.player.energyPoints >= activity['energyCost'];
                
                return Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: _buildTrainingCard(activityName, activity, canAfford),
                );
              }),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnergyCard() {
    return Card(
      elevation: 8,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Color(0xFF2C2C2C), Color(0xFF1A1A1A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Color(0xFFF57C00), width: 1),
        ),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '⚡ Energy Available',
                    style: TextStyle(fontSize: 16, color: Color(0xFFB0B0B0), fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${widget.player.energyPoints}/5',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _getEnergyColor(widget.player.energyPoints),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: widget.player.energyPoints / 5,
                  minHeight: 14,
                  backgroundColor: Color(0xFF3C3C3C),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getEnergyColor(widget.player.energyPoints),
                  ),
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Choose how to spend your time this week',
                style: TextStyle(fontSize: 13, color: Color(0xFFB0B0B0), fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrainingCard(String activityName, Map<String, dynamic> activity, bool canAfford) {
    return Card(
      elevation: 6,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            colors: [Color(0xFF2C2C2C), Color(0xFF1A1A1A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: canAfford ? activity['color'].withOpacity(0.3) : Colors.grey.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: activity['color'].withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: activity['color'].withOpacity(0.5), width: 1),
                    ),
                    child: Center(
                      child: Text(activity['emoji'], style: TextStyle(fontSize: 28)),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activityName,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        SizedBox(height: 4),
                        Text(
                          activity['description'],
                          style: TextStyle(fontSize: 13, color: Color(0xFFB0B0B0)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Divider(color: Color(0xFF3C3C3C), height: 1),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: activity['energyCost'] > 0 ? Colors.red.withValues(alpha: 0.1) : Colors.green.withValues(alpha: 0.1),
                          border: Border.all(
                            color: activity['energyCost'] > 0 ? Colors.red : Colors.green,
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Energy: ${activity['energyCost'] > 0 ? '-' : '+'} ${activity['energyCost'].abs()}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: activity['energyCost'] > 0 ? Colors.red : Colors.green,
                          ),
                        ),
                      ),
                      if (activity['statEffects'].isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            'Stats: ${activity['statEffects'].entries.map((e) => '${e.key} +${e.value}').join(', ')}',
                            style: TextStyle(fontSize: 12, color: Color(0xFFF57C00)),
                          ),
                        ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: canAfford ? () => _performTraining(activityName, activity) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canAfford ? activity['color'] : Colors.grey,
                      disabledBackgroundColor: Colors.grey.shade700,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                      child: Text(
                        canAfford ? 'Start' : 'No Energy',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getEnergyColor(int energy) {
    if (energy > 3) return Colors.green;
    if (energy > 1) return Colors.orange;
    return Colors.red;
  }

  void _performTraining(String activityName, Map<String, dynamic> activity) {
    setState(() {
      widget.player.energyPoints -= activity['energyCost'] as int;
      
      Map<String, int> statEffects = Map<String, int>.from(activity['statEffects']);
      statEffects.forEach((stat, bonus) {
        widget.player.stats[stat] = (widget.player.stats[stat] ?? 0) + bonus;
      });
      
      if (activity['extraEffects'] != null) {
        Map<String, int> extraEffects = Map<String, int>.from(activity['extraEffects']);
        extraEffects.forEach((effect, value) {
          switch (effect) {
            case 'Team Loyalty':
              widget.player.teamLoyalty = (widget.player.teamLoyalty + value).clamp(0, 10);
              break;
            case 'Injury':
              widget.player.injury = (widget.player.injury + value).clamp(0, 10);
              break;
          }
        });
      }
      
      widget.player.energyPoints = widget.player.energyPoints.clamp(0, 5);
    });

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF2C2C2C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          '✅ Training Complete',
          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You completed: $activityName',
              style: TextStyle(color: Color(0xFFE0E0E0), fontSize: 16),
            ),
            SizedBox(height: 12),
            if (activity['statEffects'].isNotEmpty)
              ...activity['statEffects'].entries.map((e) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: Text(
                    '📈 ${e.key} +${e.value}',
                    style: TextStyle(color: Color(0xFFF57C00), fontWeight: FontWeight.w600),
                  ),
                );
              }).toList(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (widget.player.energyPoints == 0) {
                Navigator.pop(context);
              }
            },
            child: Text('OK', style: TextStyle(color: Color(0xFFF57C00), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
