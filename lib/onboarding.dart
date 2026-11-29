import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';
import 'login.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _pageIndex = 0;

  final List<OnboardingSlide> _slides = [
    OnboardingSlide(
      title: 'Find the Right Lawyer',
      description: 'Discover verified lawyers based on your legal needs, location, and budget.',
      icon: Icons.search,
      gradient: AppGradients.heroGradient,
      illustration: Icons.person_search,
    ),
    OnboardingSlide(
      title: 'Understand Your Rights',
      description: 'Explore easy-to-understand legal guides and resources for common legal situations.',
      icon: Icons.menu_book,
      gradient: AppGradients.secondaryGradient,
      illustration: Icons.school,
    ),
    OnboardingSlide(
      title: 'Get Legal Consultation',
      description: 'Book online or in-person consultations with qualified lawyers at transparent prices.',
      icon: Icons.video_call,
      gradient: AppGradients.accentGradient,
      illustration: Icons.chat_bubble_outline,
    ),
    OnboardingSlide(
      title: 'Stay Organized',
      description: 'Save favorite lawyers, track consultation history, and manage your legal matters in one place.',
      icon: Icons.folder,
      gradient: LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFA855F7)]),
      illustration: Icons.favorite,
    ),
  ];

  void _next() {
    if (_pageIndex < _slides.length - 1) {
      _controller.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOutCubic);
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void _skip() {
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextButton(
                  onPressed: _skip,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textDark.withOpacity(0.7),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: Text('Skip', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ),
            // Page view
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (index) => setState(() => _pageIndex = index),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return _OnboardingPage(slide: slide, index: index);
                },
              ),
            ),
            // Indicators & buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _pageIndex == i ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: _pageIndex == i ? AppColors.primary : AppColors.borderLight,
                      ),
                    )),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      if (_pageIndex > 0)
                        Expanded(
                          child: AppSecondaryButton(
                            label: 'Back',
                            onPressed: () => _controller.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
                            fullWidth: true,
                          ),
                        )
                      else
                        const Expanded(child: SizedBox()),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppPrimaryButton(
                          label: _pageIndex == _slides.length - 1 ? 'Get Started' : 'Next',
                          onPressed: _next,
                          icon: _pageIndex == _slides.length - 1 ? Icons.arrow_forward : null,
                          fullWidth: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingSlide {
  final String title;
  final String description;
  final IconData icon;
  final LinearGradient gradient;
  final IconData illustration;

  OnboardingSlide({
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
    required this.illustration,
  });
}

class _OnboardingPage extends StatelessWidget {
  final OnboardingSlide slide;
  final int index;

  const _OnboardingPage({required this.slide, required this.index});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Illustration container
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              gradient: slide.gradient,
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: slide.gradient.colors.first.withOpacity(0.4),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: Icon(slide.illustration, size: 80, color: AppColors.textWhite),
          ),
          const SizedBox(height: 40),
          // Title
          Text(
            slide.title,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          // Description
          Text(
            slide.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.textMedium,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}