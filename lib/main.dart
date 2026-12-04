import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
import 'services/auth_provider.dart';
import 'services/lawyer_provider.dart';
import 'services/consultation_provider.dart';
import 'services/legal_content_provider.dart';
import 'services/app_settings.dart';
import 'messages.dart';
import 'assistant.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LegalNepalApp());
}

class LegalNepalApp extends StatelessWidget {
  const LegalNepalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => LawyerProvider()),
        ChangeNotifierProvider(create: (_) => ConsultationProvider()),
        ChangeNotifierProvider(create: (_) => LegalContentProvider()),
        ChangeNotifierProvider(create: (_) => AppSettings()),
      ],
      child: Consumer<AppSettings>(
        builder: (context, settings, _) => MaterialApp(
          title: 'LegalNepal',
          theme: appTheme,
          darkTheme: appTheme.copyWith(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF111827),
            colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primary, brightness: Brightness.dark),
            appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF111827),
                foregroundColor: Colors.white),
            textTheme: appTheme.textTheme
                .apply(bodyColor: Colors.white, displayColor: Colors.white),
          ),
          themeMode:
              settings.darkModeEnabled ? ThemeMode.dark : ThemeMode.light,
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
      ),
    );
  }
}
