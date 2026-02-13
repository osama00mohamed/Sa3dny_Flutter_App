import 'package:flutter/material.dart';
import 'package:sa3dny/generated/l10n.dart';

class DontHaveAnAccountWidget extends StatelessWidget {
  const DontHaveAnAccountWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(

          S.of(context).Youdonothaveanaccount, 
          style: const TextStyle(color: Colors.grey, fontSize: 14),
        ),
        GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, '/register');
          },
          child: Text(
            " ${S.of(context).registerNow}", 
            style: const TextStyle(
              color: Color(0xFF007052),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}