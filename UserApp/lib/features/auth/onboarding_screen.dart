import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {
      'title': 'Discover Spaces',
      'subtitle':
          'Find study & work spaces near you.\nWiFi • Silent rooms • Focus pods',
      'image':
          'assets/onboarding-carousel/0b3425b1-07bb-4b95-a492-ab964c0e5fdd.png',
    },
    {
      'title': 'Book Instantly',
      'subtitle': 'Book seats instantly.\nHourly • Daily • Flexible',
      'image':
          'assets/onboarding-carousel/22233bc5-264d-4922-9342-08e56878736c.png',
    },
    {
      'title': 'Grind Smart',
      'subtitle': 'Plan your grind.\nReminders • Availability • Smart alerts',
      'image':
          'assets/onboarding-carousel/557389e5-1572-4a60-919b-c9e13f59c666.png',
    },
    {
      'title': 'Community',
      'subtitle':
          'Join a community of focused individuals.\nConnect • Collaborate • Grow',
      'image':
          'assets/onboarding-carousel/bcdbe065-e796-41a0-b9c3-64d1d97e8cf5.png',
    },
    {
      'title': 'Premium',
      'subtitle':
          'Enjoy high-speed internet, coffee, and more.\nEverything you need to stay productive.',
      'image':
          'assets/onboarding-carousel/e774796d-6307-4a4b-b479-1521d47ed338.png',
    },
    {
      'title': 'Safe & Secure',
      'subtitle':
          'Your safety is our priority.\nSanitized spaces • 24/7 Security',
      'image':
          'assets/onboarding-carousel/f3c235e5-4284-4934-9200-fc82c127cc90.png',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Carousel
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              final page = _pages[index];
              return _buildPage(page, theme);
            },
          ),

          // Bottom Section
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black, Colors.transparent],
                  stops: [0.6, 1.0],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? theme.primaryColor
                              : Colors.white24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Buttons
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignupScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        foregroundColor: Colors.black,
                      ),
                      child: const Text('Sign Up'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white30),
                      ),
                      child: const Text('Sign In'),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(Map<String, String> page, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 260,
      ), // Reserve space for fixed bottom section
      child: Column(
        children: [
          Expanded(
            flex: 4,
            child: Container(
              width: double.infinity,
              color: Colors.black,
              child: Image.asset(
                page['image']!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(
                      Icons.broken_image,
                      size: 64,
                      color: Colors.white24,
                    ),
                  );
                },
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Text(
                      page['title']!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.modak(
                        fontSize: 40,
                        color: theme.primaryColor,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      page['subtitle']!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.white70,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
