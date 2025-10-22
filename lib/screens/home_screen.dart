import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/db_service.dart';
import '../services/project_service.dart';
import '../utils/color_debug.dart'; // DEBUG: Import für Farbcodes
import '../widgets/edit_entries_floating_button.dart';
import '../widgets/project_selection_dialog.dart';
import '../widgets/screen_toggle_button.dart';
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
  String currentProject = 'Bettawareness';
  final db = DatabaseService.instance;
  final _projectService = ProjectService();

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await _projectService.init();
    await _loadEmojis();
    setState(() {
      currentProject = _projectService.currentProject;
    });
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

  Future<void> _openProjectSelection() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => const ProjectSelectionDialog(),
    );

    if (result != null) {
      setState(() {
        currentProject = _projectService.currentProject;
      });
      // Reload emojis for the new project
      await _loadEmojis();
    }
  }

  Future<void> _onPressed(int button) async {
    await db.insertClick(button);
    final label = (button == 1) ? 'Button 1' : 'Button 2';
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$label geklickt'),
          duration: const Duration(milliseconds: 600),
        ),
      );
    }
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
        title: GestureDetector(
          onTap: _openProjectSelection,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                currentProject,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_drop_down, size: 16),
            ],
          ),
        ),
        actions: [
          // DEBUG: Color Debug Button
          IconButton(
            icon: const Icon(Icons.palette),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ColorDebugWidget()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: Column(
        children: [
          // Main button area
          Expanded(
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    style: buttonStyle,
                    onPressed: () => _onPressed(1),
                    child: Text(
                      leftEmoji,
                      style: const TextStyle(fontSize: 48),
                    ),
                  ),
                  ElevatedButton(
                    style: buttonStyle,
                    onPressed: () => _onPressed(2),
                    child: Text(
                      rightEmoji,
                      style: const TextStyle(fontSize: 48),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Spacer(), // Push toggle button to bottom
          // Toggle Button (ganz unten)
          ScreenToggleButton(isChartScreen: false, onToggle: _openChart),

          const SizedBox(height: 16), // Small space at bottom
        ],
      ),
      floatingActionButton: const EditEntriesFloatingButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
    );
  }
}
