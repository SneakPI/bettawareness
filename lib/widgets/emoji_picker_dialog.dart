import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../services/project_service.dart';

class EmojiPickerDialog extends StatefulWidget {
  const EmojiPickerDialog({super.key});

  @override
  State<EmojiPickerDialog> createState() => _EmojiPickerDialogState();
}

class _EmojiPickerDialogState extends State<EmojiPickerDialog> {
  final _projectService = ProjectService();
  final _leftEmojiController = TextEditingController();
  final _rightEmojiController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _leftEmojiController.dispose();
    _rightEmojiController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _leftEmojiController.text = _projectService.leftEmoji;
      _rightEmojiController.text = _projectService.rightEmoji;
    });
  }

  Future<void> _save() async {
    await _projectService.saveProjectSettings(
      leftEmoji: _leftEmojiController.text.isNotEmpty
          ? _leftEmojiController.text
          : null,
      rightEmoji: _rightEmojiController.text.isNotEmpty
          ? _rightEmojiController.text
          : null,
    );
  }

  Future<void> _showColorPicker(Color currentColor) async {
    Color dialogPickerColor = currentColor;

    final Color? pickedColor = await showDialog<Color>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Farbe wählen'),
          content: SingleChildScrollView(
            child: ColorPicker(
              color: dialogPickerColor,
              onColorChanged: (Color color) {
                dialogPickerColor = color;
              },
              pickersEnabled: const {
                ColorPickerType.both: false,
                ColorPickerType.primary: true,
                ColorPickerType.accent: false,
                ColorPickerType.bw: false,
                ColorPickerType.custom: false,
                ColorPickerType.wheel: true, // Farbrad aktiviert
              },
              pickerTypeLabels: const {
                ColorPickerType.primary: 'Material',
                ColorPickerType.wheel: 'Farbrad',
              },
              width: 44,
              height: 44,
              borderRadius: 22,
              enableShadesSelection: true, // Nuancen deaktiviert
              showColorCode: true, // Hex-Code anzeigen
              colorCodeHasColor: true, // Hex-Code mit Farbe
              showColorName: false,
              showMaterialName: false,
              colorCodeReadOnly: false, // Hex-Code editierbar
              enableOpacity: false, // Transparenz deaktiviert
              copyPasteBehavior: const ColorPickerCopyPasteBehavior(
                parseShortHexCode: true,
              ),
              showRecentColors: true,
              maxRecentColors: 8,
              heading: const Text('Farbe auswählen'),
              subheading: const Text('Nuance wählen'),
              wheelSubheading: const Text('Hellligkeit wählen'),
              recentColorsSubheading: const Text('Zuletzt verwendet'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Abbrechen'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(dialogPickerColor),
              child: const Text('Auswählen'),
            ),
          ],
        );
      },
    );

    if (pickedColor != null) {
      if (currentColor == _projectService.leftColor) {
        await _projectService.saveProjectSettings(leftColor: pickedColor);
      } else {
        await _projectService.saveProjectSettings(rightColor: pickedColor);
      }
      setState(() {}); // Refresh UI
    }
  }

  Future<void> _resetToDefaults() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Standardeinstellungen laden'),
        content: const Text(
          'Möchten Sie wirklich die Original-Emojis und -farben laden?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Standards laden'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _projectService.resetProjectSettingsToDefaults();
      setState(() {
        _leftEmojiController.text = AppConstants.defaultLeftEmoji;
        _rightEmojiController.text = AppConstants.defaultRightEmoji;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Emojis und Farben anpassen'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Vorschau-Bereich (ohne Rahmen, nur Whitespace)
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Button 1
                Column(
                  children: [
                    CircleAvatar(
                      backgroundColor: _projectService.leftColor,
                      radius: 42,
                      child: Text(
                        _leftEmojiController.text.isNotEmpty
                            ? _leftEmojiController.text
                            : _projectService.leftEmoji,
                        style: const TextStyle(fontSize: 42),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Button 1',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 32),
                // Button 2
                Column(
                  children: [
                    CircleAvatar(
                      backgroundColor: _projectService.rightColor,
                      radius: 42,
                      child: Text(
                        _rightEmojiController.text.isNotEmpty
                            ? _rightEmojiController.text
                            : _projectService.rightEmoji,
                        style: const TextStyle(fontSize: 42),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Button 2',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                // Button 1 Einstellungen
                Expanded(
                  child: _buildButtonSetting(
                    controller: _leftEmojiController,
                    color: _projectService.leftColor,
                  ),
                ),
                const SizedBox(width: 32),
                // Button 2 Einstellungen
                Expanded(
                  child: _buildButtonSetting(
                    controller: _rightEmojiController,
                    color: _projectService.rightColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 42),
            // Reset Button (einfacher TextButton)
            TextButton(
              onPressed: _resetToDefaults,
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
              child: const Text('Standardkonfiguration laden'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Abbrechen'),
        ),
        ElevatedButton(
          onPressed: () async {
            await _save();
            if (mounted) {
              Navigator.of(context).pop(true);
            }
          },
          child: const Text('Speichern'),
        ),
      ],
    );
  }

  Widget _buildButtonSetting({
    required TextEditingController controller,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        // Farbpicker und Emoji Eingabefeld (getauscht)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Farbpicker zuerst
            GestureDetector(
              onTap: () => _showColorPicker(color),
              child: Container(
                width: 50,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.grey, width: 1),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Emoji Eingabefeld danach
            SizedBox(
              width: 50,
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 2,
                  ),
                ),
                maxLength: 1,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24),
                onTap: () {
                  // Text komplett markieren beim Fokus
                  controller.selection = TextSelection(
                    baseOffset: 0,
                    extentOffset: controller.text.length,
                  );
                },
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    // Tastatur schließen sobald ein Zeichen eingegeben wurde
                    FocusScope.of(context).unfocus();
                  }
                  setState(() {});
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
