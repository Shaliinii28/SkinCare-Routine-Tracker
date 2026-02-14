import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'data/local/hive_service.dart';
import 'core/services/notification_service.dart';
import 'app/app.dart';
import 'core/constants/app_constants.dart';
import 'features/onboarding/screens/welcome_screen.dart';
import 'features/onboarding/screens/user_setup_screen.dart';

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  bool showWelcome = false;
  bool showUserSetup = false;

  try {
    print('Starting SkinGlow app...');
    
    // Initialize Hive database
    final hiveService = HiveService();
    await hiveService.initialize();
    print('Hive initialized successfully');

    // Initialize notification service
    final notificationService = NotificationService();
    await notificationService.initialize();
    await notificationService.setupRoutineReminders();
    print('Notification service initialized');

    // Check onboarding and user setup status
    try {
      if (Hive.isBoxOpen(AppConstants.settingsBox)) {
        final settingsBox = Hive.box(AppConstants.settingsBox);
        final onboardingCompleted = settingsBox.get('onboarding_completed', defaultValue: false) as bool;
        final userSetupCompleted = settingsBox.get('user_setup_completed', defaultValue: false) as bool;
        
        showWelcome = !onboardingCompleted;
        showUserSetup = onboardingCompleted && !userSetupCompleted;
        
        print('Onboarding: ${onboardingCompleted ? "completed" : "needed"}');
        print('User setup: ${userSetupCompleted ? "completed" : "needed"}');
      } else {
        print('Settings box not available');
        showWelcome = false;
        showUserSetup = false;
      }
    } catch (e) {
      print('Error checking status: $e');
      showWelcome = false;
      showUserSetup = false;
    }
  } catch (e, stackTrace) {
    print('FATAL ERROR during initialization:');
    print('Error: $e');
    print('Stack trace: $stackTrace');
    
    // Show error dialog instead of crashing
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text(
                    'Initialization Error',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error: $e',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Please try:\n1. Reinstalling the app\n2. Clearing app data\n3. Checking if you ran: flutter pub run build_runner build',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return;
  }

  // Run app
  print('Starting app interface...');
  runApp(
    ProviderScope(
      child: MainApp(
        showWelcome: showWelcome,
        showUserSetup: showUserSetup,
      ),
    ),
  );
  print('App started successfully!');
}

/// Main app wrapper to handle welcome and user setup screens
class MainApp extends StatelessWidget {
  final bool showWelcome;
  final bool showUserSetup;

  const MainApp({
    super.key,
    required this.showWelcome,
    required this.showUserSetup,
  });

  @override
  Widget build(BuildContext context) {
    if (showWelcome) {
      return MaterialApp(
        title: 'Skincare Routine Tracker',
        debugShowCheckedModeBanner: false,
        home: const WelcomeScreen(),
        routes: {
          '/setup': (context) => const UserSetupScreen(),
          '/home': (context) => const SkinGlowApp(),
        },
      );
    }
    
    if (showUserSetup) {
      return MaterialApp(
        title: 'Skincare Routine Tracker',
        debugShowCheckedModeBanner: false,
        home: const UserSetupScreen(),
        routes: {
          '/home': (context) => const SkinGlowApp(),
        },
      );
    }
    
    return const SkinGlowApp();
  }
}