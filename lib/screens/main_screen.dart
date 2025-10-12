import 'package:flutter/material.dart';

import 'chart_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Bettawareness")),
      body: const Center(child: Text("Hauptscreen – hier kommt dein Content.")),
      bottomNavigationBar: BottomAppBar(
        child: IconButton(
          icon: const Icon(Icons.bar_chart),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ChartScreen()),
            );
          },
        ),
      ),
    );
  }
}
