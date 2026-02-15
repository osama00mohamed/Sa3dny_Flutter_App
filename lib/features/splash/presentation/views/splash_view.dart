import 'package:flutter/material.dart';
import 'package:sa3dny/features/auth/login/presentation/views/login_view.dart';
import 'package:sa3dny/features/splash/presentation/views/widgets/animated_logo.dart';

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

    Future.delayed(const Duration(milliseconds: 3500), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginView()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color.fromARGB(255, 0, 96, 71),
      body: Center(child: AnimatedLogo()),
    );
  }
}
