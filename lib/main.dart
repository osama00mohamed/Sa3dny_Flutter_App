import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:sa3dny/core/constants/app_routes.dart';
import 'package:sa3dny/core/constants/app_theme.dart';
import 'package:sa3dny/core/network/dio_client.dart';
import 'package:sa3dny/core/providers/locale_provider.dart';
import 'package:sa3dny/core/providers/points_provider.dart';
import 'package:sa3dny/features/auth/presentation/views/login/login_view.dart';
import 'package:sa3dny/features/auth/presentation/views/register/register_view.dart';
import 'package:sa3dny/features/auth/presentation/views/register_provider/register_provider_view.dart';
import 'package:sa3dny/features/home/presentation/views/home_view.dart';
import 'package:sa3dny/features/home/presentation/views/provider_home/provider_home_view.dart';
import 'package:sa3dny/features/splash/presentation/views/splash_view.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'package:sa3dny/injection_container.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DioClient.init();
  setupInjection();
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
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: Provider.of<LocaleProvider>(context).locale,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: const SplashView(),
      routes: {
        AppRoutes.login: (_) => const LoginView(),
        AppRoutes.register: (_) => const RegisterView(),
        AppRoutes.home: (_) => const HomeView(),
        AppRoutes.registerProvider: (_) => const RegisterProviderView(),
        AppRoutes.providerHome: (_) => const ProviderHomeView(),
      },
    );
  }
}
