import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/project_service.dart';

const List<String> _emojiList = [
  '😀', '😁', '😂', '😉', '😊', '😇', '🙂', '🙃', '😍', '😘',
  '😜', '🤪', '🤩', '😎', '🤓', '😴', '🙈', '🙉', '🙊', '💪',
  '🫡', '🤝', '👏', '👍', '👎', '💤', '🌞', '🌙', '⭐', '🔥',
  // (füge bei Bedarf mehr Emojis hinzu)
];

class EmojiPickerDialog extends StatefulWidget {
  const EmojiPickerDialog({super.key});

  @override
  State<EmojiPickerDialog> createState() => _EmojiPickerDialogState();
}

class _EmojiPickerDialogState extends State<EmojiPickerDialog> {
  String left = '🙈';
  String right = '💪';
  bool selectingLeft = true;
  final _projectService = ProjectService();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      left =
          prefs.getString(_projectService.getProjectKey('emoji_left')) ?? left;
      right =
          prefs.getString(_projectService.getProjectKey('emoji_right')) ??
          right;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_projectService.getProjectKey('emoji_left'), left);
    await prefs.setString(_projectService.getProjectKey('emoji_right'), right);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Emojis wählen'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: const CircleBorder(),
                        padding: const EdgeInsets.all(20),
                        backgroundColor: selectingLeft
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.primaryContainer,
                        side: selectingLeft
                            ? BorderSide(
                                color: Theme.of(context).colorScheme.primary,
                                width: 3,
                              )
                            : null,
                      ),
                      onPressed: () => setState(() => selectingLeft = true),
                      child: Text(
                        left,
                        style: TextStyle(
                          fontSize: 28,
                          color: selectingLeft ? Colors.white : null,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: const CircleBorder(),
                        padding: const EdgeInsets.all(20),
                        backgroundColor: !selectingLeft
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.primaryContainer,
                        side: !selectingLeft
                            ? BorderSide(
                                color: Theme.of(context).colorScheme.primary,
                                width: 3,
                              )
                            : null,
                      ),
                      onPressed: () => setState(() => selectingLeft = false),
                      child: Text(
                        right,
                        style: TextStyle(
                          fontSize: 28,
                          color: !selectingLeft ? Colors.white : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                shrinkWrap: true,
                itemCount: _emojiList.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                ),
                itemBuilder: (context, index) {
                  final e = _emojiList[index];
                  return InkWell(
                    onTap: () {
                      setState(() {
                        if (selectingLeft) {
                          left = e;
                        } else {
                          right = e;
                        }
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.all(6),
                      alignment: Alignment.center,
                      child: Text(e, style: const TextStyle(fontSize: 24)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Abbrechen'),
        ),
        ElevatedButton(
          onPressed: () async {
            await _save();
            if (mounted) {
              Navigator.of(context).pop({'left': left, 'right': right});
            }
          },
          child: const Text('Speichern'),
        ),
      ],
    );
  }
}
