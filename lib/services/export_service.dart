import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../constants/app_constants.dart';
import '../services/db_service.dart';
import '../services/project_service.dart';
import '../utils/app_dialogs.dart';
import '../utils/extensions.dart';

/// Available export formats
enum ExportFormat { csv, json }

/// Service responsible for exporting data in various formats
class ExportService {
  // Singleton pattern for better resource management
  static final ExportService _instance = ExportService._internal();
  factory ExportService() => _instance;
  ExportService._internal();

  final _projectService = ProjectService();

  /// Export data as CSV with progress indication
  Future<void> exportCsvWithProgress(BuildContext context) async {
    await _exportWithProgress(context, ExportFormat.csv);
  }

  /// Export data as JSON with progress indication
  Future<void> exportJsonWithProgress(BuildContext context) async {
    await _exportWithProgress(context, ExportFormat.json);
  }

  /// Internal method to handle export with progress indication
  Future<void> _exportWithProgress(
    BuildContext context,
    ExportFormat format,
  ) async {
    if (!context.mounted) return;

    try {
      // Show loading dialog
      AppDialogs.showLoadingDialog(context, message: 'Exportiere Daten...');

      // Get data from database
      final rows = await _getExportData();
      if (rows.isEmpty) {
        if (context.mounted) {
          context.pop(); // Close loading dialog
          context.showErrorSnackBar('Keine Daten zum Exportieren gefunden');
        }
        return;
      }

      // Export based on format
      final file = await _createExportFile(rows, format);

      if (context.mounted) {
        context.pop(); // Close loading dialog

        // Share the file
        final projectName = ProjectService().currentProject;
        await Share.shareXFiles([
          XFile(file.path),
        ], text: '$projectName Export - ${_getFormatName(format)}');

        if (context.mounted) {
          context.showSuccessSnackBar(
            '${rows.length} Einträge erfolgreich exportiert',
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        context.pop(); // Close loading dialog
        context.showErrorSnackBar('Export fehlgeschlagen: $e');
      }
    }
  }

  /// Get data from database with fallback
  Future<List<Map<String, dynamic>>> _getExportData() async {
    try {
      return await DatabaseService.instance.getLogs();
    } catch (e) {
      // Fallback to old method
      return await DatabaseService.instance.getAllClicks();
    }
  }

  /// Create export file based on format
  Future<File> _createExportFile(
    List<Map<String, dynamic>> data,
    ExportFormat format,
  ) async {
    final directory = await getTemporaryDirectory();
    final timestamp = DateTime.now().toDateString();
    final projectName = _projectService.currentProject.replaceAll(' ', '_');

    final fileName =
        'bettawareness_${projectName}_$timestamp.${_getFileExtension(format)}';
    final file = File('${directory.path}/$fileName');

    switch (format) {
      case ExportFormat.csv:
        await _writeCsvFile(file, data);
        break;
      case ExportFormat.json:
        await _writeJsonFile(file, data);
        break;
    }

    return file;
  }

  /// Write data to CSV file
  Future<void> _writeCsvFile(File file, List<Map<String, dynamic>> data) async {
    if (data.isEmpty) return;

    // Build CSV with proper headers and data formatting
    final csvRows = <List<String>>[
      ['Datum', 'Uhrzeit', 'Button'], // Headers
    ];

    for (final row in data) {
      String date, time;

      // Handle both old and new database formats
      if (row.containsKey('date') && row.containsKey('time')) {
        date = row['date']?.toString() ?? 'Unknown';
        time = row['time']?.toString() ?? 'Unknown';
      } else if (row.containsKey('timestamp')) {
        try {
          final timestamp = DateTime.parse(row['timestamp'].toString());
          date = timestamp.toDateString();
          time = timestamp.toTimeString();
        } catch (e) {
          date = 'Unknown';
          time = 'Unknown';
        }
      } else {
        date = 'Unknown';
        time = 'Unknown';
      }

      final buttonNum = row['button'] as int? ?? 0;
      final button = buttonNum == 1 ? 'Button 1' : 'Button 2';
      csvRows.add([date, time, button]);
    }

    final csvString = const ListToCsvConverter().convert(csvRows);
    await file.writeAsString(csvString);
  }

  /// Write data to JSON file
  Future<void> _writeJsonFile(
    File file,
    List<Map<String, dynamic>> data,
  ) async {
    final exportData = {
      'exportDate': DateTime.now().toIso8601String(),
      'project': _projectService.currentProject,
      'version': AppConstants.appVersion,
      'entries': data,
    };

    final jsonString = const JsonEncoder.withIndent('  ').convert(exportData);
    await file.writeAsString(jsonString);
  }

  /// Get file extension for format
  String _getFileExtension(ExportFormat format) {
    switch (format) {
      case ExportFormat.csv:
        return 'csv';
      case ExportFormat.json:
        return 'json';
    }
  }

  /// Get human-readable format name
  String _getFormatName(ExportFormat format) {
    switch (format) {
      case ExportFormat.csv:
        return 'CSV';
      case ExportFormat.json:
        return 'JSON';
    }
  }
}
