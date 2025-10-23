import 'package:flutter/material.dart';

import 'project_entries_table.dart';

class EditEntriesFloatingButton extends StatelessWidget {
  final VoidCallback? onDataChanged;

  const EditEntriesFloatingButton({super.key, this.onDataChanged});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ProjectEntriesTable(),
            fullscreenDialog: true,
          ),
        );
        // Nach der Bearbeitung Callback aufrufen
        if (onDataChanged != null) {
          onDataChanged!();
        }
      },
      tooltip: 'Einträge bearbeiten',
      child: const Icon(Icons.edit),
    );
  }
}
