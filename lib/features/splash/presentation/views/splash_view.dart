import 'package:flutter/material.dart';
import 'package:sa3dny/core/utils/token_storage.dart';
import 'package:sa3dny/features/auth/presentation/views/login/login_view.dart';
import 'package:sa3dny/features/auth/presentation/views/pending_approval/pending_approval_view.dart';
import 'package:sa3dny/features/home/presentation/views/home_view.dart';
import 'package:sa3dny/features/home/presentation/views/provider_home/provider_home_view.dart';
import 'package:sa3dny/features/splash/presentation/widgets/animated_logo.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(const Duration(milliseconds: 3500));
    if (!mounted) return;

   
    final pendingEmail = await TokenStorage.getPendingProviderEmail();
    if (pendingEmail != null && pendingEmail.isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PendingApprovalView(email: pendingEmail),
        ),
      );
      return;
    }

  
    final token = await TokenStorage.getToken();
    if (token == null || token.isEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginView()),
      );
      return;
    }


    final role = await TokenStorage.getRole();
    if (role == 'Provider') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProviderHomeView()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeView()),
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