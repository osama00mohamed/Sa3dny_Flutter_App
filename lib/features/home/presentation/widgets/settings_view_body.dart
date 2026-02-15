import 'package:flutter/material.dart';
import 'package:sa3dny/generated/l10n.dart';
import 'package:sa3dny/core/widgets/language_switcher_widget.dart';

class SettingsViewBody extends StatelessWidget {
  const SettingsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان الصفحة مترجم (الإعدادات / Settings)
          Text(
            S.of(context).settings,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 25),

          // حاوية تغيير اللغة
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // نص توضيحي مترجم (تغيير اللغة / Change Language)
                Text(
                  S.of(context).language, 
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E232C),
                  ),
                ),
                const SizedBox(height: 20),

                // استدعاء الـ Widget الخاص بك (المفترض أنه يدعم الترجمة داخلياً)
                const LanguageSwitcherWidget(),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // زر تسجيل الخروج مترجم (تسجيل الخروج / Logout)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade50,
              foregroundColor: Colors.red,
              minimumSize: const Size(double.infinity, 55),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
                side: BorderSide(color: Colors.red.shade100),
              ),
            ),
            onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
            icon: const Icon(Icons.logout_rounded),
            label: Text(
              S.of(context).logout, // مفتاح الترجمة الخاص بتسجيل الخروج
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}