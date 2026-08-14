import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dingo/providers/theme_provider.dart';

class AppearanceSettingsScreen extends StatelessWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final themeProvider = Provider.of<ThemeProvider>(context);

    // Determine current string value based on global ThemeMode
    String currentVal = 'System';
    if (themeProvider.themeMode == ThemeMode.light) currentVal = 'Light';
    if (themeProvider.themeMode == ThemeMode.dark) currentVal = 'Dark';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Appearance',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose your preferred theme mode for Dingo.',
              style: TextStyle(color: Colors.black54, fontSize: 14),
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildThemeTile(
                    context: context,
                    title: 'System Default',
                    subtitle: 'Automatically match device settings',
                    icon: Icons.brightness_auto_rounded,
                    value: 'System',
                    groupValue: currentVal,
                    brandPurple: brandPurple,
                    onChanged: (val) => themeProvider.setThemeMode(ThemeMode.system),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildThemeTile(
                    context: context,
                    title: 'Light Mode',
                    subtitle: 'Clean and bright interface',
                    icon: Icons.light_mode_rounded,
                    value: 'Light',
                    groupValue: currentVal,
                    brandPurple: brandPurple,
                    onChanged: (val) => themeProvider.setThemeMode(ThemeMode.light),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildThemeTile(
                    context: context,
                    title: 'Dark Mode',
                    subtitle: 'Easy on the eyes in low light',
                    icon: Icons.dark_mode_rounded,
                    value: 'Dark',
                    groupValue: currentVal,
                    brandPurple: brandPurple,
                    onChanged: (val) => themeProvider.setThemeMode(ThemeMode.dark),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
    required String groupValue,
    required Color brandPurple,
    required ValueChanged<String?> onChanged,
  }) {
    final bool isSelected = groupValue == value;

    return RadioListTile<String>(
      value: value,
      groupValue: groupValue,
      activeColor: brandPurple,
      title: Row(
        children: [
          Icon(icon, size: 20, color: isSelected ? brandPurple : Colors.grey),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: isSelected ? brandPurple : null,
            ),
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(left: 32.0, top: 2),
        child: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ),
      onChanged: (val) {
        onChanged(val);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Theme changed to $value mode"),
            duration: const Duration(seconds: 1),
            backgroundColor: brandPurple,
          ),
        );
      },
    );
  }
}