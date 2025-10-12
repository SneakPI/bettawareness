import 'package:bettawareness/services/database_helper.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  String _timeFrame = "days"; // kann "days", "weeks" oder "months" sein
  List<Map<String, dynamic>> _data = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final dbData = await DatabaseHelper.instance.getLogs();
    setState(() {
      _data = dbData;
    });
  }

  List<FlSpot> _getSpotsForButton(int button) {
    // hier musst du noch Logik einbauen um die Daten nach Tagen/Wochen/Monaten zu aggregieren
    // aktuell dummy: einfach Index als X und Klickanzahl als Y
    double x = 0;
    return _data
        .where((row) => row['button'] == button)
        .map((row) => FlSpot(x++, 1))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Auswertung"),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _timeFrame = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: "days", child: Text("Tage")),
              const PopupMenuItem(value: "weeks", child: Text("Wochen")),
              const PopupMenuItem(value: "months", child: Text("Monate")),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: LineChart(
          LineChartData(
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30,
                  getTitlesWidget: (value, meta) {
                    return Text(value.toInt().toString());
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  getTitlesWidget: (value, meta) {
                    return Text(value.toInt().toString());
                  },
                ),
              ),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: _getSpotsForButton(1),
                isCurved: true,
                barWidth: 3,
                color: Colors.blue,
                dotData: FlDotData(show: false),
              ),
              LineChartBarData(
                spots: _getSpotsForButton(2),
                isCurved: true,
                barWidth: 3,
                color: Colors.red,
                dotData: FlDotData(show: false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
