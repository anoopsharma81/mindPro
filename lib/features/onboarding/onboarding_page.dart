import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../shared/widgets/gradient_scaffold.dart';
import 'gdpr_disclosure_page.dart';
import 'onboarding_providers.dart';
import '../profile/profile_model.dart';
import '../auth/auth_provider.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});
  
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _showGdprDisclosure = false;
  bool _isCheckingGdpr = true;
  bool _gdprAcknowledged = false;
  
  @override
  void initState() {
    super.initState();
    print('[Onboarding] Page initialized, checking GDPR status...');
    _checkGdprStatus();
  }
  
  /// Check if GDPR disclosure should be shown
  /// Since we're in onboarding, the user just created an account
  /// Show GDPR unless it's already been acknowledged
  Future<void> _checkGdprStatus() async {
    try {
      print('[GDPR] Starting GDPR status check...');
      
      // Check if GDPR has already been acknowledged
      final gdprService = ref.read(gdprDisclosureServiceProvider);
      final hasAcknowledged = await gdprService.hasAcknowledged();
      print('[GDPR] Has acknowledged: $hasAcknowledged');
      
      if (hasAcknowledged) {
        // Already acknowledged, skip GDPR disclosure
        print('[GDPR] Already acknowledged, skipping disclosure');
        setState(() {
          _showGdprDisclosure = false;
          _isCheckingGdpr = false;
        });
        return;
      }
      
      // Since we're in onboarding, this is a new account
      // Show GDPR disclosure unless already acknowledged
      // Try to get profile for logging, but don't wait too long
      final profileRepo = ref.read(profileRepositoryProvider);
      Profile? profile;
      
      // Try to get profile with a short timeout
      try {
        profile = await profileRepo.getProfile().timeout(
          const Duration(seconds: 2),
          onTimeout: () {
            print('[GDPR] Profile fetch timed out, proceeding anyway');
            return null;
          },
        );
      } catch (e) {
        print('[GDPR] Error fetching profile: $e');
      }
      
      if (profile != null) {
        final accountAge = DateTime.now().difference(profile.createdAt);
        final ageInSeconds = accountAge.inSeconds;
        final ageInMinutes = accountAge.inMinutes;
        final ageInHours = accountAge.inHours;
        
        print('[GDPR] Profile found - Account age: ${ageInSeconds}s (${ageInMinutes}m, ${ageInHours}h)');
        print('[GDPR] Profile createdAt: ${profile.createdAt}');
        print('[GDPR] Current time: ${DateTime.now()}');
      } else {
        print('[GDPR] Profile not found or not loaded yet');
      }
      
      // Since we're in onboarding and GDPR not acknowledged, show it
      // Being in onboarding means this is a new account - show GDPR
      print('[GDPR] Decision: In onboarding + not acknowledged = SHOWING GDPR disclosure');
      setState(() {
        _showGdprDisclosure = true;
        _isCheckingGdpr = false;
      });
    } catch (e, stack) {
      // On error, log it
      print('[GDPR] Error checking status: $e');
      print('[GDPR] Stack: $stack');
      
      // If there's an error checking, default to showing GDPR
      // Since we're in onboarding, it's a new account
      print('[GDPR] Error occurred, defaulting to show GDPR');
      setState(() {
        _showGdprDisclosure = true;
        _isCheckingGdpr = false;
      });
    }
  }
  
  final List<OnboardingStep> _steps = [
    OnboardingStep(
      icon: Icons.local_hospital,
      title: 'Welcome to Metanoia',
      description: 'Your NHS appraisal companion for reflective practice and professional development.',
    ),
    OnboardingStep(
      icon: Icons.auto_awesome,
      title: 'Metanoia-Powered Reflections',
      description: 'Snap a photo of your notes or upload a document - Metanoia creates a structured reflection for you in seconds!',
      gradient: LinearGradient(
        colors: [Color(0xFF9C27B0), Color(0xFF2196F3)],
      ),
    ),
    OnboardingStep(
      icon: Icons.psychology,
      title: 'Structured Reflections',
      description: 'Use the What/So What/Now What framework to document meaningful learning experiences.',
    ),
    OnboardingStep(
      icon: Icons.category,
      title: 'GMC Domains',
      description: 'Organize reflections by the 4 GMC Good Medical Practice domains for comprehensive coverage.',
    ),
    OnboardingStep(
      icon: Icons.school,
      title: 'Track CPD',
      description: 'Record courses, teaching, audits, and reading. Filter by domain and track your hours.',
    ),
    OnboardingStep(
      icon: Icons.shield,
      title: 'Privacy & Security',
      description: 'Your data is encrypted and private. Built-in PHI detection helps maintain patient confidentiality.',
    ),
    OnboardingStep(
      icon: Icons.file_download,
      title: 'Export for Appraisal',
      description: 'Generate MAG-aligned exports organized by GMC domains, ready for your NHS appraisal.',
    ),
  ];
  
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
  
  void _nextPage() {
    if (_currentPage < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }
  
  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }
  
  Future<void> _completeOnboarding() async {
    print('[Onboarding] Completing onboarding...');
    try {
      // Save onboarding completion
      final onboardingService = ref.read(onboardingServiceProvider);
      await onboardingService.markOnboardingComplete();
      print('[Onboarding] Onboarding marked as complete');
      
      if (mounted) {
        print('[Onboarding] Navigating to dashboard...');
        context.go('/');
      } else {
        print('[Onboarding] Widget not mounted, cannot navigate');
      }
    } catch (e, stack) {
      print('[Onboarding] Error completing onboarding: $e');
      print('[Onboarding] Stack: $stack');
      
      // Even if there's an error, try to navigate
      if (mounted) {
        try {
          context.go('/');
        } catch (navError) {
          print('[Onboarding] Navigation error: $navError');
        }
      }
    }
  }
  
  void _onGdprContinue(bool acknowledged) async {
    setState(() {
      _gdprAcknowledged = acknowledged;
      _showGdprDisclosure = false;
    });
    
    // Save GDPR disclosure acknowledgment if user checked the box
    if (acknowledged) {
      final gdprService = ref.read(gdprDisclosureServiceProvider);
      await gdprService.saveAcknowledgment(true);
    }
    
    // Move to first feature tour step
    if (mounted) {
      _pageController.jumpToPage(0);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    print('[Onboarding] Build called - _isCheckingGdpr: $_isCheckingGdpr, _showGdprDisclosure: $_showGdprDisclosure');
    
    // Show loading while checking GDPR status
    if (_isCheckingGdpr) {
      print('[Onboarding] Showing loading indicator');
      return GradientScaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    // Show GDPR disclosure first if this is a new account and not acknowledged
    if (_showGdprDisclosure) {
      print('[GDPR] ✅ Showing GDPR disclosure page');
      return GdprDisclosurePage(
        onContinue: (acknowledged) {
          print('[GDPR] User continued, acknowledged: $acknowledged');
          _onGdprContinue(acknowledged);
        },
      );
    }
    
    print('[GDPR] ⚠️ Skipping GDPR disclosure, showing feature tour');
    
    // Show feature tour steps
    return GradientScaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _completeOnboarding,
                child: const Text('Skip'),
              ),
            ),
            
            // Page view
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _steps.length,
                itemBuilder: (context, index) {
                  final step = _steps[index];
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icon with optional gradient
                        step.gradient != null
                            ? Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  gradient: step.gradient,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.purple.shade200,
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  step.icon,
                                  size: 72,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(
                                step.icon,
                                size: 120,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        const SizedBox(height: 48),
                        Text(
                          step.title,
                          style: Theme.of(context).textTheme.headlineMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          step.description,
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            
            // Page indicators
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _steps.length,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.primary.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
            
            // Navigation buttons
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0)
                    OutlinedButton(
                      onPressed: _previousPage,
                      child: const Text('Back'),
                    )
                  else
                    const SizedBox(width: 80),
                  FilledButton(
                    onPressed: _nextPage,
                    child: Text(_currentPage < _steps.length - 1 ? 'Next' : 'Get Started'),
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

class OnboardingStep {
  final IconData icon;
  final String title;
  final String description;
  final Gradient? gradient;
  
  OnboardingStep({
    required this.icon,
    required this.title,
    required this.description,
    this.gradient,
  });
}




