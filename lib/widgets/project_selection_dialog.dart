import 'package:bettawareness/constants/app_constants.dart';
import 'package:flutter/material.dart';

import '../services/project_service.dart';

class ProjectSelectionDialog extends StatefulWidget {
  const ProjectSelectionDialog({super.key});

  @override
  State<ProjectSelectionDialog> createState() => _ProjectSelectionDialogState();
}

class _ProjectSelectionDialogState extends State<ProjectSelectionDialog> {
  final ProjectService _projectService = ProjectService();
  late List<String> _projects;
  late String _currentProject;

  @override
  void initState() {
    super.initState();
    _projects = List.from(_projectService.projects);
    _currentProject = _projectService.currentProject;
  }

  Future<void> _createNewProject() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => const ProjectNameDialog(),
    );

    if (result != null && result.isNotEmpty) {
      final success = await _projectService.createProject(result);
      if (success) {
        setState(() {
          _projects = List.from(_projectService.projects);
        });
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Projekt "$result" erstellt')));
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Projektname bereits vorhanden oder ungültig'),
            ),
          );
        }
      }
    }
  }

  Future<void> _editProject(String projectName) async {
    final result = await showDialog<ProjectEditResult>(
      context: context,
      builder: (context) =>
          ProjectNameDialog(initialName: projectName, isEditing: true),
    );

    if (result != null) {
      switch (result.action) {
        case ProjectAction.save:
          final success = await _projectService.renameProject(
            projectName,
            result.name!,
          );
          if (success) {
            setState(() {
              _projects = List.from(_projectService.projects);
              _currentProject = _projectService.currentProject;
            });
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Projekt in "${result.name}" umbenannt'),
                ),
              );
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Name bereits vorhanden oder ungültig'),
                ),
              );
            }
          }
          break;
        case ProjectAction.delete:
          final confirmDelete = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Projekt löschen'),
              content: Text(
                'Möchten Sie das Projekt "$projectName" wirklich löschen?\n\nAlle Daten dieses Projekts gehen verloren!',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Abbrechen'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Löschen'),
                ),
              ],
            ),
          );

          if (confirmDelete == true) {
            final success = await _projectService.deleteProject(projectName);
            if (success) {
              setState(() {
                _projects = List.from(_projectService.projects);
                _currentProject = _projectService.currentProject;
              });
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Projekt "$projectName" gelöscht')),
                );
              }
            }
          }
          break;
        case ProjectAction.cancel:
          // Do nothing
          break;
      }
    }
  }

  Future<void> _selectProject(String projectName) async {
    await _projectService.selectProject(projectName);
    if (mounted) {
      Navigator.pop(context, projectName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Projekt auswählen'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // New Project Button
            ListTile(
              leading: const Icon(Icons.add, color: Colors.green),
              title: const Text(
                'Neues Projekt',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              onTap: _createNewProject,
            ),
            const Divider(),
            // Project List
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _projects.length,
                itemBuilder: (context, index) {
                  final project = _projects[index];
                  final isSelected = project == _currentProject;

                  return ListTile(
                    leading: Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey,
                    ),
                    title: Text(
                      project,
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: () => _editProject(project),
                    ),
                    onTap: () => _selectProject(project),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Schließen'),
        ),
      ],
    );
  }
}

enum ProjectAction { save, cancel, delete }

class ProjectEditResult {
  final ProjectAction action;
  final String? name;

  ProjectEditResult(this.action, [this.name]);
}

class ProjectNameDialog extends StatefulWidget {
  final String? initialName;
  final bool isEditing;

  const ProjectNameDialog({
    super.key,
    this.initialName,
    this.isEditing = false,
  });

  @override
  State<ProjectNameDialog> createState() => _ProjectNameDialogState();
}

class _ProjectNameDialogState extends State<ProjectNameDialog> {
  late TextEditingController _controller;
  late String _originalName;

  @override
  void initState() {
    super.initState();
    _originalName = widget.initialName ?? '';
    _controller = TextEditingController(text: _originalName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEditing ? 'Projekt bearbeiten' : 'Neues Projekt'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Projektname',
          border: OutlineInputBorder(),
        ),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(
            context,
            widget.isEditing ? ProjectEditResult(ProjectAction.cancel) : null,
          ),
          child: const Text('Abbrechen'),
        ),
        if (widget.isEditing && _originalName != AppConstants.appName)
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () =>
                Navigator.pop(context, ProjectEditResult(ProjectAction.delete)),
            child: const Text('Löschen'),
          ),
        ElevatedButton(
          onPressed: () {
            final name = _controller.text.trim();
            if (name.isNotEmpty) {
              Navigator.pop(
                context,
                widget.isEditing
                    ? ProjectEditResult(ProjectAction.save, name)
                    : name,
              );
            }
          },
          child: const Text('Speichern'),
        ),
      ],
    );
  }
}
