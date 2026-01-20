import 'package:flutter/material.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late PageController _pageController;
  int _currentIndex = 0;

  final List<OnboardingData> onboardingItems = [
    OnboardingData(
      title: 'Effortlessly Manage Your Deliveries',
      subtitle: 'from Pickup to Drop-off.',
      iconColor: const Color(0xFFD32F2F),
    ),
    OnboardingData(
      title: 'Stay Ahead with Real-Time Tracking',
      subtitle: 'and Efficient Logistics Solutions.',
      iconColor: const Color(0xFFD32F2F),
    ),
    OnboardingData(
      title: 'Transforming Your Logistics Experience',
      subtitle: 'with Precision and Reliability.',
      iconColor: const Color(0xFFD32F2F),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Page View
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemCount: onboardingItems.length,
            itemBuilder: (context, index) {
              return OnboardingPage(
                data: onboardingItems[index],
                index: index,
              );
            },
          ),
          // Bottom Navigation
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Dots Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      onboardingItems.length,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentIndex == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentIndex == index
                              ? const Color(0xFFD32F2F)
                              : const Color(0xFFD32F2F).withOpacity(0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Next/Get Started Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_currentIndex == onboardingItems.length - 1) {
                          // Navigate to home screen
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HomeScreen(),
                            ),
                            (route) => false,
                          );
                        } else {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD32F2F),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        _currentIndex == onboardingItems.length - 1
                            ? 'Get Started'
                            : 'Next',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Skip Button
                  if (_currentIndex < onboardingItems.length - 1)
                    TextButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HomeScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          color: Color(0xFF666666),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingPage extends StatefulWidget {
  final OnboardingData data;
  final int index;

  const OnboardingPage({
    super.key,
    required this.data,
    required this.index,
  });

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
            CurvedAnimation(
                parent: _animationController, curve: Curves.easeOut));

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeInOut));

    _animationController.forward();
  }

  @override
  void didUpdateWidget(OnboardingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _animationController.reset();
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final illustrations = [
      _buildIllustration1(),
      _buildIllustration2(),
      _buildIllustration3(),
    ];

    return Container(
      color: Colors.white,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated Illustration Area
          FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  color: const Color(0xFFD32F2F).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: illustrations[widget.index],
              ),
            ),
          ),
          const SizedBox(height: 48),
          // Title and Subtitle
          FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Text(
                    widget.data.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1B1B1B),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.data.subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF666666),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).size.height * 0.15),
        ],
      ),
    );
  }

  Widget _buildIllustration1() {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Truck
          const Icon(
            Icons.local_shipping_rounded,
            size: 100,
            color: Color(0xFFD32F2F),
          ),
          // Boxes
          Positioned(
            top: 40,
            left: 30,
            child: Icon(
              Icons.inventory_2_outlined,
              size: 50,
              color: const Color(0xFFD32F2F).withOpacity(0.6),
            ),
          ),
          // Location Pin
          const Positioned(
            top: 50,
            right: 20,
            child: Icon(
              Icons.location_on_rounded,
              size: 40,
              color: Color(0xFFD32F2F),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIllustration2() {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Tracking Icon
          const Icon(
            Icons.track_changes_rounded,
            size: 120,
            color: Color(0xFFD32F2F),
          ),
          // Clock
          Positioned(
            top: 30,
            right: 20,
            child: Icon(
              Icons.schedule_rounded,
              size: 45,
              color: const Color(0xFFD32F2F).withOpacity(0.7),
            ),
          ),
          // Check Mark
          Positioned(
            bottom: 30,
            left: 20,
            child: Icon(
              Icons.check_circle_rounded,
              size: 50,
              color: Colors.green.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIllustration3() {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Building/Warehouse
          const Icon(
            Icons.domain_rounded,
            size: 100,
            color: Color(0xFFD32F2F),
          ),
          // Checkmark
          Positioned(
            bottom: 30,
            right: 25,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(5),
              child: const Icon(
                Icons.check,
                size: 35,
                color: Colors.white,
              ),
            ),
          ),
          // Settings/Gear
          Positioned(
            top: 25,
            right: 15,
            child: Icon(
              Icons.settings_rounded,
              size: 45,
              color: const Color(0xFFD32F2F).withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingData {
  final String title;
  final String subtitle;
  final Color iconColor;

  OnboardingData({
    required this.title,
    required this.subtitle,
    required this.iconColor,
  });
}
