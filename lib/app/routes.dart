import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Screens imports
import '../features/home/screens/home_screen.dart';
import '../features/symptoms/screens/symptoms_screen.dart';
import '../features/chat/screens/medical_chat_screen.dart';
// import '../features/auth/screens/login_screen.dart';
// import '../features/auth/screens/register_screen.dart';
// import '../features/auth/screens/profile_setup_screen.dart';
// import '../features/triage/screens/triage_result_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String profileSetup = '/profile-setup';
  static const String home = '/home';
  static const String symptoms = '/symptoms';
  static const String chat = '/chat';
  static const String triageResult = '/triage-result';
  static const String profile = '/profile';
  static const String history = '/history';
  static const String emergency = '/emergency';
  static const String consultation = '/consultation';

  static final GoRouter router = GoRouter(
    initialLocation: _getInitialRoute(),
    redirect: _handleRedirect,
    routes: [
      // ==================== AUTH ROUTES ====================
      GoRoute(
        path: login,
        name: 'login',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Login Screen - To be implemented')),
        ),
      ),

      GoRoute(
        path: register,
        name: 'register',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Register Screen - To be implemented')),
        ),
      ),

      GoRoute(
        path: profileSetup,
        name: 'profile-setup',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Profile Setup Screen - To be implemented')),
        ),
      ),

      // ==================== MAIN APP ROUTES ====================
      GoRoute(
        path: home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),

      GoRoute(
        path: symptoms,
        name: 'symptoms',
        builder: (context, state) => const SymptomsScreen(),
      ),

      GoRoute(
        path: '$chat/:chatId',
        name: 'chat',
        builder: (context, state) {
          final chatId = state.pathParameters['chatId']!;
          return MedicalChatScreen(chatId: chatId);
        },
      ),

      GoRoute(
        path: '$triageResult/:resultId',
        name: 'triage-result',
        builder: (context, state) {
          final resultId = state.pathParameters['resultId']!;
          return Scaffold(
            body: Center(child: Text('Triage Result Screen - ID: $resultId - To be implemented')),
          );
        },
      ),

      // ==================== PROFILE & SETTINGS ROUTES ====================
      GoRoute(
        path: profile,
        name: 'profile',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Profile Screen - To be implemented')),
        ),
      ),

      GoRoute(
        path: history,
        name: 'history',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('History Screen - To be implemented')),
        ),
      ),

      // ==================== MEDICAL ROUTES ====================
      GoRoute(
        path: emergency,
        name: 'emergency',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Emergency Screen - To be implemented')),
        ),
      ),

      GoRoute(
        path: consultation,
        name: 'consultation',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Consultation Screen - To be implemented')),
        ),
      ),

      // ==================== CATCH-ALL ROUTE ====================
      GoRoute(
        path: '/',
        redirect: (context, state) => _getInitialRoute(),
      ),
    ],

    // ==================== ERROR HANDLING ====================
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Error 404',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Página no encontrada',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(home),
              child: const Text('Ir al inicio'),
            ),
          ],
        ),
      ),
    ),
  );

  // ==================== HELPER METHODS ====================

  static String _getInitialRoute() {
    // For testing purposes, bypass authentication
    return home;

    // Original auth logic (commented for testing):
    // final user = FirebaseAuth.instance.currentUser;
    // if (user == null) {
    //   return login;
    // }
    // return home;
  }

  static String? _handleRedirect(BuildContext context, GoRouterState state) {
    // Temporarily disable authentication redirects for testing
    return null;

    // Original auth logic (commented for testing):
    // final user = FirebaseAuth.instance.currentUser;
    // final isAuthenticated = user != null;
    // final isAuthRoute = state.matchedLocation.startsWith('/login') ||
    //                    state.matchedLocation.startsWith('/register');

    // // If user is not authenticated and trying to access protected routes
    // if (!isAuthenticated && !isAuthRoute) {
    //   return login;
    // }

    // // If user is authenticated and trying to access auth routes
    // if (isAuthenticated && isAuthRoute) {
    //   return home;
    // }

    // // Check if user needs to complete profile setup
    // if (isAuthenticated && _needsProfileSetup(user)) {
    //   if (state.matchedLocation != profileSetup) {
    //     return profileSetup;
    //   }
    // }

    // return null; // No redirect needed
  }

  static bool _needsProfileSetup(User user) {
    // This would normally check user data from Firestore
    // For now, we'll check if displayName is empty (indicating incomplete profile)
    return user.displayName == null || user.displayName!.isEmpty;
  }

  // ==================== NAVIGATION HELPERS ====================

  static void goToLogin(BuildContext context) {
    context.go(login);
  }

  static void goToRegister(BuildContext context) {
    context.go(register);
  }

  static void goToHome(BuildContext context) {
    context.go(home);
  }

  static void goToSymptoms(BuildContext context) {
    context.go(symptoms);
  }

  static void goToChat(BuildContext context, String chatId) {
    context.go('$chat/$chatId');
  }

  static void goToTriageResult(BuildContext context, String resultId) {
    context.go('$triageResult/$resultId');
  }

  static void goToProfile(BuildContext context) {
    context.go(profile);
  }

  static void goToHistory(BuildContext context) {
    context.go(history);
  }

  static void goToEmergency(BuildContext context) {
    context.go(emergency);
  }

  static void goToConsultation(BuildContext context) {
    context.go(consultation);
  }

  // ==================== EMERGENCY NAVIGATION ====================

  static void goToEmergencyWithData(BuildContext context, Map<String, dynamic> emergencyData) {
    context.go(emergency, extra: emergencyData);
  }

  static void showEmergencyDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red.shade700),
            const SizedBox(width: 8),
            const Text('EMERGENCIA MÉDICA'),
          ],
        ),
        content: const Text(
          'Se ha detectado una posible emergencia médica. Se recomienda:\n\n'
          '1. Llamar al 123 INMEDIATAMENTE\n'
          '2. Acudir a urgencias más cercanas\n'
          '3. No esperar cita médica\n\n'
          '¿Desea que PROMEVI le ayude a contactar servicios de emergencia?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.go(emergency);
            },
            child: const Text('LLAMAR 123'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  // ==================== DEEP LINKING HELPERS ====================

  static String buildChatLink(String chatId) {
    return '$chat/$chatId';
  }

  static String buildTriageResultLink(String resultId) {
    return '$triageResult/$resultId';
  }

  // ==================== ROUTE INFORMATION ====================

  static bool isAuthRoute(String route) {
    return route == login || route == register || route == profileSetup;
  }

  static bool isProtectedRoute(String route) {
    return !isAuthRoute(route);
  }

  static bool isMedicalRoute(String route) {
    return route == symptoms ||
           route.startsWith(chat) ||
           route.startsWith(triageResult) ||
           route == emergency ||
           route == consultation;
  }

  // ==================== BREADCRUMB NAVIGATION ====================

  static List<Map<String, String>> getBreadcrumbs(String currentRoute) {
    final breadcrumbs = <Map<String, String>>[];

    breadcrumbs.add({'title': 'Inicio', 'route': home});

    if (currentRoute.startsWith(chat)) {
      breadcrumbs.add({'title': 'Síntomas', 'route': symptoms});
      breadcrumbs.add({'title': 'Consulta', 'route': currentRoute});
    } else if (currentRoute.startsWith(triageResult)) {
      breadcrumbs.add({'title': 'Resultado', 'route': currentRoute});
    } else if (currentRoute == symptoms) {
      breadcrumbs.add({'title': 'Síntomas', 'route': symptoms});
    } else if (currentRoute == profile) {
      breadcrumbs.add({'title': 'Perfil', 'route': profile});
    } else if (currentRoute == history) {
      breadcrumbs.add({'title': 'Historial', 'route': history});
    }

    return breadcrumbs;
  }
}