import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/db_service.dart';
import '../services/project_service.dart';
import '../widgets/time_frame_picker.dart';

class ChartContent extends StatefulWidget {
  const ChartContent({super.key});

  @override
  State<ChartContent> createState() => _ChartContentState();
}

class _ChartContentState extends State<ChartContent> {
  List<Map<String, dynamic>> _rawData = [];
  final Map<String, Map<int, int>> _aggregatedData = {};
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
    _sortedPeriods.clear();

    for (final entry in _rawData) {
      final date = DateTime.parse(entry['date']);
      final button = entry['button'] as int;
      final period = _getPeriodString(date);

      _aggregatedData[period] ??= {};
      _aggregatedData[period]![button] =
          (_aggregatedData[period]![button] ?? 0) + 1;
    }

    _sortedPeriods = _aggregatedData.keys.toList()..sort();

    // Ensure all periods have entries for both buttons
    for (final period in _sortedPeriods) {
      _aggregatedData[period]![1] ??= 0;
      _aggregatedData[period]![2] ??= 0;
    }
  }

  String _getPeriodString(DateTime date) {
    switch (_timeFrame) {
      case TimeFrame.days:
        return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      case TimeFrame.weeks:
        final startOfWeek = date.subtract(Duration(days: date.weekday - 1));
        return '${startOfWeek.year}-${startOfWeek.month.toString().padLeft(2, '0')}-${startOfWeek.day.toString().padLeft(2, '0')}';
      case TimeFrame.months:
        return '${date.year}-${date.month.toString().padLeft(2, '0')}';
    }
  }

  List<FlSpot> _getDataPoints(int button) {
    final spots = <FlSpot>[];
    for (int i = 0; i < _sortedPeriods.length; i++) {
      final count = _aggregatedData[_sortedPeriods[i]]![button] ?? 0;
      spots.add(FlSpot(i.toDouble(), count.toDouble()));
    }
    return spots;
  }

  String _formatPeriodLabel(String periodString) {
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
  }

  int _getWeekNumber(DateTime date) {
    final startOfYear = DateTime(date.year, 1, 1);
    final dayOfYear = date.difference(startOfYear).inDays + 1;
    return ((dayOfYear - date.weekday + 10) / 7).floor();
  }

  @override
  Widget build(BuildContext context) {
    // Theme-basierte Farben
    final button1Color = Theme.of(context).colorScheme.primary;
    final button2Color = Theme.of(context).colorScheme.error;

    return Column(
      children: [
        // Legend
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem(_leftEmoji, button1Color),
              const SizedBox(width: 32),
              _buildLegendItem(_rightEmoji, button2Color),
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
                      minY: 0,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: true,
                        drawHorizontalLine: true,
                        horizontalInterval: 1,
                        verticalInterval: 1,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: Colors.grey.withValues(alpha: 0.3),
                          strokeWidth: 1,
                        ),
                        getDrawingVerticalLine: (value) => FlLine(
                          color: Colors.grey.withValues(alpha: 0.3),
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
                              if (index < 0 || index >= _sortedPeriods.length) {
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
                          color: Colors.grey.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: _getDataPoints(1),
                          isCurved: true,
                          color: button1Color,
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: button1Color.withValues(alpha: 0.1),
                          ),
                        ),
                        LineChartBarData(
                          spots: _getDataPoints(2),
                          isCurved: true,
                          color: button2Color,
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: button2Color.withValues(alpha: 0.1),
                          ),
                        ),
                      ],
                      lineTouchData: LineTouchData(
                        enabled: true,
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                            return touchedBarSpots.map((barSpot) {
                              final flSpot = barSpot;
                              final emoji = barSpot.barIndex == 0
                                  ? _leftEmoji
                                  : _rightEmoji;
                              return LineTooltipItem(
                                '$emoji: ${flSpot.y.toInt()}',
                                TextStyle(
                                  color: barSpot.bar.color,
                                  fontWeight: FontWeight.bold,
                                ),
                              );
                            }).toList();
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
                      ),
                    ),
                  ),
                ),
              ),

        // Time Frame Picker
        TimeFramePicker(
          selectedTimeFrame: _timeFrame,
          onChanged: (TimeFrame newTimeFrame) {
            setState(() {
              _timeFrame = newTimeFrame;
              _processData();
            });
          },
        ),

        const SizedBox(height: 16),
      ],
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
