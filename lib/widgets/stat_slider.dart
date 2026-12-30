import 'package:material_ui/material_ui.dart';

class StatSlider extends StatelessWidget {
  final String statName;
  final int value;
  final ValueChanged<int> onChanged;

  const StatSlider({
    super.key,
    required this.statName,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              statName,
              style: TextStyle(fontSize: 16),
            ),
          ),
          Expanded(
            child: Slider(
              value: value.toDouble(),
              min: 1,
              max: 20,
              divisions: 19,
              label: value.toString(),
              onChanged: (double newValue) {
                onChanged(newValue.round());
              },
            ),
          ),
          SizedBox(
            width: 30,
            child: Text(
              value.toString(),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class StatDisplay extends StatelessWidget {
  final Map<String, int> stats;

  const StatDisplay({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: stats.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(entry.key, style: TextStyle(fontSize: 16)),
              Container(
                width: 150,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: FractionallySizedBox(
                  widthFactor: entry.value / 20,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10),
              Text(entry.value.toString(), style: TextStyle(fontSize: 14)),
            ],
          ),
        );
      }).toList(),
    );
  }
}
