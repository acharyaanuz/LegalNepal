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
import 'ai_chat.dart';
import 'services/auth_provider.dart';
import 'services/lawyer_provider.dart';
import 'services/consultation_provider.dart';
import 'services/ai_chat_provider.dart';

void main() {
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
        ChangeNotifierProvider(create: (_) => AIChatProvider()),
      ],
      child: MaterialApp(
        title: 'LegalNepal',
        theme: appTheme,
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
          '/saved-lawyers': (context) => const SavedLawyersScreen(),
          '/profile': (context) => const UserProfileScreen(),
          '/ai-chat': (context) => const AIChatScreen(),
        },
      ),
    );
  }
}
