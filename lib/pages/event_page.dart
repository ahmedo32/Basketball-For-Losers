import 'dart:math';
import 'package:material_ui/material_ui.dart';

import '../models/player_model.dart';
import '../models/event_model.dart';
import '../services/event_service.dart';
import 'player_stats_page.dart';

class EventPage extends StatefulWidget {
  final Player player;

  const EventPage({super.key, required this.player});

  @override
  _EventPageState createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> {
  Event? currentEvent;
  String? resultText;
  bool choiceMade = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNextEvent();
  }

  Future<void> _loadNextEvent() async {
    setState(() {
      isLoading = true;
      choiceMade = false;
      resultText = null;
    });

    final event = await EventService.getRandomEventForPlayer(widget.player);
    
    setState(() {
      currentEvent = event;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Career Progression'),
        actions: [
          IconButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => PlayerStatsPage(player: widget.player)));
              },
              icon: Icon(Icons.bar_chart)),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: isLoading
            ? Center(child: CircularProgressIndicator())
            : currentEvent == null
                ? _buildNoEventsView()
                : _buildEventView(),
      ),
    );
  }

  Widget _buildNoEventsView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, size: 64, color: Colors.green),
          SizedBox(height: 16),
          Text(
            'No new events this week',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text('Focus on training and upcoming games'),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Back to Home'),
          ),
        ],
      ),
    );
  }

  Widget _buildEventView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(currentEvent!.title,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        SizedBox(height: 12),
        Text(currentEvent!.description, style: TextStyle(fontSize: 16)),
        SizedBox(height: 24),
        if (!choiceMade)
          ...currentEvent!.choices.map((choice) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    _handleChoice(choice);
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.all(16),
                  ),
                  child: Text(choice.text),
                ),
              ),
            );
          }),
        if (choiceMade)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    resultText ?? '',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
              SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _loadNextEvent,
                      child: Text('Next Event'),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                      ),
                      child: Text('Back to Home'),
                    ),
                  ),
                ],
              ),
            ],
          )
      ],
    );
  }

  void _handleChoice(EventChoice choice) {
    final rand = Random();
    int roll = rand.nextInt(20) + 1; // D20 roll

    bool success = true;

    if (choice.statCheck != null && choice.successThreshold != null) {
      int playerStat = widget.player.stats[choice.statCheck!] ?? 0;
      success = (roll + playerStat) >= choice.successThreshold!;
    }

    setState(() {
      choiceMade = true;
      resultText = success ? choice.successText : choice.failText;
    });

    // Apply effects using the EventService
    EventService.applyEventChoice(widget.player, choice, success);
    
    // Mark this event as experienced
    if (currentEvent != null) {
      widget.player.unlockedStorylines = [
        ...widget.player.unlockedStorylines,
        currentEvent!.id
      ];
    }
  }
}
