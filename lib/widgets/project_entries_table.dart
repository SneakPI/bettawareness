import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../services/db_service.dart';
import '../utils/app_dialogs.dart';
import '../utils/extensions.dart';

class ProjectEntriesTable extends StatefulWidget {
  const ProjectEntriesTable({super.key});

  @override
  State<ProjectEntriesTable> createState() => _ProjectEntriesTableState();
}

class _ProjectEntriesTableState extends State<ProjectEntriesTable> {
  // Use constants from AppConstants for consistency
  static const double _checkboxWidth = AppConstants.checkboxWidth;
  static const double _dateWidth = AppConstants.dateColumnWidth;
  static const double _timeWidth = AppConstants.timeColumnWidth;
  static const double _buttonWidth = AppConstants.buttonColumnWidth;
  static const double _horizontalPadding = AppConstants.tableHorizontalPadding;

  List<Map<String, dynamic>> _entries = [];
  Set<int> _selectedEntries = <int>{};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  /// Sortiert Einträge nach Datum und Zeit in absteigender Reihenfolge (neueste zuerst)
  List<Map<String, dynamic>> _sortEntriesDescending(
    List<Map<String, dynamic>> entries,
  ) {
    // Erstelle eine Kopie der Liste, da die ursprüngliche read-only sein könnte
    final sortableEntries = List<Map<String, dynamic>>.from(entries);
    sortableEntries.sort((a, b) {
      final dateA = a['date'] as String;
      final timeA = a['time'] as String;
      final dateB = b['date'] as String;
      final timeB = b['time'] as String;

      // Kombiniere Datum und Zeit für Vergleich
      final dateTimeA = DateTime.parse('$dateA $timeA');
      final dateTimeB = DateTime.parse('$dateB $timeB');

      // Absteigend sortieren (neueste zuerst)
      return dateTimeB.compareTo(dateTimeA);
    });
    return sortableEntries;
  }

  Future<void> _loadEntries() async {
    try {
      final entries = await DatabaseService.instance.getLogs();
      if (mounted) {
        setState(() {
          _entries = _sortEntriesDescending(entries);
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
        });
        context.showErrorSnackBar('Fehler beim Laden der Einträge: $e');
      }
    }
  }

