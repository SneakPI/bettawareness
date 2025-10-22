import 'package:flutter/material.dart';

import '../services/export_service.dart';
import '../widgets/emoji_picker_dialog.dart';
import 'info_screen.dart';
import 'main_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final exporter = ExportService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Einstellungen'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Always return to Main Screen regardless of where settings was accessed from
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const MainScreen()),
              (route) => false, // Remove all previous routes
            );
          },
        ),
      ),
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
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Emojis aktualisiert')),
                  );
                }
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
