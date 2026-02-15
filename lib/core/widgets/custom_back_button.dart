import 'package:flutter/material.dart';

class CustomBackButton extends StatelessWidget {
  const CustomBackButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Navigator.pop(context),
      child: Container(
        width: 60,
        height: 45,
        margin: const EdgeInsetsDirectional.only(start: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF007052), 
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF007052),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF007052).withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.white, 
          size: 18,
        ),
      ),
    );
  }
}