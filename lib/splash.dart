import 'package:flutter/material.dart';

import 'api_service.dart';
import 'theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _continue();
  }

  Future<void> _continue() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    var route = '/onboarding';
    final token = await ApiService.instance.accessToken;
    if (token != null) {
      try {
        final user = await ApiService.instance.currentUser();
        route = user['role'] == 'lawyer' ? '/lawyer-dashboard' : '/home';
      } on ApiException {
        await ApiService.instance.logout();
      }
    }
    if (mounted) Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.balance, size: 80, color: Colors.white),
            SizedBox(height: 20),
            Text(
              'LegalNepal',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Legal Support, Made Accessible.',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
