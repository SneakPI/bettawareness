import 'package:flutter/material.dart';

import '../services/project_service.dart';
import '../widgets/edit_entries_floating_button.dart';
import '../widgets/project_selection_dialog.dart';
import '../widgets/screen_toggle_button.dart';
import 'chart_content.dart';
import 'home_content.dart';
import 'settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  final PageController _pageController = PageController(initialPage: 0);
  final _projectService = ProjectService();

  int _currentIndex = 0;
  String currentProject = 'Bettawareness';
  int _refreshKey = 0; // Key for rebuilding child widgets

  late AnimationController _toggleAnimationController;
  late Animation<double> _slideAnimation;
  @override
  void initState() {
    super.initState();
    _initializeApp();

    // Animation für den Toggle Button
    _toggleAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _toggleAnimationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _toggleAnimationController.dispose();
    super.dispose();
  }

  // Wird aufgerufen wenn von Settings zurückgekehrt wird
  void _refreshAfterSettings() {
    setState(() {
      _refreshKey++; // Force rebuild of child widgets
    });
  }

  Future<void> _initializeApp() async {
    await _projectService.init();
    setState(() {
      currentProject = _projectService.currentProject;
    });
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });

    // Animation für Toggle Button
    if (index == 0) {
      _toggleAnimationController.reverse();
    } else {
      _toggleAnimationController.forward();
    }
  }

  void _switchToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _showProjectDialog() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => const ProjectSelectionDialog(),
    );
    if (result != null && result != currentProject) {
      setState(() {
        currentProject = result;
        _refreshKey++; // Force rebuild of child widgets with new project
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // App Bar
          AppBar(
            title: GestureDetector(
              onTap: _showProjectDialog,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(currentProject),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
            centerTitle: false, // Links ausrichten
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                  // Refresh after returning from settings
                  _refreshAfterSettings();
                },
              ),
            ],
            backgroundColor: Theme.of(context).colorScheme.surface,
            elevation: 0,
          ),

          // Page View für Swipe-Navigation mit FloatingActionButton
          Expanded(
            child: Stack(
              children: [
                PageView(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  children: [
                    HomeContent(
                      key: ValueKey('home_$_refreshKey'),
                    ), // Home Screen Content
                    ChartContent(
                      key: ValueKey('chart_$_refreshKey'),
                    ), // Chart Screen Content
                  ],
                ),
                // FloatingActionButton oberhalb des Toggle Buttons
                Positioned(
                  right: 16,
                  bottom: 16, // Oberhalb des Toggle Button Bereichs
                  child: EditEntriesFloatingButton(
                    onDataChanged: () {
                      // Daten in ChartContent aktualisieren
                      setState(() {
                        _refreshKey++;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),

          // Fixed Toggle Button am Boden
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).dividerColor,
                  width: 0.5,
                ),
              ),
            ),
            child: AnimatedBuilder(
              animation: _slideAnimation,
              builder: (context, child) => ScreenToggleButton(
                isChartScreen: _currentIndex == 1,
                onToggle: () => _switchToPage(_currentIndex == 0 ? 1 : 0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
