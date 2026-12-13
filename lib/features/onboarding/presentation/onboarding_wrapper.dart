import 'package:flutter/material.dart';
import '../data/onboarding_storage.dart';
import '../../notifications/presentation/notification_screens.dart';

class OnboardingWrapper extends StatefulWidget {
  final Widget nextScreen;

  const OnboardingWrapper({super.key, required this.nextScreen});

  @override
  State<OnboardingWrapper> createState() => _OnboardingWrapperState();
}

class _OnboardingWrapperState extends State<OnboardingWrapper> {
  int _currentStep = 0;
  late PageController _pageController;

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

  void _goToNextStep() async {
    if (_currentStep < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentStep++;
      });
    } else {
      // All notifications shown, mark as completed
      await OnboardingStorage.markOnboardingCompleted();
      // Go to next screen
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => widget.nextScreen),
        );
      }
    }
  }

  void _goToPreviousStep() {
    if (_currentStep > 1) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentStep--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            // Splash Screen
            _SplashStepScreen(
              onNext: () {
                Future.delayed(const Duration(seconds: 2), () {
                  if (mounted) {
                    _pageController.jumpToPage(1);
                    setState(() {
                      _currentStep = 1;
                    });
                  }
                });
              },
            ),
            // Notification Screen 1
            NotificationScreen1(
              onNext: _goToNextStep,
              onPrevious: _goToPreviousStep,
              currentPage: 0,
              totalPages: 3,
            ),
            // Notification Screen 2
            NotificationScreen2(
              onNext: _goToNextStep,
              onPrevious: _goToPreviousStep,
              currentPage: 1,
              totalPages: 3,
            ),
            // Notification Screen 3
            NotificationScreen3(
              onNext: _goToNextStep,
              onPrevious: _goToPreviousStep,
              currentPage: 2,
              totalPages: 3,
            ),
          ],
        ),
      ],
    );
  }
}

// Splash Step
class _SplashStepScreen extends StatefulWidget {
  final VoidCallback onNext;

  const _SplashStepScreen({required this.onNext});

  @override
  State<_SplashStepScreen> createState() => _SplashStepScreenState();
}

class _SplashStepScreenState extends State<_SplashStepScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _animationController.forward();

    // Auto-advance after 5 seconds
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        widget.onNext();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1F36),
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo
              Image.asset('assets/wayzen.png', width: 200, height: 200),
              const SizedBox(height: 40),
              // App Name
              Text(
                'Wayzen',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 48,
                  fontFamily: 'Montserrat',
                ),
              ),
              const SizedBox(height: 16),
              // Turkish Tagline with matching colors
              Text(
                'Park Etmeyi Kolaylaştıralım',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFF43D1E0),
                  fontSize: 18,
                  fontFamily: 'Roboto',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Araç Parkını Bul, Hızlı Park Et',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF959DAD),
                  fontSize: 14,
                  fontFamily: 'Roboto',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
