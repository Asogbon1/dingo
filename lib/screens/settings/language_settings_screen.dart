// 3. language_settings_screen.dart
import 'package:flutter/material.dart';

// Simple InheritedNotifier or ChangeNotifier provider to manage global language state instantly
class LanguageProvider extends ChangeNotifier {
  static final LanguageProvider _instance = LanguageProvider._internal();
  factory LanguageProvider() => _instance;
  LanguageProvider._internal();

  String _currentLanguage = 'English (UK)';
  String get currentLanguage => _currentLanguage;

  void setLanguage(String lang) {
    if (_currentLanguage != lang) {
      _currentLanguage = lang;
      notifyListeners();
    }
  }
}

class LanguageSettingsScreen extends StatefulWidget {
  const LanguageSettingsScreen({super.key});

  @override
  State<LanguageSettingsScreen> createState() => _LanguageSettingsScreenState();
}

class _LanguageSettingsScreenState extends State<LanguageSettingsScreen> {
  late String _selectedLanguage;

  final List<Map<String, String>> _languages = [
    {'name': 'English (UK)', 'native': 'English (UK)'},
    {'name': 'English (US)', 'native': 'English (US)'},
    {'name': 'Pidgin (Nigeria)', 'native': 'Naija Pidgin'},
    {'name': 'Yoruba', 'native': 'Èdè Yorùbá'},
    {'name': 'French', 'native': 'Français'},
    {'name': 'Spanish', 'native': 'Español'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedLanguage = LanguageProvider().currentLanguage;
  }

  void _updateLanguage(String lang) {
    setState(() {
      _selectedLanguage = lang;
    });
    // Update globally so the app reflects it immediately
    LanguageProvider().setLanguage(lang);

    // Show a quick confirmation SnackBar to indicate success
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Language updated to $lang"),
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFF8B68F0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1B1428) : Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: brandPurple),
        title: Text(
          _selectedLanguage == 'Yoruba' ? 'Èdè Yiyan' : 'Language Selection',
          style: const TextStyle(
            color: brandPurple,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1B1428) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: isDark ? Border.all(color: Colors.white24) : null,
            ),
            child: Column(
              children: _languages.map((langMap) {
                final langName = langMap['name']!;
                final nativeName = langMap['native']!;
                final bool isSelected = _selectedLanguage == langName;

                return Column(
                  children: [
                    RadioListTile<String>(
                      activeColor: brandPurple,
                      title: Text(
                        langName,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        nativeName,
                        style: TextStyle(
                          color: isDark ? Colors.white60 : Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      value: langName,
                      groupValue: _selectedLanguage,
                      onChanged: (val) {
                        if (val != null) {
                          _updateLanguage(val);
                        }
                      },
                    ),
                    if (langName != _languages.last['name'])
                      Divider(height: 1, color: isDark ? Colors.white24 : Colors.grey.shade200),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}