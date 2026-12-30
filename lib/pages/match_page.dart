import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../models/player_model.dart';
import '../services/game_save_service.dart';
import '../services/match_moment_service.dart';

class MatchPage extends StatefulWidget {
  final Player player;

  const MatchPage({super.key, required this.player});

  @override
  _MatchPageState createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> with TickerProviderStateMixin {
  bool gameStarted = false;
  bool gameFinished = false;
  int quarter = 1;
  int playerScore = 0;
  int opponentScore = 0;
  List<String> gameLog = [];
  String? decisionPrompt;
  List<Map<String, dynamic>> decisionOptions = [];
  bool isBusy = false;
  
  late AnimationController _scoreAnimController;
  late Animation<double> _scoreAnimation;
  
  final Random random = Random();

  @override
  void initState() {
    super.initState();
    _scoreAnimController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
      value: 1,
    );
    _scoreAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _scoreAnimController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _scoreAnimController.dispose();
    super.dispose();
  }

  void _animateScore() {
    _scoreAnimController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !gameStarted || gameFinished,
      child: Scaffold(
        appBar: AppBar(
          title: Text('🏀 Community League Game', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Score Display with Animation
                _buildScoreCard(),
                
                SizedBox(height: 20),
                
                if (!gameStarted && !gameFinished)
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _startGame,
                      icon: Icon(Icons.play_arrow, size: 28),
                      label: Text('Start Game', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                      ),
                    ),
                  ),
                
                if (gameStarted && !gameFinished)
                  _buildGameplayCard(),
                
                if (gameFinished)
                  _buildGameOverCard(),
                
                SizedBox(height: 20),
                
                // Game Log
                _buildGameLogCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScoreCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2C2C2C), Color(0xFF1A1A1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0xFFF57C00), width: 2),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFF57C00).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildTeamScore('Your Team', playerScore, Colors.green),
            Column(
              children: [
                Text('Q$quarter', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFF57C00))),
              ],
            ),
            _buildTeamScore('Opponents', opponentScore, Colors.red),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamScore(String label, int score, Color color) {
    return ScaleTransition(
      scale: _scoreAnimation,
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 14, color: Color(0xFFB0B0B0))),
          SizedBox(height: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              border: Border.all(color: color, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$score',
              style: TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameplayCard() {
    return Card(
      elevation: 8,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quarter $quarter',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            SizedBox(height: 20),
            if (decisionPrompt != null) ...[
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFFF57C00).withValues(alpha: 0.1),
                  border: Border.all(color: Color(0xFFF57C00), width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  decisionPrompt!,
                  style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
              SizedBox(height: 16),
              ...decisionOptions.asMap().entries.map((e) {
                int index = e.key;
                final option = e.value;
                return Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: AnimatedOpacity(
                    opacity: 1.0,
                    duration: Duration(milliseconds: 300 + (index * 100)),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _makeDecision(option),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFF57C00),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            option['text'],
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ] else
              Center(
                child: ElevatedButton.icon(
                  onPressed: isBusy ? null : _simulateQuarter,
                  icon: Icon(Icons.sports_basketball),
                  label: Text('Simulate Quarter $quarter', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOverCard() {
    bool victory = playerScore > opponentScore;
    bool tie = playerScore == opponentScore;
    
    return Card(
      elevation: 8,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              victory ? Colors.green.shade900 : tie ? Colors.orange.shade900 : Colors.red.shade900,
              victory ? Colors.green.shade800 : tie ? Colors.orange.shade800 : Colors.red.shade800,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Game Over!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  victory ? '🏆 Victory!' : tie ? '🤝 Tie Game!' : '😢 Defeat...',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: 20),
              _buildStatRow('Your Performance', '${_calculatePlayerPerformance()}/30'),
              _buildStatRow('Team Chemistry', widget.player.teamMood),
              if (widget.player.isInjured)
                Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: _buildStatRow('⚠️ Injury Impact', '-5 performance', Colors.yellow),
                ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.arrow_forward),
                  label: Text('Continue to Next Week', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.white,
                    foregroundColor: victory ? Colors.green.shade900 : tie ? Colors.orange.shade900 : Colors.red.shade900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, [Color? color]) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.8))),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color ?? Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameLogCard() {
    return Card(
      elevation: 8,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📋 Game Log',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
            ),
            SizedBox(height: 12),
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF3C3C3C), width: 1),
              ),
              child: gameLog.isEmpty
                ? Center(
                    child: Text(
                      'Game hasn\'t started yet...',
                      style: TextStyle(color: Color(0xFF707070), fontStyle: FontStyle.italic),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.all(12),
                    itemCount: gameLog.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '•',
                              style: TextStyle(color: Color(0xFFF57C00), fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                gameLog[index],
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFD0D0D0),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  void _startGame() {
    setState(() {
      gameStarted = true;
      gameLog.add('Game starts! You\'re playing in the community league.');
      gameLog.add('Your team looks nervous but determined.');
    });
  }

  Future<void> _simulateQuarter() async {
    int playerPerformance = _calculatePlayerPerformance();
    int opponentPerformance = random.nextInt(25) + 15;
    
    int quarterPlayerScore = (playerPerformance * 0.8).round() + random.nextInt(8) + 5;
    int quarterOpponentScore = (opponentPerformance * 0.7).round() + random.nextInt(6) + 4;
    
    setState(() {
      isBusy = true;
      playerScore += quarterPlayerScore;
      opponentScore += quarterOpponentScore;
      gameLog.add('Q$quarter: Your team scores $quarterPlayerScore, opponents score $quarterOpponentScore');
    });

    _animateScore();

    await Future.delayed(Duration(milliseconds: 800));
    final diff = playerScore - opponentScore;
    final moment = await MatchMomentService.pick(quarter, diff, random);
    if (!mounted) return;

    if (moment == null) {
      _advanceQuarter();
    } else {
      setState(() {
        decisionPrompt = (moment['prompt'] as String).replaceAll('{margin}', '${diff.abs()}');
        decisionOptions = List<Map<String, dynamic>>.from(moment['choices']);
      });
    }
  }

  int _calculatePlayerPerformance() {
    int total = 0;
    total += (widget.player.stats['Shooting'] ?? 0) * 2;
    total += (widget.player.stats['Inside Scoring'] ?? 0) * 2;
    total += (widget.player.stats['Defense'] ?? 0) * 2;
    total += (widget.player.stats['Rebounding'] ?? 0) * 1;
    total += (widget.player.stats['Game Sense'] ?? 0) * 2;
    total += (widget.player.stats['Discipline'] ?? 0) * 1;
    
    switch (widget.player.position) {
      case 'PG':
        total += (widget.player.stats['Game Sense'] ?? 0);
        break;
      case 'SG':
        total += (widget.player.stats['Shooting'] ?? 0);
        break;
      case 'SF':
        total += (widget.player.stats['Defense'] ?? 0);
        break;
      case 'PF':
        total += (widget.player.stats['Inside Scoring'] ?? 0);
        break;
      case 'C':
        total += (widget.player.stats['Rebounding'] ?? 0);
        break;
    }
    
    // Scaled so a new player lands mid-range and training still has room to matter.
    total = (total * 0.4).round();
    total += widget.player.teamLoyalty - 5;
    total += random.nextInt(10) - 5;
    
    if (widget.player.isInjured) {
      total -= 5;
    }
    
    return total.clamp(0, 30);
  }

  void _makeDecision(Map<String, dynamic> choice) {
    final success = random.nextDouble() < (choice['successChance'] ?? 1);
    final Map<String, dynamic> outcome = choice[success ? 'success' : 'fail'];

    setState(() {
      playerScore += (outcome['points'] ?? 0) as int;
      opponentScore += (outcome['opponentPoints'] ?? 0) as int;
      widget.player.teamLoyalty =
          (widget.player.teamLoyalty + ((outcome['loyalty'] ?? 0) as int)).clamp(0, 10);
      gameLog.add('You chose: ${choice['text']}');
      gameLog.add(outcome['text']);
    });

    _animateScore();
    _advanceQuarter();
  }

  void _advanceQuarter() {
    final wasLast = quarter == 4;
    setState(() {
      decisionPrompt = null;
      decisionOptions = [];
      isBusy = false;
      if (!wasLast) quarter++;
    });
    if (wasLast) _endGame();
  }

  void _endGame() {
    setState(() {
      gameFinished = true;
      
      if (playerScore > opponentScore) {
        widget.player.lastResult = 'win';
        gameLog.add('🏆 Victory! Your team celebrates!');
        widget.player.popularity = (widget.player.popularity + 1).clamp(0, 10);
      } else if (playerScore == opponentScore) {
        widget.player.lastResult = 'tie';
        gameLog.add('🤝 A hard-fought tie game.');
      } else {
        widget.player.lastResult = 'loss';
        gameLog.add('💪 Tough loss, but you\'ll bounce back.');
        widget.player.popularity = (widget.player.popularity - 1).clamp(0, 10);
      }

      widget.player.currentWeek++;
      widget.player.energyPoints = 5;
    });
    GameSaveService.savePlayer(widget.player);
  }
}
