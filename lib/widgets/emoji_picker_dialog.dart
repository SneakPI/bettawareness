import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      left = prefs.getString('emoji_left') ?? left;
      right = prefs.getString('emoji_right') ?? right;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('emoji_left', left);
    await prefs.setString('emoji_right', right);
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
                ChoiceChip(
                  label: Text(
                    'Button 1: $left',
                    style: const TextStyle(fontSize: 20),
                  ),
                  selected: selectingLeft,
                  onSelected: (_) => setState(() => selectingLeft = true),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(
                    'Button 2: $right',
                    style: const TextStyle(fontSize: 20),
                  ),
                  selected: !selectingLeft,
                  onSelected: (_) => setState(() => selectingLeft = false),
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
            Navigator.of(context).pop({'left': left, 'right': right});
          },
          child: const Text('Speichern'),
        ),
      ],
    );
  }
}
