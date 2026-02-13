import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sa3dny/core/providers/locale_provider.dart';

class LanguageSwitcherWidget extends StatelessWidget {
  const LanguageSwitcherWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _buildLocaleBtn(context, 'EN', const Locale('en')),
        const SizedBox(width: 8),
        _buildLocaleBtn(context, 'AR', const Locale('ar')),
      ],
    );
  }

  Widget _buildLocaleBtn(
      BuildContext context, String label, Locale locale) {
    bool isSelected =
        Localizations.localeOf(context).languageCode ==
            locale.languageCode;

    return InkWell(
      onTap: () => Provider.of<LocaleProvider>(
              context,
              listen: false)
          .setLocale(locale),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF007052)
              : Colors.grey[200],
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: TextStyle(
            color:
                isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
