import 'package:flutter/material.dart';

import '../widgets/droplet_icon.dart';
import '../widgets/next_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinished,
  });

  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  final pages = const [
    _PageData(
      title: 'Droplet',
      subtitle: 'Stay hydrated. Feel amazing.',
      description:
          'Your personal hydration companion.\nSet reminders, track your intake, and\nbuild healthy habits — one sip at a time. 💧',
    ),
    _PageData(
      title: 'Make hydration personal.',
      subtitle: 'Set your goal. Build your habit.',
      description:
          'Choose a daily target that fits your routine\nand let Droplet help you stay consistent.',
    ),
    _PageData(
      title: 'Never forget to hydrate.',
      subtitle: 'Gentle reminders, better habits.',
      description:
          'Get helpful reminders throughout your day\nso hydration becomes effortless.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            const _OnboardingBackground(),
            Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 8,
                      right: 20,
                    ),
                    child: TextButton(
                      onPressed: widget.onFinished,
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          color: Color(0xFF8DB5DA),
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: pages.length,
                    onPageChanged: (index) {
                      setState(() => _page = index);
                    },
                    itemBuilder: (context, index) {
                      final page = pages[index];

                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const DropletIcon(size: 128),
                          const SizedBox(height: 20),
                          Text(
                            page.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF4CC9FF),
                              fontSize: 38,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            page.subtitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF8DB5DA),
                              fontSize: 17,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 25),
                          Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 14,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 17,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF112E50)
                                  .withValues(alpha: 0.72),
                              borderRadius: BorderRadius.circular(17),
                              border: Border.all(
                                color: const Color(0xFF2D5D86)
                                    .withValues(alpha: 0.55),
                              ),
                            ),
                            child: Text(
                              page.description,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF91B8DA),
                                fontSize: 15,
                                height: 1.6,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    pages.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _page == index ? 24 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _page == index
                            ? const Color(0xFF49C8FF)
                            : Colors.white24,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AnimatedButton(
                    text: _page == pages.length - 1
                        ? 'Get Started'
                        : 'Continue',
                    onPressed: () {
                      if (_page == pages.length - 1) {
                        widget.onFinished();
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOutCubic,
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PageData {
  const _PageData({
    required this.title,
    required this.subtitle,
    required this.description,
  });

  final String title;
  final String subtitle;
  final String description;
}

class _OnboardingBackground extends StatelessWidget {
  const _OnboardingBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: 70,
            left: -100,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1687FF).withValues(alpha: 0.055),
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            right: -100,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF49C8FF).withValues(alpha: 0.045),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
