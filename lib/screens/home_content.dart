import 'package:flutter/material.dart';

import '../services/db_service.dart';
import '../services/project_service.dart';

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final db = DatabaseService.instance;
  final _projectService = ProjectService();

  @override
  void initState() {
    super.initState();
    // Settings werden bereits im ProjectService geladen
  }

  Future<void> _onPressed(int button) async {
    await db.insertClick(button);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${button == 1 ? _projectService.leftEmoji : _projectService.rightEmoji} gespeichert!',
          ),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Theme-basierte Farben (gleich wie im Chart)
    final button1Color = _projectService.leftColor;
    final button2Color = _projectService.rightColor;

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
                child: Text(
                  _projectService.leftEmoji,
                  style: const TextStyle(fontSize: 48),
                ),
              ),
              ElevatedButton(
                style: button2Style,
                onPressed: () => _onPressed(2),
                child: Text(
                  _projectService.rightEmoji,
                  style: const TextStyle(fontSize: 48),
                ),
              ),
            ],
          ),

          const Spacer(),
        ],
      ),
    );
  }
}
