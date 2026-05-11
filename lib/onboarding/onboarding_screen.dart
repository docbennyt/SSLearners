import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../admin/providers.dart';
import '../home_screen.dart';

/// Displays a simple 3‑screen introduction slider explaining how to use the app.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<_OnboardingPage> _pages = [
    _OnboardingPage(
      title: 'How to Practise',
      description: 'Choose between a full simulation or topical practice to focus on specific areas.',
      icon: Icons.school,
    ),
    _OnboardingPage(
      title: 'How the Test Works',
      description: 'The VID simulation mimics the real exam: 40 questions, no going back, and a countdown timer.',
      icon: Icons.timer,
    ),
    _OnboardingPage(
      title: 'Track Your Progress',
      description: 'Weak areas are identified automatically so you can prioritise practice where you need it most.',
      icon: Icons.bar_chart,
    ),
  ];

  void _completeOnboarding(WidgetRef ref) {
    // set onboarding completed
    ref.read(settingsRepositoryProvider).onboardingCompleted = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(builder: (context, ref, _) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    return Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(page.icon, size: 80, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(height: 24),
                          Text(page.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          Text(
                            page.description,
                            style: const TextStyle(fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
                    width: _currentPage == index ? 12 : 8,
                    height: _currentPage == index ? 12 : 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index ? Theme.of(context).colorScheme.primary : Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  onPressed: () {
                    if (_currentPage < _pages.length - 1) {
                      _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                    } else {
                      _completeOnboarding(ref);
                    }
                  },
                  child: Text(_currentPage < _pages.length - 1 ? 'Next' : 'Get Started', style: const TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _OnboardingPage {
  final String title;
  final String description;
  final IconData icon;
  const _OnboardingPage({required this.title, required this.description, required this.icon});
}