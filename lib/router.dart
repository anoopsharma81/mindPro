import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'features/dashboard/dashboard_page.dart';
import 'services/onboarding_service.dart';
import 'features/profile/profile_repository.dart';
import 'features/reflections/presentation/reflections_list_page.dart';
import 'features/reflections/presentation/reflection_edit_page.dart';
import 'features/reflections/presentation/reflection_input_method_page.dart';
import 'features/collective_reflection/presentation/collective_reflection_page.dart';
import 'features/collective_reflection/presentation/saved_collective_reflections_page.dart';
import 'features/collective_reflection/presentation/collective_reflection_detail_page.dart';
import 'features/export/export_page.dart';
import 'features/auth/login_page.dart';
import 'features/auth/signup_page.dart';
import 'features/auth/email_verification_page.dart';
import 'features/profile/profile_page.dart';
import 'features/profile/achievements_page.dart';
import 'features/settings/settings_page.dart';
import 'features/learning_loops/presentation/learning_loop_page.dart';
import 'features/metanoia/presentation/metanoia_reflections_list_page.dart';
import 'features/metanoia/presentation/metanoia_reflection_edit_page.dart';
import 'features/search/presentation/search_page.dart';
import 'features/notifications/presentation/notifications_page.dart';
import 'features/cognitive_graph/presentation/cognitive_graph_page.dart';
import 'features/onboarding/onboarding_page.dart';

