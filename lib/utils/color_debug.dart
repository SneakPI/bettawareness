import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Debug widget to display all theme colors with hex codes
class ColorDebugWidget extends StatelessWidget {
  const ColorDebugWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Theme Colors Debug')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ColorTile('Primary', colorScheme.primary),
          _ColorTile('On Primary', colorScheme.onPrimary),
          _ColorTile('Primary Container', colorScheme.primaryContainer),
          _ColorTile('On Primary Container', colorScheme.onPrimaryContainer),
          _ColorTile('Surface', colorScheme.surface),
          _ColorTile('On Surface', colorScheme.onSurface),
          _ColorTile('Background', colorScheme.background),
          _ColorTile('On Background', colorScheme.onBackground),
          _ColorTile('Error', colorScheme.error),
          _ColorTile('On Error', colorScheme.onError),
          _ColorTile('Outline', colorScheme.outline),
          _ColorTile('Shadow', colorScheme.shadow),
        ],
      ),
    );
  }
}

class _ColorTile extends StatelessWidget {
  final String name;
  final Color color;

  const _ColorTile(this.name, this.color);

  String get hexCode =>
      '#${color.value.toRadixString(16).substring(2).toUpperCase()}';

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        title: Text(name),
        subtitle: Text(hexCode),
        trailing: IconButton(
          icon: const Icon(Icons.copy),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: hexCode));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('$hexCode copied to clipboard')),
            );
          },
        ),
        onTap: () {
          Clipboard.setData(ClipboardData(text: hexCode));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$hexCode copied to clipboard')),
          );
        },
      ),
    );
  }
}
