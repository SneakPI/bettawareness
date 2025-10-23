import 'package:bettawareness/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

class InfoScreen extends StatefulWidget {
  const InfoScreen({super.key});

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  String version = '?';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      setState(() {
        version = info.version;
      });
    } catch (_) {
      setState(() => version = AppConstants.appVersion);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Infos zur App')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Entwickler: DI David Kirchengast'),
            const SizedBox(height: 8),
            Text('Version: $version'),
            const SizedBox(height: 8),
            const Text('Lizenz: GPLv3'),
          ],
        ),
      ),
    );
  }
}
