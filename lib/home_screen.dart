import 'package:flutter/material.dart';

import 'admin/login_screen.dart';
import 'practice/practice_mode_selection_screen.dart';
import 'services/preload_service.dart';
import 'admin/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Entry point screen allowing users to choose between practice mode and admin mode.
/// All buttons are sized to at least 48dp in height and width, adhering to accessibility guidelines that recommend
/// touch target sizes of at least 48dp×48dp for easier tapping on touch interfaces【201018499871561†L473-L476】.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _preloaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Preload assets once when dependencies are available
    if (!_preloaded) {
      _preloaded = true;
      final questionRepo = context.read(questionRepositoryProvider);
      final preloadService = PreloadService(questionRepo);
      Future.microtask(() => preloadService.preloadAssets(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Steer Smart')),
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 56),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PracticeModeSelectionScreen()),
                );
              },
              child: const Text('Practice Mode', style: TextStyle(fontSize: 20)),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 56),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
                );
              },
              child: const Text('Admin Mode', style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
      ),
    );
  }
}