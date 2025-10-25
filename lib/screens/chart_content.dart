import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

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
  final _projectService = ProjectService();

  @override
  void initState() {
    super.initState();
    _loadData();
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
      final period = _sortedPeriods[i];
      final clickCount = _aggregatedData[period]![button] ?? 0;

      double yValue;
      if (_projectService.showPercentageChart) {
        // Berechne Prozent relativ zur Summe beider Buttons in dieser Periode
        final button1Count = _aggregatedData[period]![1] ?? 0;
        final button2Count = _aggregatedData[period]![2] ?? 0;
        final totalCount = button1Count + button2Count;

        if (totalCount == 0) {
          yValue = 0.0;
        } else {
          yValue = (clickCount / totalCount) * 100.0;
        }
      } else {
        yValue = clickCount.toDouble();
      }

      spots.add(FlSpot(i.toDouble(), yValue));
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
    // Benutzerdefinierte Farben
    final button1Color = _projectService.leftColor;
    final button2Color = _projectService.rightColor;

    return Column(
      children: [
        // Legend
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem(_projectService.leftEmoji, button1Color),
              const SizedBox(width: 20),
              _buildLegendItem(_projectService.rightEmoji, button2Color),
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
                      maxY: _projectService.showPercentageChart
                          ? 100
                          : null, // 0-100% für Prozent-Modus
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: true,
                        drawHorizontalLine: true,
                        horizontalInterval: 1,
                        verticalInterval: _projectService.showPercentageChart
                            ? 25
                            : 1, // 25% Intervalle für Prozent-Modus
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
                            interval: _projectService.showPercentageChart
                                ? 25
                                : 1,
                            getTitlesWidget: (value, meta) {
                              final text = _projectService.showPercentageChart
                                  ? '${value.toInt()}%'
                                  : value.toInt().toString();
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Text(
                                  text,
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
                                  ? _projectService.leftEmoji
                                  : _projectService.rightEmoji;
                              final value = _projectService.showPercentageChart
                                  ? '${flSpot.y.toStringAsFixed(1)}%'
                                  : '${flSpot.y.toInt()}';
                              return LineTooltipItem(
                                '$emoji: $value',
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

        // Time Frame Picker mit Toggle Button - zentriert
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 6),
          child: Row(
            children: [
              // Dezenter Toggle Button links - feste Breite
              SizedBox(
                width: 50, // Feste Breite für beide Modi
                child: GestureDetector(
                  onTap: () async {
                    await _projectService.togglePercentageChart();
                    setState(() {
                      // Trigger UI update after toggling
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: Theme.of(context).colorScheme.surfaceContainer,
                    ),
                    child: Center(
                      child: Text(
                        _projectService.showPercentageChart ? '%' : '123',
                        style: TextStyle(
                          fontSize: _projectService.showPercentageChart
                              ? 16
                              : 14,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 21),
              // TimeFramePicker - zentriert
              Expanded(
                child: Center(
                  child: TimeFramePicker(
                    selectedTimeFrame: _timeFrame,
                    onChanged: (TimeFrame newTimeFrame) {
                      setState(() {
                        _timeFrame = newTimeFrame;
                        _processData();
                      });
                    },
                  ),
                ),
              ),
              // Spacing rechts für Symmetrie - gleiche Breite wie Toggle-Button
              const SizedBox(width: 71), // 50 (Toggle) + 16 (Spacing) = 66
            ],
          ),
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
