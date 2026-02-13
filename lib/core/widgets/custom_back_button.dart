import 'package:flutter/material.dart';

class CustomBackButton extends StatelessWidget {
  const CustomBackButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Navigator.pop(context),
      child: Container(
        // تم تكبير الحجم قليلاً ليكون مناسباً للاستخدام المتكرر
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFE8ECF4),
            width: 1.2, // زيادة سمك الإطار قليلاً للوضوح
          ),
        ),
        child: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.black,
          size: 20, // تكبير حجم الأيقونة لتتناسب مع الحجم الجديد
        ),
      ),
    );
  }
}