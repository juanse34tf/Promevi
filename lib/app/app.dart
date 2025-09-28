import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';

import 'theme.dart';
import 'routes.dart';
import '../core/services/firebase_service.dart';
import '../core/services/ai_service.dart';

class PromeviApp extends ConsumerStatefulWidget {
  const PromeviApp({super.key});

  @override
  ConsumerState<PromeviApp> createState() => _PromeviAppState();
}

class _PromeviAppState extends ConsumerState<PromeviApp> {
  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    try {
      // Initialize AI Service
      AIService().initialize();

      // Enable offline support for Firebase
      await FirebaseService().enableOfflineSupport();
    } catch (e) {
      // Log error but don't break the app
      debugPrint('Error initializing services: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PROMEVI - Triage Digital',
      debugShowCheckedModeBanner: false,

      // Theme Configuration
      theme: AppTheme.lightTheme,

      // Routing Configuration
      routerConfig: AppRoutes.router,

      // Localization
      supportedLocales: const [
        Locale('es', 'CO'), // Spanish (Colombia)
        Locale('en', 'US'), // English (US) - fallback
      ],
      locale: const Locale('es', 'CO'),

      // Material Design Configuration
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.0), // Prevent system font scaling
          ),
          child: child!,
        );
      },

    );
  }
}

// ==================== APP INITIALIZATION ====================

class AppInitializer extends StatefulWidget {
  final Widget child;

  const AppInitializer({
    super.key,
    required this.child,
  });

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  bool _isInitialized = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Initialize Firebase if not already initialized
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return MaterialApp(
        home: Scaffold(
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
                const Text(
                  'Error al inicializar la aplicación',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _error = null;
                      _isInitialized = false;
                    });
                    _initializeApp();
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return MaterialApp(
        home: Scaffold(
          backgroundColor: AppTheme.lightBlue,
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: AppTheme.homeGradient,
              ),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // PROMEVI Logo placeholder
                  Icon(
                    Icons.medical_services,
                    size: 80,
                    color: Colors.white,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'PROMEVI',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Triage Digital Inteligente',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 48),
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Inicializando...',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return widget.child;
  }
}

// ==================== ERROR BOUNDARY ====================

class AppErrorBoundary extends StatelessWidget {
  final Widget child;
  final String? error;

  const AppErrorBoundary({
    super.key,
    required this.child,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return MaterialApp(
        home: Scaffold(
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
                const Text(
                  'Algo salió mal',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    // Restart app logic would go here
                  },
                  child: const Text('Reiniciar aplicación'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return child;
  }
}

// ==================== NETWORK STATUS ====================

class NetworkStatusNotifier extends ChangeNotifier {
  bool _isConnected = true;

  bool get isConnected => _isConnected;

  void updateConnectionStatus(bool isConnected) {
    if (_isConnected != isConnected) {
      _isConnected = isConnected;
      notifyListeners();
    }
  }
}

// ==================== APP CONSTANTS ====================

class AppConstants {
  static const String appName = 'PROMEVI';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Plataforma de Triage Digital Médico';

  // Support contacts
  static const String supportEmail = 'soporte@promevi.com';
  static const String emergencyNumber = '123';
  static const String supportPhone = '+57 1 234 5678';

  // URLs
  static const String privacyPolicyUrl = 'https://promevi.com/privacy';
  static const String termsOfServiceUrl = 'https://promevi.com/terms';
  static const String aboutUrl = 'https://promevi.com/about';

  // Analytics events
  static const String eventAppOpened = 'app_opened';
  static const String eventTriageStarted = 'triage_started';
  static const String eventTriageCompleted = 'triage_completed';
  static const String eventEmergencyTriggered = 'emergency_triggered';
  static const String eventChatStarted = 'chat_started';

  // Cache keys
  static const String cacheKeyUserData = 'user_data';
  static const String cacheKeyTriageHistory = 'triage_history';
  static const String cacheKeySymptoms = 'symptoms_data';
}