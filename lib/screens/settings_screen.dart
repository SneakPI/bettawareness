import 'package:flutter/material.dart';

import '../services/export_service.dart';
import '../widgets/emoji_picker_dialog.dart';
import 'info_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final exporter = ExportService();

    return Scaffold(
      appBar: AppBar(title: const Text('Einstellungen')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Daten exportieren'),
            onTap: () async {
              // show export progress and share flow
              await exporter.exportCsvWithProgress(context);
            },
          ),
          ListTile(
            title: const Text('Emojis wählen'),
            subtitle: const Text('Wähle Emoji für Button 1 & 2'),
            onTap: () async {
              // open emoji picker for Button 1
              final result = await showDialog<Map<String, String>>(
                context: context,
                builder: (ctx) => const EmojiPickerDialog(),
              );
              if (result != null) {
                // nothing else needed; emoji stored by picker
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Emojis aktualisiert')),
                );
              }
            },
          ),
          ListTile(
            title: const Text('Infos zur App'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InfoScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
