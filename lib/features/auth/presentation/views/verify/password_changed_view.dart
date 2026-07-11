import 'package:flutter/material.dart';
import 'package:sa3dny/core/constants/app_routes.dart';
import 'package:sa3dny/features/auth/presentation/views/login/widgets/custom_button.dart';
import 'package:sa3dny/generated/l10n.dart';

class PasswordChangedView extends StatelessWidget {
  const PasswordChangedView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle,
                size: 100, color: Color(0xFF25D366)),
            const SizedBox(height: 32),
            Text(
              S.of(context).passwordChangedTitle,
              style: const TextStyle(
                  fontSize: 26, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              S.of(context).passwordChangedDescription,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            CustomButton(
              text: S.of(context).backToLogin,
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                (_) => false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
