import 'package:flutter/material.dart';
import 'widgets/register_provider_view_body.dart';

class RegisterProviderView extends StatelessWidget {
  const RegisterProviderView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(child: RegisterProviderViewBody()),
    );
  }
}