import 'package:flutter/material.dart';

class CustomLogoWidget extends StatelessWidget {
  final double height;

  const CustomLogoWidget({
    super.key,
    this.height = 180,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/icons/Green_logo.PNG',
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Text(
            'Logo not found!',
            style: TextStyle(color: Colors.red),
          );
        },
      ),
    );
  }
}
