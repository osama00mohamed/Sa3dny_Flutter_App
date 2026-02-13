import 'package:flutter/material.dart';
import 'package:sa3dny/features/auth/register/presentation/widgets/register_view_body.dart';


class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  static const String routeName = "registerView";

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RegisterViewBody(),
      ),
    );
  }
}