import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../services/db_service.dart';

class ExportService {
  final DateFormat _dateFmt = DateFormat('yyyy-MM-dd');
  final DateFormat _timeFmt = DateFormat('HH:mm:ss');

  Future<void> exportCsvWithProgress(BuildContext context) async {
    final start = DateTime.now();
    // Show a modal dialog that looks like a persistent toast
    // Using showDialog with barrierDismissible: false
    bool dismissed = false;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return _ExportProgressDialog();
      },
    );

    // Do export work
    final db = DatabaseService.instance;
    final rows = await db.getAllClicks();

    // Build CSV rows
    List<List<String>> csvRows = [
      ['Datum', 'Uhrzeit', 'Button'],
    ];

    for (var r in rows) {
      final ts = DateTime.parse(r['timestamp'] as String);
      final date = _dateFmt.format(ts);
      final time = _timeFmt.format(ts);
      final button = (r['button'] == 1) ? 'Button 1' : 'Button 2';
      csvRows.add([date, time, button]);
    }

    final csvData = const ListToCsvConverter().convert(csvRows);

    // write to temp file
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/bettawareness_export_${DateTime.now().millisecondsSinceEpoch}.csv',
    );
    await file.writeAsString(csvData);

    // Ensure at least 1s visible
    final elapsed = DateTime.now().difference(start);
    if (elapsed < const Duration(seconds: 1)) {
      await Future.delayed(const Duration(seconds: 1) - elapsed);
    }

    // Fade out 0.5s by waiting then pop the dialog after 0.5s.
    await Future.delayed(const Duration(milliseconds: 500));
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(); // remove progress dialog
      dismissed = true;
    }

    // Trigger share sheet
    try {
      final xfile = XFile(file.path);
      await Share.shareXFiles([xfile], text: 'Bettawareness Export');
      // If user cancels sharing, we cannot detect reliably on Android the cancel event,
      // so we try to delete the file afterwards to avoid keeping temp files.
    } catch (e) {
      // ignore
    } finally {
      // delete the temporary file (sharing copies or moves may already have taken place)
      if (await file.exists()) {
        try {
          await file.delete();
        } catch (_) {}
      }
    }

    // close dialog if still open (safety)
    if (!dismissed && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }
}

class _ExportProgressDialog extends StatefulWidget {
  @override
  State<_ExportProgressDialog> createState() => _ExportProgressDialogState();
}

class _ExportProgressDialogState extends State<_ExportProgressDialog>
    with SingleTickerProviderStateMixin {
  double _opacity = 1.0;

  @override
  void initState() {
    super.initState();
    // nothing to do, parent controls the timing
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          width: 240,
          height: 100,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text(
                'Daten werden exportiert',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
