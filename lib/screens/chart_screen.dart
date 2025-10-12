import 'package:bettawareness/screens/settings_screen.dart';
import 'package:bettawareness/services/db_service.dart';
import 'package:bettawareness/services/project_service.dart';
import 'package:bettawareness/widgets/edit_entries_floating_button.dart';
import 'package:bettawareness/widgets/screen_toggle_button.dart';
import 'package:bettawareness/widgets/time_frame_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  List<Map<String, dynamic>> _rawData = [];
  Map<String, Map<int, int>> _aggregatedData =
      {}; // period -> {button -> count}
  List<String> _sortedPeriods = [];
  TimeFrame _timeFrame = TimeFrame.days;
  String _leftEmoji = '🙈';
  String _rightEmoji = '💪';
  final _projectService = ProjectService();

  @override
  void initState() {
    super.initState();
    _loadEmojis();
    _loadData();
  }

  Future<void> _loadEmojis() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _leftEmoji =
          prefs.getString(_projectService.getProjectKey('emoji_left')) ?? '🙈';
      _rightEmoji =
          prefs.getString(_projectService.getProjectKey('emoji_right')) ?? '💪';
    });
  }

  Future<void> _loadData() async {
    final dbData = await DatabaseService.instance.getLogs();
    setState(() {
      _rawData = dbData;
      _processData();
    });
  }

  void _processData() {
    _aggregatedData.clear();

    // Group clicks by time period and button based on selected timeframe
    for (final row in _rawData) {
      final date = row['date'] as String;
      final button = row['button'] as int;

      final period = _getPeriodKey(date);

      if (!_aggregatedData.containsKey(period)) {
        _aggregatedData[period] = {1: 0, 2: 0};
      }

      _aggregatedData[period]![button] =
          (_aggregatedData[period]![button] ?? 0) + 1;
    }

    // Sort periods chronologically
    _sortedPeriods = _aggregatedData.keys.toList()..sort();
  }

  String _getPeriodKey(String dateString) {
    try {
      final parts = dateString.split('-');
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);
      final date = DateTime(year, month, day);

      switch (_timeFrame) {
        case TimeFrame.days:
          return dateString; // Keep original date format
        case TimeFrame.weeks:
          // Get Monday of the week
          final weekStart = date.subtract(Duration(days: date.weekday - 1));
          return '${weekStart.year}-${weekStart.month.toString().padLeft(2, '0')}-${weekStart.day.toString().padLeft(2, '0')}';
        case TimeFrame.months:
          return '$year-${month.toString().padLeft(2, '0')}';
      }
    } catch (e) {
      return dateString;
    }
  }

  List<FlSpot> _getSpotsForButton(int button) {
    List<FlSpot> spots = [];

    for (int i = 0; i < _sortedPeriods.length; i++) {
      final period = _sortedPeriods[i];
      final clickCount = _aggregatedData[period]![button] ?? 0;
      spots.add(FlSpot(i.toDouble(), clickCount.toDouble()));
    }

    return spots;
  }

  String _formatPeriodLabel(String periodString) {
    try {
      switch (_timeFrame) {
        case TimeFrame.days:
          final parts = periodString.split('-');
          final day = parts[2];
          final month = parts[1];
          return '$day.$month';
        case TimeFrame.weeks:
          final parts = periodString.split('-');
          final startDate = DateTime(
            int.parse(parts[0]),
            int.parse(parts[1]),
            int.parse(parts[2]),
          );
          return 'KW ${_getWeekNumber(startDate)}';
        case TimeFrame.months:
          final parts = periodString.split('-');
          final month = int.parse(parts[1]);
          final monthNames = [
            'Jan',
            'Feb',
            'Mär',
            'Apr',
            'Mai',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Okt',
            'Nov',
            'Dez',
          ];
          return monthNames[month - 1];
      }
    } catch (e) {
      return periodString;
    }
  }

  int _getWeekNumber(DateTime date) {
    final startOfYear = DateTime(date.year, 1, 1);
    final dayOfYear = date.difference(startOfYear).inDays + 1;
    return ((dayOfYear - date.weekday + 10) / 7).floor();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Auswertung"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Legend
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem(_leftEmoji, Colors.blue),
                const SizedBox(width: 32),
                _buildLegendItem(_rightEmoji, Colors.red),
              ],
            ),
          ),

          // Main content (Chart or Empty state)
          _rawData.isEmpty
              ? const Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.analytics_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          "Noch keine Daten vorhanden",
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Drücke Buttons auf der Startseite,\num Daten zu sammeln",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                )
              : Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: LineChart(
                      LineChartData(
                        minY: 0, // Force Y-axis to start at 0
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: true,
                          drawHorizontalLine: true,
                          horizontalInterval: 1,
                          verticalInterval: 1,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: Colors.grey.withOpacity(0.3),
                            strokeWidth: 1,
                          ),
                          getDrawingVerticalLine: (value) => FlLine(
                            color: Colors.grey.withOpacity(0.3),
                            strokeWidth: 1,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index < 0 ||
                                    index >= _sortedPeriods.length) {
                                  return const Text('');
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    _formatPeriodLabel(_sortedPeriods[index]),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            /* axisNameWidget: const Text(
                        'Häufigkeit',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ), */
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 50,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Text(
                                    value.toInt().toString(),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: Border.all(
                            color: Colors.grey.withOpacity(0.5),
                            width: 1,
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _getSpotsForButton(1),
                            isCurved: true,
                            curveSmoothness: 0.3,
                            barWidth: 3,
                            color: Colors.blue,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 4,
                                  color: Colors.blue,
                                  strokeWidth: 2,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.blue.withOpacity(0.1),
                            ),
                          ),
                          LineChartBarData(
                            spots: _getSpotsForButton(2),
                            isCurved: true,
                            curveSmoothness: 0.3,
                            barWidth: 3,
                            color: Colors.red,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 4,
                                  color: Colors.red,
                                  strokeWidth: 2,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.red.withOpacity(0.1),
                            ),
                          ),
                        ],
                        lineTouchData: LineTouchData(
                          enabled: true,
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipColor: (touchedSpot) =>
                                Colors.blueGrey.shade800,
                            tooltipRoundedRadius: 8,
                            tooltipPadding: const EdgeInsets.all(12),
                            getTooltipItems: (touchedSpots) {
                              if (touchedSpots.isEmpty) return [];

                              final periodIndex = touchedSpots.first.x.toInt();
                              final period = periodIndex < _sortedPeriods.length
                                  ? _sortedPeriods[periodIndex]
                                  : '';

                              // Get counts for both buttons at this period
                              final button1Count =
                                  _aggregatedData[period]?[1] ?? 0;
                              final button2Count =
                                  _aggregatedData[period]?[2] ?? 0;

                              return [
                                LineTooltipItem(
                                  '${_formatPeriodLabel(period)}\n$_leftEmoji: $button1Count\n$_rightEmoji: $button2Count',
                                  const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ];
                            },
                          ),
                          touchCallback:
                              (
                                FlTouchEvent event,
                                LineTouchResponse? touchResponse,
                              ) {
                                setState(() {
                                  // Touch handling logic can be added here if needed
                                });
                              },
                          handleBuiltInTouches: true,
                          getTouchedSpotIndicator:
                              (
                                LineChartBarData barData,
                                List<int> spotIndexes,
                              ) {
                                return spotIndexes.map((spotIndex) {
                                  return TouchedSpotIndicatorData(
                                    FlLine(
                                      color: barData.color,
                                      strokeWidth: 2,
                                      dashArray: [3, 3],
                                    ),
                                    FlDotData(
                                      getDotPainter:
                                          (spot, percent, barData, index) {
                                            return FlDotCirclePainter(
                                              radius: 6,
                                              color:
                                                  barData.color ?? Colors.grey,
                                              strokeWidth: 3,
                                              strokeColor: Colors.white,
                                            );
                                          },
                                    ),
                                  );
                                }).toList();
                              },
                        ),
                      ),
                    ),
                  ),
                ),

          // Time Frame Picker (direkt unter dem Chart)
          TimeFramePicker(
            selectedTimeFrame: _timeFrame,
            onChanged: (TimeFrame newTimeFrame) {
              setState(() {
                _timeFrame = newTimeFrame;
                _processData(); // Reprocess data with new time frame
              });
            },
          ),

          const Spacer(), // Push toggle button to bottom
          // Toggle Button (ganz unten)
          ScreenToggleButton(
            isChartScreen: true,
            onToggle: () {
              Navigator.pop(context); // Go back to home screen
            },
          ),

          const SizedBox(height: 16), // Small space at bottom
        ],
      ),
      floatingActionButton: EditEntriesFloatingButton(
        onDataChanged: _loadData, // Daten nach Bearbeitung neu laden
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
    );
  }

  Widget _buildLegendItem(String emoji, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          emoji,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
