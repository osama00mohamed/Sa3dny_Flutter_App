import 'package:flutter/material.dart';
import 'package:sa3dny/features/auth/login/presentation/views/login_view.dart';
import 'package:sa3dny/features/home/presentation/views/home_view.dart';
import 'package:sa3dny/features/splash/presentation/views/widgets/animated_logo.dart';
import 'package:sa3dny/core/utils/token_storage.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  static const String routeName = "splashView";
  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  void _navigateToNextScreen() async {
    await Future.delayed(const Duration(milliseconds: 3500));
    
    final String? token = await TokenStorage.getToken();

    if (!mounted) return;

    if (token != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeView()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginView()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF006047),
      body: Center(child: AnimatedLogo()),
    );
  }
}