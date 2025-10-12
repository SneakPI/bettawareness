import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/db_service.dart';
import 'chart_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String leftEmoji = '🙈';
  String rightEmoji = '💪';
  final db = DatabaseService.instance;

  @override
  void initState() {
    super.initState();
    _loadEmojis();
  }

  Future<void> _loadEmojis() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      leftEmoji = prefs.getString('emoji_left') ?? leftEmoji;
      rightEmoji = prefs.getString('emoji_right') ?? rightEmoji;
    });
  }

  Future<void> _onPressed(int button) async {
    await db.insertClick(button);
    final label = (button == 1) ? 'Button 1' : 'Button 2';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label geklickt'),
        duration: const Duration(milliseconds: 600),
      ),
    );
  }

  void _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
    // reload emojis in case changed
    await _loadEmojis();
  }

  void _openChart() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChartScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttonStyle = ElevatedButton.styleFrom(
      shape: const CircleBorder(),
      padding: const EdgeInsets.all(40),
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bettawareness'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton(
              style: buttonStyle,
              onPressed: () => _onPressed(1),
              child: Text(leftEmoji, style: const TextStyle(fontSize: 48)),
            ),
            ElevatedButton(
              style: buttonStyle,
              onPressed: () => _onPressed(2),
              child: Text(rightEmoji, style: const TextStyle(fontSize: 48)),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.bar_chart),
                onPressed: _openChart,
                tooltip: 'Auswertung',
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
