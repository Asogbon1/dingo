import 'package:flutter/material.dart';
import 'package:dingo/screens/settings/appearance_settings_screen.dart';
import 'package:dingo/screens/settings/promo_codes_screen.dart';
import 'package:dingo/screens/settings/notifications_settings_screen.dart';
import 'package:dingo/screens/settings/language_settings_screen.dart';
import 'package:dingo/screens/settings/faq_screen.dart';
import 'package:dingo/screens/settings/privacy_terms_screen.dart';
import 'package:dingo/screens/settings/delete_account_screen.dart';

class SettingsBottomSheet extends StatelessWidget {
  const SettingsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1428) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Hugs content size smoothly
        children: [
          // Drag Handle bar at the top
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Settings & Preferences',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.close,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          Divider(
            color: isDark ? Colors.white24 : const Color(0xFFEEEEEE),
          ),

          // Scrollable Settings List
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                _buildOption(
                  context: context,
                  icon: Icons.local_offer_outlined,
                  title: 'Promo codes & Perks',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PromoCodesScreen(),
                      ),
                    );
                  },
                ),
                _buildOption(
                  context: context,
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationsSettingsScreen(),
                      ),
                    );
                  },
                ),
                _buildOption(
                  context: context,
                  icon: Icons.language,
                  title: 'Language',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LanguageSettingsScreen(),
                      ),
                    );
                  },
                ),
                _buildOption(
                  context: context,
                  icon: Icons.brightness_6_outlined,
                  title: 'Appearance',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AppearanceSettingsScreen(),
                      ),
                    );
                  },
                ),
                _buildOption(
                  context: context,
                  icon: Icons.help_outline,
                  title: 'FAQ & Help Center',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FaqScreen(),
                      ),
                    );
                  },
                ),
                _buildOption(
                  context: context,
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy & Terms',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PrivacyTermsScreen(),
                      ),
                    );
                  },
                ),
                Divider(
                  height: 24,
                  color: isDark ? Colors.white24 : const Color(0xFFEEEEEE),
                ),
                _buildOption(
                  context: context,
                  icon: Icons.delete_outline,
                  title: 'Delete account & data',
                  textColor: Colors.red,
                  iconColor: Colors.red,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DeleteAccountScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 12),
          Text(
            'Dingo v1.0.0',
            style: TextStyle(
              color: isDark ? Colors.white60 : Colors.grey[500],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final resolvedTextColor = textColor ?? (isDark ? Colors.white : Colors.black);
    final resolvedIconColor = iconColor ?? (isDark ? Colors.white70 : Colors.black87);

    return Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: resolvedIconColor),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: resolvedTextColor,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}