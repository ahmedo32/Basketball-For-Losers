import 'package:material_ui/material_ui.dart';
import '../models/player_model.dart';
import '../widgets/radar_chart.dart';

class PlayerStatsPage extends StatelessWidget {
  final Player player;

  const PlayerStatsPage({super.key, required this.player});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${player.name} Stats', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPlayerInfoCard(context),
              SizedBox(height: 20),
              _buildStatusCard(),
              SizedBox(height: 20),
              _buildRadarChartCard(),
              SizedBox(height: 20),
              _buildDetailedStatsCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerInfoCard(BuildContext context) {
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
              Text(
                player.name,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 28),
              ),
              SizedBox(height: 16),
              _buildInfoRow('Position', player.position),
              _buildInfoRow('Background', player.background),
              _buildInfoRow('Era', player.era),
              SizedBox(height: 12),
              Divider(color: Color(0xFFF57C00).withValues(alpha: 0.3)),
              SizedBox(height: 12),
              Text(
                'Appearance',
                style: TextStyle(fontSize: 14, color: Color(0xFFF57C00), fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
              SizedBox(height: 8),
              _buildInfoRow('Hair Style', player.hairStyle),
              if (player.hasCompressionSleeves || player.hasBandana)
                _buildInfoRow(
                  'Accessories',
                  [
                    if (player.hasCompressionSleeves) '👕 Compression Sleeves',
                    if (player.hasBandana) '🎗️ Bandana'
                  ].join(' • '),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14, color: Color(0xFFB0B0B0))),
          Text(value, style: TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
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
              Text(
                'STATUS',
                style: TextStyle(fontSize: 14, color: Color(0xFFF57C00), fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
              SizedBox(height: 16),
              _buildStatusItem('Week', '${player.currentWeek}', Color(0xFF4CAF50)),
              _buildStatusItem('Energy', '${player.energyPoints}/5', _getEnergyColor(player.energyPoints)),
              _buildStatusItem('Team Loyalty', '${player.teamLoyalty}/10', Color(0xFF2196F3)),
              _buildStatusItem('Popularity', '${player.popularity}/10', Color(0xFFFF9800)),
              _buildStatusItem('Injury Level', '${player.injury}/10', player.isInjured ? Colors.red : Colors.green),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: player.isInjured ? Colors.red.withValues(alpha: 0.1) : Colors.green.withValues(alpha: 0.1),
                  border: Border.all(
                    color: player.isInjured ? Colors.red : Colors.green,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      player.isInjured ? Icons.warning : Icons.check_circle,
                      color: player.isInjured ? Colors.red : Colors.green,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      player.isInjured ? 'INJURED - Performance reduced' : 'HEALTHY - Ready to play',
                      style: TextStyle(
                        color: player.isInjured ? Colors.red : Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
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

  Widget _buildStatusItem(String label, String value, Color color) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: Color(0xFFB0B0B0))),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              border: Border.all(color: color, width: 1.5),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getEnergyColor(int energy) {
    if (energy > 3) return Colors.green;
    if (energy > 1) return Colors.orange;
    return Colors.red;
  }

  Widget _buildRadarChartCard() {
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
              Text(
                'SKILL PROFILE',
                style: TextStyle(fontSize: 14, color: Color(0xFFF57C00), fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
              SizedBox(height: 20),
              Center(
                child: SizedBox(
                  height: 300,
                  child: RadarChart(stats: player.stats),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailedStatsCard() {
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
              Text(
                'DETAILED STATS',
                style: TextStyle(fontSize: 14, color: Color(0xFFF57C00), fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
              SizedBox(height: 16),
              ...player.stats.entries.map((entry) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            entry.key,
                            style: TextStyle(fontSize: 13, color: Color(0xFFE0E0E0), fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${entry.value}/20',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF57C00),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: entry.value / 20,
                          minHeight: 10,
                          backgroundColor: Color(0xFF3C3C3C),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _getStatColor(entry.value),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              SizedBox(height: 20),
              Divider(color: Color(0xFF3C3C3C), height: 1),
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Rating',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE0E0E0),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Color(0xFFF57C00).withValues(alpha: 0.2),
                      border: Border.all(color: Color(0xFFF57C00), width: 2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${player.totalRating}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF57C00),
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

  Color _getStatColor(int value) {
    if (value >= 15) return Color(0xFF4CAF50);
    if (value >= 10) return Color(0xFFFFC107);
    if (value >= 5) return Color(0xFFFF9800);
    return Color(0xFFF44336);
  }
}
