import 'package:flutter/material.dart';
import 'widgets/app_notifier_builder.dart';
import 'theme.dart';
import 'splash.dart';
import 'onboarding.dart';
import 'login.dart';
import 'register.dart';
import 'client_home.dart';
import 'lawyer_home.dart';
import 'lawyer_profile.dart';
import 'lawyer_search.dart';
import 'consultations.dart';
import 'saved_lawyers.dart';
import 'profile.dart';
import 'categories.dart';
import 'services/app_settings.dart';
import 'messages.dart';
import 'assistant.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.instance.loadInitialSettings();
  runApp(const LegalNepalApp());
}

class LegalNepalApp extends StatelessWidget {
  const LegalNepalApp({super.key});

  @override
  Widget build(BuildContext context) {
    final darkTheme = appTheme.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF111827),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF111827),
        foregroundColor: Colors.white,
      ),
      textTheme: appTheme.textTheme.apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
    );

    return AppNotifierBuilder<AppSettings>(
      notifier: AppSettings.instance,
      builder: (context, settings) => MaterialApp(
        title: 'LegalNepal',
        theme: appTheme,
        darkTheme: darkTheme,
        themeMode: settings.darkModeEnabled ? ThemeMode.dark : ThemeMode.light,
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/onboarding': (context) => const OnboardingScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/home': (context) => const ClientHomeScreen(),
          '/lawyer-home': (context) => const LawyerHomeScreen(),
          '/lawyer-profile': (context) => const LawyerProfileScreen(),
          '/lawyer-search': (context) => const LawyerSearchScreen(),
          '/categories': (context) => const LegalCategoriesScreen(),
          '/consultations': (context) => const ConsultationsScreen(),
          '/messages': (context) => const MessagesInboxScreen(),
          '/assistant': (context) => ClientAssistantScreen(
                initialMessage:
                    ModalRoute.of(context)?.settings.arguments as String?,
              ),
          '/saved-lawyers': (context) => const SavedLawyersScreen(),
          '/profile': (context) => const UserProfileScreen(),
        },
      ),
    );
  }
}
