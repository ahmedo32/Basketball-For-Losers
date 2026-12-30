import 'package:material_ui/material_ui.dart';
import '../models/player_model.dart';
import '../services/game_save_service.dart';
import 'character_creation_page.dart';
import 'player_stats_page.dart';
import 'training_page.dart';
import 'match_page.dart';
import 'event_page.dart';

class HomePage extends StatefulWidget {
  final Player? player;

  const HomePage({super.key, this.player});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  bool _hasSavedGame = false;
  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeController.forward();
    _checkForSavedGame();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _checkForSavedGame() async {
    final hasSave = await GameSaveService.hasSavedGame();
    setState(() {
      _hasSavedGame = hasSave;
      _isLoading = false;
    });
  }

  Future<void> _loadGame() async {
    final player = await GameSaveService.loadPlayer();
    if (player != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomePage(player: player)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.player == null) {
      if (_isLoading) {
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1A1A1A), Color(0xFF2C2C2C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF57C00)),
              ),
            ),
          ),
        );
      }
      
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1A1A1A), Color(0xFF2C2C2C)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FadeTransition(
                    opacity: _fadeController,
                    child: Column(
                      children: [
                        Text(
                          '🏀',
                          style: TextStyle(fontSize: 80),
                        ),
                        SizedBox(height: 24),
                        Text(
                          'Basketball for Losers',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 36),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'You are nobody. Or were.',
                          style: TextStyle(
                            fontSize: 18,
                            fontStyle: FontStyle.italic,
                            color: Color(0xFFF57C00),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 48),
                        if (_hasSavedGame) ...[
                          SizedBox(
                            width: 280,
                            child: ElevatedButton.icon(
                              onPressed: _loadGame,
                              icon: Icon(Icons.play_arrow, size: 24),
                              label: Text('Continue Career', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF4CAF50),
                                padding: EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                          ),
                          SizedBox(height: 16),
                        ],
                        SizedBox(
                          width: 280,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(
                                builder: (_) => CharacterCreationPage()
                              ));
                            },
                            icon: Icon(Icons.add, size: 24),
                            label: Text('Start New Career', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                        if (_hasSavedGame) ...[
                          SizedBox(height: 20),
                          TextButton.icon(
                            onPressed: () async {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text('Delete Save?'),
                                  content: Text('This will permanently delete your saved game.'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () async {
                                        await GameSaveService.deleteSave();
                                        Navigator.pop(context);
                                        _checkForSavedGame();
                                      },
                                      child: Text('Delete', style: TextStyle(color: Colors.red)),
                                    ),
                                  ],
                                ),
                              );
                            },
                            icon: Icon(Icons.delete, color: Colors.red),
                            label: Text('Delete Save', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('🏀 Basketball for Losers', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: () async {
              await GameSaveService.savePlayer(widget.player!);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),
                      SizedBox(width: 12),
                      Text('Game saved successfully!'),
                    ],
                  ),
                  duration: Duration(seconds: 2),
                  backgroundColor: Color(0xFF2C2C2C),
                ),
              );
            },
            tooltip: 'Save Game',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPlayerCard(),
              SizedBox(height: 20),
              _buildGameStatusCard(),
              SizedBox(height: 24),
              Text(
                'ACTIONS',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 14, letterSpacing: 1.2),
              ),
              SizedBox(height: 12),
              _buildActionGrid(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerCard() {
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
        ),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFFF57C00), Color(0xFFFF9100)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFFF57C00).withValues(alpha: 0.5),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    widget.player!.name.isNotEmpty 
                        ? widget.player!.name[0].toUpperCase()
                        : '?',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
              SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.player!.name,
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 22),
                    ),
                    SizedBox(height: 6),
                    Text(
                      '${widget.player!.position} • ${widget.player!.background}',
                      style: TextStyle(fontSize: 13, color: Color(0xFFF57C00), fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Era: ${widget.player!.era}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameStatusCard() {
    final moodEmoji = {
      'Great': '😄',
      'Good': '😊',
      'Neutral': '😐',
      'Tense': '😠',
      'Terrible': '😤',
    };

    final moodColor = {
      'Great': Colors.green,
      'Good': Colors.lightGreen,
      'Neutral': Colors.grey,
      'Tense': Colors.orange,
      'Terrible': Colors.red,
    };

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
                    'Week ${widget.player!.currentWeek}',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 24),
                  ),
                  Text(
                    moodEmoji[widget.player!.teamMood] ?? '😐',
                    style: TextStyle(fontSize: 36),
                  ),
                ],
              ),
              SizedBox(height: 20),
              _buildStatRow(
                'Team Mood',
                widget.player!.teamMood,
                moodColor[widget.player!.teamMood] ?? Colors.grey,
              ),
              SizedBox(height: 12),
              _buildEnergyBar(),
              SizedBox(height: 12),
              _buildStatRow(
                'Next Game',
                'Thursday',
                Color(0xFFF57C00),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: Color(0xFFB0B0B0))),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            border: Border.all(color: color, width: 1.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEnergyBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Energy', style: TextStyle(fontSize: 14, color: Color(0xFFB0B0B0))),
            Text('${widget.player!.energyPoints}/5', style: TextStyle(fontSize: 14, color: Color(0xFFB0B0B0))),
          ],
        ),
        SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: widget.player!.energyPoints / 5,
            minHeight: 12,
            backgroundColor: Color(0xFF3C3C3C),
            valueColor: AlwaysStoppedAnimation<Color>(
              widget.player!.energyPoints > 3
                  ? Colors.green
                  : widget.player!.energyPoints > 1
                      ? Colors.orange
                      : Colors.red,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionGrid() {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      children: [
        _buildActionCard(
          'Training',
          '💪',
          () async {
            await GameSaveService.savePlayer(widget.player!);
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => TrainingPage(player: widget.player!)
            )).then((_) => setState(() {}));
          },
        ),
        _buildActionCard(
          'Play Match',
          '🏀',
          () async {
            await GameSaveService.savePlayer(widget.player!);
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => MatchPage(player: widget.player!)
            )).then((_) => setState(() {}));
          },
        ),
        _buildActionCard(
          'Story Events',
          '📖',
          () async {
            await GameSaveService.savePlayer(widget.player!);
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => EventPage(player: widget.player!)
            )).then((_) => setState(() {}));
          },
        ),
        _buildActionCard(
          'Stats',
          '📊',
          () async {
            await GameSaveService.savePlayer(widget.player!);
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => PlayerStatsPage(player: widget.player!)
            )).then((_) => setState(() {}));
          },
        ),
      ],
    );
  }

  Widget _buildActionCard(String title, String emoji, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Card(
          elevation: 6,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF2C2C2C),
                  Color(0xFF1A1A1A),
                ],
              ),
              border: Border.all(color: Color(0xFFF57C00).withValues(alpha: 0.3), width: 1),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(emoji, style: TextStyle(fontSize: 48)),
                    SizedBox(height: 12),
                    Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
