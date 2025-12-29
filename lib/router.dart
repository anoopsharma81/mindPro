import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'features/dashboard/dashboard_page.dart';
import 'features/reflections/presentation/reflections_list_page.dart';
import 'features/reflections/presentation/reflection_edit_page.dart';
import 'features/reflections/presentation/reflection_input_method_page.dart';
import 'features/collective_reflection/presentation/collective_reflection_page.dart';
import 'features/collective_reflection/presentation/saved_collective_reflections_page.dart';
import 'features/export/export_page.dart';
import 'features/auth/login_page.dart';
import 'features/auth/signup_page.dart';
import 'features/profile/profile_page.dart';
import 'features/settings/settings_page.dart';
import 'features/learning_loops/presentation/learning_loop_page.dart';
import 'features/metanoia/presentation/metanoia_reflections_list_page.dart';
import 'features/metanoia/presentation/metanoia_reflection_edit_page.dart';
import 'features/search/presentation/search_page.dart';
import 'features/notifications/presentation/notifications_page.dart';
import 'features/cognitive_graph/presentation/cognitive_graph_page.dart';

GoRouter createRouter() => GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final user = FirebaseAuth.instance.currentUser;
    final isAuthRoute = state.matchedLocation == '/login' || state.matchedLocation == '/signup';
    
    // Redirect to login if not authenticated and not on auth route
    if (user == null && !isAuthRoute) {
      return '/login';
    }
    
    // Redirect to home if authenticated and on auth route
    if (user != null && isAuthRoute) {
      return '/';
    }
    
    return null;
  },
  routes: [
    // Auth routes
    GoRoute(path: '/login', builder: (c, s) => const LoginPage()),
    GoRoute(path: '/signup', builder: (c, s) => const SignupPage()),
    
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
    GoRoute(path: '/export', builder: (c, s) => const ExportPage()),
    GoRoute(path: '/profile', builder: (c, s) => const ProfilePage()),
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
