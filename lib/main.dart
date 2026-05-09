// FILE: lib/main.dart
// ACTION: Replace your existing main.dart with this file.
// CHANGE: Added PointsProvider alongside LocaleProvider via MultiProvider.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa3dny/core/providers/locale_provider.dart';
import 'package:sa3dny/core/providers/points_provider.dart';
import 'package:sa3dny/core/utils/dio_client.dart';
import 'package:sa3dny/features/auth/login/presentation/views/login_view.dart';
import 'package:sa3dny/features/auth/register/presentation/views/register_view.dart';
import 'package:sa3dny/features/home/presentation/views/home_view.dart';
import 'package:sa3dny/features/splash/presentation/views/splash_view.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DioClient.init();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => PointsProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: Provider.of<LocaleProvider>(context).locale,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        primaryColor: const Color(0xFF007052),
        useMaterial3: true,
      ),
      home: const SplashView(),
      routes: {
        '/login':    (context) => const LoginView(),
        '/register': (context) => const RegisterView(),
        '/home':     (context) => const HomeView(),
      },
    );
  }
}
