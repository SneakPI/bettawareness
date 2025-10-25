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

class _ChartContentState extends State<ChartContent>
    with AutomaticKeepAliveClientMixin {
  List<Map<String, dynamic>> _rawData = [];
  final Map<String, Map<int, int>> _aggregatedData = {};
  List<String> _sortedPeriods = [];
  TimeFrame _timeFrame = TimeFrame.days;
  final _projectService = ProjectService();

  // Pagination state
  int _currentPage = 0;
  final Map<int, List<String>> _pageCache = {}; // Cache für Zeitfenster
  bool _isLoading = false;
  bool _canNavigateBack = false;
  bool _canNavigateForward = false;

  // Page sizes für verschiedene TimeFrames
  int get _pageSize {
    switch (_timeFrame) {
      case TimeFrame.days:
        return 14;
      case TimeFrame.weeks:
        return 13;
      case TimeFrame.months:
        return 12;
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didUpdateWidget(ChartContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadData(); // Reload data when widget updates
  }

  // Öffentliche Methode zum manuellen Neu-Laden der Daten
  void refreshData() {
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

    // Verarbeite alle Rohdaten zu aggregierten Perioden
    final allPeriods = <String>{};
    for (final entry in _rawData) {
      final date = DateTime.parse(entry['date']);
      final button = entry['button'] as int;
      final period = _getPeriodString(date);

      _aggregatedData[period] ??= {};
      _aggregatedData[period]![button] =
          (_aggregatedData[period]![button] ?? 0) + 1;
      allPeriods.add(period);
    }

    // Sortiere alle verfügbaren Perioden
    final sortedAllPeriods = allPeriods.toList()..sort();

    // Berechne aktuelle Seite und sichtbare Perioden
    _calculatePagedPeriods(sortedAllPeriods);

    // Ensure all visible periods have entries for both buttons
    for (final period in _sortedPeriods) {
      _aggregatedData[period]![1] ??= 0;
      _aggregatedData[period]![2] ??= 0;
    }
  }

  void _calculatePagedPeriods(List<String> allPeriods) {
    if (allPeriods.isEmpty) {
      _sortedPeriods = [];
      _canNavigateBack = false;
      _canNavigateForward = false;
      return;
    }

    final totalPeriods = allPeriods.length;

    // Edge-Case: Wenn weniger Daten als pageSize vorhanden sind
    if (totalPeriods <= _pageSize) {
      // Zeige alles verfügbare und deaktiviere Navigation komplett
      _sortedPeriods = allPeriods;
      _canNavigateBack = false;
      _canNavigateForward = false;
      _currentPage = 0; // Reset auf erste Seite
      return;
    }

    // Berechne maximale Anzahl von Seiten
    final maxPages = ((totalPeriods - 1) / _pageSize).floor();

    // Stelle sicher, dass _currentPage im gültigen Bereich ist
    _currentPage = _currentPage.clamp(0, maxPages);

    // Genug Daten: Berechne sliding window von hinten (neueste zuerst)
    final requestedStart = totalPeriods - (_currentPage + 1) * _pageSize;
    int windowStart, windowEnd;

    if (requestedStart < 0) {
      // Edge-Case: Am Ende der Daten angekommen
      // Zeige die letzten _pageSize Items
      windowStart = 0;
      windowEnd = _pageSize;
    } else {
      // Normaler Fall: Vollständiges Fenster
      windowStart = requestedStart;
      windowEnd = requestedStart + _pageSize;
    }

    // Navigation-Möglichkeiten berechnen
    _canNavigateForward = _currentPage > 0; // Zu neueren Daten möglich
    _canNavigateBack = _currentPage < maxPages; // Zu älteren Daten möglich

    // Extrahiere sichtbare Perioden
    _sortedPeriods = allPeriods.sublist(windowStart, windowEnd);
  }

  void _navigateBack() {
    if (_canNavigateBack && !_isLoading) {
      setState(() {
        _currentPage++;
        _processData();
      });
    }
  }

  void _navigateForward() {
    if (_canNavigateForward && !_isLoading) {
      setState(() {
        _currentPage--;
        _processData();
      });
    }
  }

  double _calculateYAxisInterval() {
    if (_projectService.showPercentageChart) {
      // Für Prozent-Modus: 0-100%, max 20 Linien
      return 5.0; // 20 Linien (0, 5, 10, 15, ..., 100)
    } else {
      // Für absolute Werte: Berechne Max-Wert und teile durch max. 20
      double maxValue = 0;
      for (final period in _sortedPeriods) {
        final button1Count = _aggregatedData[period]?[1] ?? 0;
        final button2Count = _aggregatedData[period]?[2] ?? 0;
        maxValue = [
          maxValue,
          button1Count.toDouble(),
          button2Count.toDouble(),
        ].reduce((a, b) => a > b ? a : b);
      }

      if (maxValue == 0) return 1.0;

      // Berechne ein sinnvolles Intervall für max. 20 Linien
      final targetLines = 20;
      final rawInterval = maxValue / targetLines;

      // Runde auf "schöne" Zahlen (1, 2, 5, 10, 20, 50, 100, etc.)
      if (rawInterval <= 1) return 1.0;
      if (rawInterval <= 2) return 2.0;
      if (rawInterval <= 5) return 5.0;
      if (rawInterval <= 10) return 10.0;
      if (rawInterval <= 20) return 20.0;
      if (rawInterval <= 50) return 50.0;
      if (rawInterval <= 100) return 100.0;

      // Für sehr große Werte
      return (rawInterval / 100).ceil() * 100.0;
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
          final percentage = (clickCount / totalCount) * 100.0;

          // Für gestapeltes Diagramm: Button 2 wird auf Button 1 gestapelt
          if (button == 2) {
            final button1Percentage = (button1Count / totalCount) * 100.0;
            yValue = button1Percentage + percentage;
          } else {
            yValue = percentage;
          }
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
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    // Benutzerdefinierte Farben
    final button1Color = _projectService.leftColor;
    final button2Color = _projectService.rightColor;

    return Column(
      children: [
        // Legend
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            //mainAxisAlignment: MainAxisAlignment.center,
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
                      color: Theme.of(context).colorScheme.primaryContainer,
                    ),
                    child: Center(
                      child: Text(
                        _projectService.showPercentageChart ? '%' : '123',
                        style: TextStyle(
                          fontSize: _projectService.showPercentageChart
                              ? 16
                              : 14,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(
                            context,
                          ).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 80),
              const SizedBox(width: 21),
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
                          ? 100.0 // Exakt 100% für saubere 5er-Intervalle
                          : null, // Automatisch für absolute Werte
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: true,
                        drawHorizontalLine: true,
                        horizontalInterval: 1, // X-Achse: Jeder Tag/Woche/Monat
                        verticalInterval: _projectService.showPercentageChart
                            ? 5.0 // Prozent: Alle 5% eine Linie (0%, 5%, 10%, ..., 100%)
                            : _calculateYAxisInterval(), // Absolut: Intelligentes Intervall
                        checkToShowHorizontalLine: (value) {
                          // Explizite Kontrolle über horizontale Linien
                          if (_projectService.showPercentageChart) {
                            // Nur bei 0%, 5%, 10%, 15%, ..., 100% eine Linie
                            return value % 5 == 0;
                          } else {
                            // Für absolute Werte: Jede Linie nach unserem Intervall
                            final interval = _calculateYAxisInterval();
                            return value % interval == 0;
                          }
                        },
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
                                child: Transform.rotate(
                                  angle: -1.5708, // -90 degrees in Radians
                                  child: Text(
                                    _formatPeriodLabel(_sortedPeriods[index]),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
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
                            interval: _calculateYAxisInterval(),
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
              // Navigation Zurück Button
              _buildNavigationButton(
                icon: Icons.chevron_left,
                onTap: _canNavigateBack ? _navigateBack : null,
              ),
              //const SizedBox(width: 6),

              // TimeFramePicker - zentriert
              Expanded(
                child: Center(
                  child: TimeFramePicker(
                    selectedTimeFrame: _timeFrame,
                    onChanged: (TimeFrame newTimeFrame) {
                      setState(() {
                        _timeFrame = newTimeFrame;
                        _currentPage = 0; // Reset zu neuesten Daten
                        _processData();
                      });
                    },
                  ),
                ),
              ),

              //const SizedBox(width: 6),
              // Navigation Vorwärts Button
              _buildNavigationButton(
                icon: Icons.chevron_right,
                onTap: _canNavigateForward ? _navigateForward : null,
              ),

              const SizedBox(width: 60),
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

  Widget _buildNavigationButton({
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    final isEnabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isEnabled
                ? Theme.of(context).colorScheme.outline.withValues(alpha: 0.2)
                : Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          ),
          color: isEnabled
              ? Colors.transparent
              : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
        ),
        child: Icon(
          icon,
          size: 24,
          color: isEnabled
              ? Theme.of(context).colorScheme.onSurface
              : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}