  Future<void> _editSelectedEntries() async {
    if (_selectedEntries.isEmpty) return;

    final selectedEntryMaps = _entries
        .where((entry) => _selectedEntries.contains(entry['id']))
        .toList();

    if (selectedEntryMaps.length == 1) {
      // Single entry editing
      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) => _EditEntryDialog(entry: selectedEntryMaps.first),
      );
      if (result != null) {
        await DatabaseService.instance.updateEntry(
          selectedEntryMaps.first['id'],
          result['date'],
          result['time'],
          result['button'],
        );
        setState(() => _selectedEntries.clear());
        await _loadEntries();
      }
    } else {
      // Multi-entry editing
      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) => _BulkEditDialog(entries: selectedEntryMaps),
      );
      if (result != null) {
        for (final entry in selectedEntryMaps) {
          await DatabaseService.instance.updateEntry(
            entry['id'],
            result['date'] ?? entry['date'],
            result['time'] ?? entry['time'],
            result['button'] ?? entry['button'],
          );
        }
        setState(() => _selectedEntries.clear());
        await _loadEntries();
      }
    }
  }

  Future<void> _deleteSelectedEntries() async {
    if (_selectedEntries.isEmpty) return;

    final confirm = await AppDialogs.showConfirmationDialog(
      context: context,
      title: _selectedEntries.length == 1
          ? 'Eintrag löschen'
          : '${_selectedEntries.length} Einträge löschen',
      content: _selectedEntries.length == 1
          ? 'Diesen Eintrag wirklich löschen?'
          : 'Diese ${_selectedEntries.length} Einträge wirklich löschen?',
      confirmText: 'Löschen',
      isDangerous: true,
    );

    if (confirm) {
      final selectedCount = _selectedEntries.length;
      try {
        for (final id in _selectedEntries) {
          await DatabaseService.instance.deleteEntry(id);
        }
        setState(() => _selectedEntries.clear());
        await _loadEntries();

        if (mounted) {
          context.showSuccessSnackBar(
            '$selectedCount Einträge erfolgreich gelöscht',
          );
        }
      } catch (e) {
        if (mounted) {
          context.showErrorSnackBar('Fehler beim Löschen der Einträge: $e');
        }
      }
    }
  }

  void _toggleSelection(int id) {
    setState(() {
      if (_selectedEntries.contains(id)) {
        _selectedEntries.remove(id);
      } else {
        _selectedEntries.add(id);
      }
    });
  }

  void _selectAll() {
    setState(() {
      if (_selectedEntries.length == _entries.length) {
        _selectedEntries.clear();
      } else {
        _selectedEntries = _entries.map((e) => e['id'] as int).toSet();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool hasSelection = _selectedEntries.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          hasSelection
              ? '${_selectedEntries.length} ausgewählt'
              : 'Einträge bearbeiten',
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: hasSelection ? _editSelectedEntries : null,
            tooltip: 'Bearbeiten',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: hasSelection ? _deleteSelectedEntries : null,
            tooltip: 'Löschen',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _entries.isEmpty
          ? const Center(
              child: Text(
                'Keine Einträge für dieses Projekt.',
                style: TextStyle(fontSize: 16),
              ),
            )
          : Column(
              children: [
                // Fixed header with custom checkbox
                Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    border: Border(
                      bottom: BorderSide(
                        color: Theme.of(context).dividerColor,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Master Checkbox
                      SizedBox(
                        width: _checkboxWidth,
                        child: Checkbox(
                          value:
                              _entries.isNotEmpty &&
                                  _selectedEntries.length == _entries.length
                              ? true
                              : _selectedEntries.isNotEmpty
                              ? null
                              : false,
                          tristate: true,
                          onChanged: _entries.isNotEmpty
                              ? (_) => _selectAll()
                              : null,
                        ),
                      ),
                      // Column Headers - using constants for consistent sizing
                      SizedBox(
                        width: _dateWidth,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: _horizontalPadding,
                          ),
                          child: Text(
                            'Datum',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: _timeWidth,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: _horizontalPadding,
                          ),
                          child: Text(
                            'Uhrzeit',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: _buttonWidth,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: _horizontalPadding,
                          ),
                          child: Text(
                            'Button',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Scrollable content with matching layout
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: _entries.map((entry) {
                          final id = entry['id'] as int;
                          final isSelected = _selectedEntries.contains(id);
                          return GestureDetector(
                            onTap: () => _toggleSelection(id),
                            child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Theme.of(context)
                                          .colorScheme
                                          .primaryContainer
                                          .withValues(alpha: 0.3)
                                    : null,
                                border: Border(
                                  bottom: BorderSide(
                                    color: Theme.of(
                                      context,
                                    ).dividerColor.withValues(alpha: 0.5),
                                    width: 0.5,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Checkbox - using constant width
                                  SizedBox(
                                    width: _checkboxWidth,
                                    child: Checkbox(
                                      value: isSelected,
                                      onChanged: (_) => _toggleSelection(id),
                                    ),
                                  ),
                                  // Data cells - using constant widths and padding
                                  SizedBox(
                                    width: _dateWidth,
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: _horizontalPadding,
                                      ),
                                      child: Text(entry['date'] ?? ''),
                                    ),
                                  ),
                                  SizedBox(
                                    width: _timeWidth,
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: _horizontalPadding,
                                      ),
                                      child: Text(entry['time'] ?? ''),
                                    ),
                                  ),
                                  SizedBox(
                                    width: _buttonWidth,
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: _horizontalPadding,
                                      ),
                                      child: Text(
                                        entry['button']?.toString() ?? '',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _BulkEditDialog extends StatefulWidget {
  final List<Map<String, dynamic>> entries;
  const _BulkEditDialog({required this.entries});

  @override
  State<_BulkEditDialog> createState() => _BulkEditDialogState();
}

class _BulkEditDialogState extends State<_BulkEditDialog> {
  DateTime? _date;
  TimeOfDay? _time;
  int? _button;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.entries.length} Einträge bearbeiten'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Nur geänderte Felder werden übernommen:'),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => _date = picked);
                  },
                  child: Text(
                    _date != null
                        ? 'Datum: ${_date!.toLocal().toString().split(' ')[0]}'
                        : 'Datum ändern',
                  ),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (picked != null) setState(() => _time = picked);
                  },
                  child: Text(
                    _time != null
                        ? 'Uhrzeit: ${_time!.format(context)}'
                        : 'Uhrzeit ändern',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ChoiceChip(
                label: const Text('Button 1'),
                selected: _button == 1,
                onSelected: (_) =>
                    setState(() => _button = _button == 1 ? null : 1),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Button 2'),
                selected: _button == 2,
                onSelected: (_) =>
                    setState(() => _button = _button == 2 ? null : 2),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        ElevatedButton(
          onPressed: () {
            final result = <String, dynamic>{};
            if (_date != null) {
              result['date'] = _date!.toIso8601String().split('T')[0];
            }
            if (_time != null) {
              result['time'] =
                  '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}:00';
            }
            if (_button != null) {
              result['button'] = _button;
            }
            Navigator.pop(context, result);
          },
          child: const Text('Speichern'),
        ),
      ],
    );
  }
}

class _EditEntryDialog extends StatefulWidget {
  final Map<String, dynamic> entry;
  const _EditEntryDialog({required this.entry});

  @override
  State<_EditEntryDialog> createState() => _EditEntryDialogState();
}

class _EditEntryDialogState extends State<_EditEntryDialog> {
  late DateTime _date;
  late TimeOfDay _time;
  late int _button;

  @override
  void initState() {
    super.initState();
    _date = DateTime.parse(widget.entry['date']);
    final timeParts = widget.entry['time'].split(':');
    _time = TimeOfDay(
      hour: int.parse(timeParts[0]),
      minute: int.parse(timeParts[1]),
    );
    _button = widget.entry['button'];
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Eintrag bearbeiten'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => _date = picked);
                  },
                  child: Text(
                    'Datum: ${_date.toLocal().toString().split(' ')[0]}',
                  ),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: _time,
                    );
                    if (picked != null) setState(() => _time = picked);
                  },
                  child: Text('Uhrzeit: ${_time.format(context)}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ChoiceChip(
                label: const Text('Button 1'),
                selected: _button == 1,
                onSelected: (_) => setState(() => _button = 1),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Button 2'),
                selected: _button == 2,
                onSelected: (_) => setState(() => _button = 2),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        ElevatedButton(
          onPressed: () {
            final timeString =
                '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}:00';
            Navigator.pop(context, {
              'date': _date.toIso8601String().split('T')[0],
              'time': timeString,
              'button': _button,
            });
          },
          child: const Text('Speichern'),
        ),
      ],
    );
  }
}
