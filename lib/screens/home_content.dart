import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/db_service.dart';
import '../services/project_service.dart';

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  String leftEmoji = '🙈';
  String rightEmoji = '💪';
  final db = DatabaseService.instance;
  final _projectService = ProjectService();

  @override
  void initState() {
    super.initState();
    _loadEmojis();
  }

  Future<void> _loadEmojis() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      leftEmoji =
          prefs.getString(_projectService.getProjectKey('emoji_left')) ??
          leftEmoji;
      rightEmoji =
          prefs.getString(_projectService.getProjectKey('emoji_right')) ??
          rightEmoji;
    });
  }

  Future<void> _onPressed(int button) async {
    await db.insertClick(button);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${button == 1 ? leftEmoji : rightEmoji} gespeichert!'),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Theme-basierte Farben (gleich wie im Chart)
    final button1Color = Theme.of(context).colorScheme.primary; // Blau-ähnlich
    final button2Color = Theme.of(context).colorScheme.error; // Rot-ähnlich

    final button1Style = ElevatedButton.styleFrom(
      minimumSize: const Size(120, 120),
      maximumSize: const Size(200, 200),
      shape: const CircleBorder(),
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.3),
      backgroundColor: button1Color,
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
    );

    final button2Style = ElevatedButton.styleFrom(
      minimumSize: const Size(120, 120),
      maximumSize: const Size(200, 200),
      shape: const CircleBorder(),
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.3),
      backgroundColor: button2Color,
      foregroundColor: Theme.of(context).colorScheme.onError,
    );

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),

          // Emoji Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                style: button1Style,
                onPressed: () => _onPressed(1),
                child: Text(leftEmoji, style: const TextStyle(fontSize: 48)),
              ),
              ElevatedButton(
                style: button2Style,
                onPressed: () => _onPressed(2),
                child: Text(rightEmoji, style: const TextStyle(fontSize: 48)),
              ),
            ],
          ),

          const Spacer(),
        ],
      ),
    );
  }
}
