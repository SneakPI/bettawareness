import 'package:shared_preferences/shared_preferences.dart';

class ProjectService {
  static const String _currentProjectKey = 'current_project';
  static const String _projectsKey = 'saved_projects';
  static const String _defaultProjectName = 'Bettawareness';

  static final ProjectService _instance = ProjectService._internal();
  factory ProjectService() => _instance;
  ProjectService._internal();

  String _currentProject = _defaultProjectName;
  List<String> _projects = [_defaultProjectName];

  String get currentProject => _currentProject;
  List<String> get projects => List.unmodifiable(_projects);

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
  }

  Future<void> selectProject(String projectName) async {
    if (_projects.contains(projectName)) {
      _currentProject = projectName;
      await _saveCurrentProject();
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
}