GoRouter createRouter() => GoRouter(
  initialLocation: '/',
  redirect: (context, state) async {
    final user = FirebaseAuth.instance.currentUser;
    final isAuthRoute = state.matchedLocation == '/login' || 
                        state.matchedLocation == '/signup' ||
                        state.matchedLocation == '/email-verification';
    final isOnboardingRoute = state.matchedLocation == '/onboarding';
    
    // Redirect to login if not authenticated and not on auth route
    if (user == null && !isAuthRoute) {
      return '/login';
    }
    
    // If authenticated, check email verification first
    if (user != null) {
      // Reload user to get latest verification status
      try {
        await user.reload();
        final currentUser = FirebaseAuth.instance.currentUser;
        final isEmailVerified = currentUser?.emailVerified ?? false;
        
        // If email not verified and not already on verification page, redirect there
        if (!isEmailVerified && state.matchedLocation != '/email-verification') {
          // Allow access to auth routes and onboarding (for OAuth users who skip email)
          if (!isAuthRoute && !isOnboardingRoute) {
            return '/email-verification';
          }
        }
        
        // If email is verified and on verification page, proceed to next step
        if (isEmailVerified && state.matchedLocation == '/email-verification') {
          // Check onboarding next
          try {
            final onboardingService = OnboardingService();
            final hasCompleted = await onboardingService.hasCompletedOnboarding();
            if (!hasCompleted) {
              return '/onboarding';
            }
            return '/';
          } catch (e) {
            print('[Router] Error checking onboarding: $e');
            return '/';
          }
        }
      } catch (e) {
        print('[Router] Error reloading user: $e');
        // Continue with normal flow if reload fails
      }
    }
    
    // Redirect to home if authenticated and on auth route
    if (user != null && isAuthRoute && state.matchedLocation != '/email-verification') {
      // Check email verification first
      final isEmailVerified = user.emailVerified;
      if (!isEmailVerified) {
        return '/email-verification';
      }
      
      // Check if onboarding is needed
      try {
        final onboardingService = OnboardingService();
        final hasCompleted = await onboardingService.hasCompletedOnboarding();
        
        if (!hasCompleted) {
          return '/onboarding';
        }
        
        // If onboarding is completed, allow access (don't force it again)
        // GDPR should be shown during onboarding, not after
      } catch (e) {
        // If there's an error checking onboarding, allow access
        // (better to show app than block user)
        print('[Router] Error checking onboarding: $e');
      }
      return '/';
    }
    
    // If authenticated, check onboarding completion
    if (user != null && !isAuthRoute && !isOnboardingRoute) {
      // Email verification already checked above
      final isEmailVerified = user.emailVerified;
      if (!isEmailVerified) {
        return '/email-verification';
      }
      
      try {
        final onboardingService = OnboardingService();
        final hasCompleted = await onboardingService.hasCompletedOnboarding();
        
        // If onboarding is not completed, redirect to onboarding
        if (!hasCompleted) {
          return '/onboarding';
        }
        
        // If onboarding is completed, check if GDPR was acknowledged
        // Only force onboarding if account is new AND GDPR not acknowledged
        if (hasCompleted) {
          try {
            final profileRepo = ProfileRepository();
            final profile = await profileRepo.getProfile();
            if (profile != null) {
              final accountAge = DateTime.now().difference(profile.createdAt);
              // Only force onboarding if account is very new (less than 1 hour)
              // AND onboarding was completed very recently (within last 5 minutes)
              // This prevents infinite loops while still catching users who skipped GDPR
              if (accountAge.inHours < 1) {
                final completionTime = await onboardingService.getCompletionTimestamp();
                if (completionTime != null) {
                  final timeSinceCompletion = DateTime.now().difference(completionTime);
                  // If onboarding was just completed (within 5 min), don't force it again
                  // This prevents the loop when user clicks "Get Started"
                  if (timeSinceCompletion.inMinutes < 5) {
                    print('[Router] Onboarding just completed (${timeSinceCompletion.inSeconds}s ago), allowing access');
                    return null; // Allow access
                  }
                }
                // Account is new but onboarding was completed more than 5 min ago
                // Check if GDPR was acknowledged - if not, we should show it
                // But for now, respect the onboarding completion to avoid loops
                print('[Router] New account but onboarding completed, allowing access');
              }
            }
          } catch (e) {
            // If we can't check profile, continue with normal flow
            print('[Router] Could not check profile age: $e');
          }
        }
      } catch (e) {
        // If there's an error checking onboarding, allow access
        print('[Router] Error checking onboarding: $e');
      }
    }
    
    return null;
  },
  routes: [
    // Auth routes
    GoRoute(path: '/login', builder: (c, s) => const LoginPage()),
    GoRoute(path: '/signup', builder: (c, s) => const SignupPage()),
    GoRoute(
      path: '/email-verification',
      builder: (c, s) => EmailVerificationPage(routeState: s),
    ),
    
    // Onboarding route
    GoRoute(path: '/onboarding', builder: (c, s) => const OnboardingPage()),
    
    // Main app routes (require auth)
    GoRoute(path: '/', builder: (c, s) => const DashboardPage()),
    GoRoute(path: '/reflections', builder: (c, s) => const ReflectionsListPage()),
    GoRoute(path: '/reflections/input-method', builder: (c, s) => const ReflectionInputMethodPage()),
    GoRoute(path: '/reflections/new', builder: (c, s) => const ReflectionEditPage()),
    GoRoute(path: '/reflections/:id', builder: (c, s) => ReflectionEditPage(id: s.pathParameters['id'])),
    GoRoute(
      path: '/reflections/:reflectionId/learning-loop',
      builder: (c, s) => LearningLoopPage(
        reflectionId: s.pathParameters['reflectionId']!,
      ),
    ),
    GoRoute(path: '/collective-reflection', builder: (c, s) => const CollectiveReflectionPage()),
    GoRoute(path: '/collective-reflection/saved', builder: (c, s) => const SavedCollectiveReflectionsPage()),
    GoRoute(
      path: '/collective-reflection/:id',
      builder: (c, s) => CollectiveReflectionDetailPage(id: s.pathParameters['id']!),
    ),
    GoRoute(path: '/export', builder: (c, s) => const ExportPage()),
    GoRoute(path: '/profile', builder: (c, s) => const ProfilePage()),
    GoRoute(path: '/achievements', builder: (c, s) => const AchievementsPage()),
    GoRoute(path: '/settings', builder: (c, s) => const SettingsPage()),
    GoRoute(path: '/search', builder: (c, s) => const SearchPage()),
    GoRoute(path: '/notifications', builder: (c, s) => const NotificationsPage()),
    GoRoute(path: '/cognitive-graph', builder: (c, s) => const CognitiveGraphPage()),
    
    // Metanoia reflection routes
    GoRoute(path: '/metanoia', builder: (c, s) => const MetanoiaReflectionsListPage()),
    GoRoute(path: '/metanoia/new', builder: (c, s) => const MetanoiaReflectionEditPage()),
    GoRoute(path: '/metanoia/:id', builder: (c, s) => MetanoiaReflectionEditPage(id: s.pathParameters['id'])),
  ],
);
