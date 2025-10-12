import 'package:flutter/material.dart';

enum TimeFrame { days, weeks, months }

class TimeFramePicker extends StatelessWidget {
  final TimeFrame selectedTimeFrame;
  final Function(TimeFrame) onChanged;

  const TimeFramePicker({
    super.key,
    required this.selectedTimeFrame,
    required this.onChanged,
  });

  String _getTimeFrameLabel(TimeFrame timeFrame) {
    switch (timeFrame) {
      case TimeFrame.days:
        return 'Tage';
      case TimeFrame.weeks:
        return 'Wochen';
      case TimeFrame.months:
        return 'Monate';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: () => _showTimeFramePicker(context),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.calendar_today, size: 20, color: Colors.grey.shade600),
              const SizedBox(width: 8),
              Text(
                _getTimeFrameLabel(selectedTimeFrame),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_drop_down, color: Colors.grey.shade600),
            ],
          ),
        ),
      ),
    );
  }

  void _showTimeFramePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                child: const Text(
                  'Zeitraum wählen',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              ...TimeFrame.values.map((timeFrame) {
                return ListTile(
                  leading: Icon(
                    _getTimeFrameIcon(timeFrame),
                    color: selectedTimeFrame == timeFrame
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.shade600,
                  ),
                  title: Text(
                    _getTimeFrameLabel(timeFrame),
                    style: TextStyle(
                      fontWeight: selectedTimeFrame == timeFrame
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: selectedTimeFrame == timeFrame
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  trailing: selectedTimeFrame == timeFrame
                      ? Icon(
                          Icons.check,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () {
                    Navigator.pop(context);
                    onChanged(timeFrame);
                  },
                );
              }).toList(),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  IconData _getTimeFrameIcon(TimeFrame timeFrame) {
    switch (timeFrame) {
      case TimeFrame.days:
        return Icons.today;
      case TimeFrame.weeks:
        return Icons.view_week;
      case TimeFrame.months:
        return Icons.calendar_month;
    }
  }
}
