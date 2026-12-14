import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_localizations.dart';

Future<void> showLanguagePicker(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: appWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: softGold,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 17),
              Text(
                AppLocalizations.of(context).t('choose_language'),
                style: const TextStyle(
                  color: deepMaroon,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              _LanguageOption(
                label: 'English',
                code: 'en',
                selected: appLocale.value.languageCode == 'en',
                onTap: () => _selectLanguage(sheetContext, const Locale('en')),
              ),
              _LanguageOption(
                label: 'Kiswahili',
                code: 'sw',
                selected: appLocale.value.languageCode == 'sw',
                onTap: () => _selectLanguage(sheetContext, const Locale('sw')),
              ),
            ],
          ),
        ),
      ),
    );

void _selectLanguage(BuildContext context, Locale locale) {
  Navigator.pop(context);
  WidgetsBinding.instance.addPostFrameCallback((_) {
    appLocale.value = locale;
  });
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: CircleAvatar(
      radius: 17,
      backgroundColor: selected ? gold : softGold,
      child: Text(
        code.toUpperCase(),
        style: const TextStyle(
          color: deepMaroon,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
    title: Text(
      label,
      style: const TextStyle(color: deepMaroon, fontWeight: FontWeight.w800),
    ),
    trailing: selected
        ? const Icon(Icons.check_circle_rounded, color: gold)
        : const Icon(Icons.circle_outlined, color: softGold),
  );
}
