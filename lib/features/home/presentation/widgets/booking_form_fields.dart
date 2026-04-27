import 'package:flutter/material.dart';
import 'package:sa3dny/generated/l10n.dart'; // استدعاء ملف الترجمة

class BookingInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label; // نص التسمية المترجم
  final String hint;  // نص التلميح المترجم
  final IconData icon;
  final int maxLines;
  final TextInputType keyboardType;

  const BookingInputField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    // نتحقق من اللغة الحالية لضبط اتجاه النص (RTL أو LTR)
    bool isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold, 
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          textAlign: isArabic ? TextAlign.right : TextAlign.left, // محاذاة النص حسب اللغة
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: const Color(0xFF007052)),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Color(0xFF007052), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Colors.red, width: 1),
            ),
          ),
          // رسالة الخطأ أصبحت تأتي من ملف الترجمة أيضاً
          validator: (v) {
            if (v == null || v.isEmpty) {
              return S.of(context).thisIsRequired; 
            }
            return null;
          },
        ),
      ],
    );
  }
}