import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

class ProjectService {
  static const String _currentProjectKey = 'current_project';
  static const String _projectsKey = 'saved_projects';
  static const String _defaultProjectName = AppConstants.appName;
  static const String _defaultLeftEmoji = AppConstants.defaultLeftEmoji;
  static const String _defaultRightEmoji = AppConstants.defaultRightEmoji;
  static final Color _defaultLeftColor = AppConstants.defaultLeftColor;
  static final Color _defaultRightColor = AppConstants.defaultRightColor;

  static final ProjectService _instance = ProjectService._internal();
  factory ProjectService() => _instance;
  ProjectService._internal();

  String _currentProject = _defaultProjectName;
  List<String> _projects = [_defaultProjectName];

  // Project-specific settings
  String _leftEmoji = _defaultLeftEmoji;
  String _rightEmoji = _defaultRightEmoji;
  Color _leftColor = _defaultLeftColor;
  Color _rightColor = _defaultRightColor;
  bool _showPercentageChart = true;

  String get currentProject => _currentProject;
  List<String> get projects => List.unmodifiable(_projects);

  // Getters for project-specific settings
  String get leftEmoji => _leftEmoji;
  String get rightEmoji => _rightEmoji;
  Color get leftColor => _leftColor;
  Color get rightColor => _rightColor;
  bool get showPercentageChart => _showPercentageChart;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _currentProject =
        prefs.getString(_currentProjectKey) ?? _defaultProjectName;

    final savedProjects = prefs.getStringList(_projectsKey);
    if (savedProjects != null && savedProjects.isNotEmpty) {
      _projects = savedProjects;
    } else {
      _projects = [_defaultProjectName];
      await _saveProjects();
    }

    // Ensure current project exists in projects list
    if (!_projects.contains(_currentProject)) {
      _currentProject = _defaultProjectName;
      await _saveCurrentProject();
    }

    // Load project-specific settings
    await _loadProjectSettings();
  }

  Future<void> selectProject(String projectName) async {
    if (_projects.contains(projectName)) {
      _currentProject = projectName;
      await _saveCurrentProject();
      await _loadProjectSettings(); // Load settings for new project
    }
  }

  Future<bool> createProject(String projectName) async {
    final trimmedName = projectName.trim();
    if (trimmedName.isEmpty || _projects.contains(trimmedName)) {
      return false; // Invalid or duplicate name
    }

    _projects.add(trimmedName);
    await _saveProjects();
    return true;
  }

  Future<bool> renameProject(String oldName, String newName) async {
    final trimmedName = newName.trim();
    if (trimmedName.isEmpty ||
        _projects.contains(trimmedName) ||
        !_projects.contains(oldName)) {
      return false; // Invalid, duplicate, or old name doesn't exist
    }

    final index = _projects.indexOf(oldName);
    _projects[index] = trimmedName;

    if (_currentProject == oldName) {
      _currentProject = trimmedName;
      await _saveCurrentProject();
    }

    await _saveProjects();
    return true;
  }

  Future<bool> deleteProject(String projectName) async {
    if (projectName == _defaultProjectName ||
        !_projects.contains(projectName)) {
      return false; // Cannot delete default project or non-existent project
    }

    _projects.remove(projectName);

    if (_currentProject == projectName) {
      _currentProject = _defaultProjectName;
      await _saveCurrentProject();
    }

    await _saveProjects();
    return true;
  }

  Future<void> _saveCurrentProject() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentProjectKey, _currentProject);
  }

  Future<void> _saveProjects() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_projectsKey, _projects);
  }

  // Get project-specific preferences key
  String getProjectKey(String baseKey) {
    return '${_currentProject}_$baseKey';
  }

  // Load project-specific settings
  Future<void> _loadProjectSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _leftEmoji =
        prefs.getString(getProjectKey('emoji_left')) ?? _defaultLeftEmoji;
    _rightEmoji =
        prefs.getString(getProjectKey('emoji_right')) ?? _defaultRightEmoji;

    final leftColorValue = prefs.getInt(getProjectKey('color_left'));
    final rightColorValue = prefs.getInt(getProjectKey('color_right'));

    _leftColor = leftColorValue != null
        ? Color(leftColorValue)
        : _defaultLeftColor;
    _rightColor = rightColorValue != null
        ? Color(rightColorValue)
        : _defaultRightColor;

    _showPercentageChart =
        prefs.getBool(getProjectKey('show_percentage_chart')) ?? true;
  }

  // Save project-specific settings
  Future<void> saveProjectSettings({
    String? leftEmoji,
    String? rightEmoji,
    Color? leftColor,
    Color? rightColor,
    bool? showPercentageChart,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    if (leftEmoji != null) {
      _leftEmoji = leftEmoji;
      await prefs.setString(getProjectKey('emoji_left'), leftEmoji);
    }

    if (rightEmoji != null) {
      _rightEmoji = rightEmoji;
      await prefs.setString(getProjectKey('emoji_right'), rightEmoji);
    }

    if (leftColor != null) {
      _leftColor = leftColor;
      await prefs.setInt(getProjectKey('color_left'), leftColor.value);
    }

    if (rightColor != null) {
      _rightColor = rightColor;
      await prefs.setInt(getProjectKey('color_right'), rightColor.value);
    }

    if (showPercentageChart != null) {
      _showPercentageChart = showPercentageChart;
      await prefs.setBool(
        getProjectKey('show_percentage_chart'),
        showPercentageChart,
      );
    }
  }

  // Reset project settings to defaults
  Future<void> resetProjectSettingsToDefaults() async {
    _leftEmoji = _defaultLeftEmoji;
    _rightEmoji = _defaultRightEmoji;
    _leftColor = _defaultLeftColor;
    _rightColor = _defaultRightColor;
    _showPercentageChart = true;

    await saveProjectSettings(
      leftEmoji: _leftEmoji,
      rightEmoji: _rightEmoji,
      leftColor: _leftColor,
      rightColor: _rightColor,
      showPercentageChart: _showPercentageChart,
    );
  }

  // Toggle percentage chart visibility
  Future<void> togglePercentageChart() async {
    await saveProjectSettings(showPercentageChart: !_showPercentageChart);
  }

  // Set percentage chart visibility
  Future<void> setShowPercentageChart(bool show) async {
    await saveProjectSettings(showPercentageChart: show);
  }
}
