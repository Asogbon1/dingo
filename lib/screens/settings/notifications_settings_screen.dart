// 2. notifications_settings_screen.dart
import 'package:flutter/material.dart';

class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  State<NotificationsSettingsScreen> createState() => _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState extends State<NotificationsSettingsScreen> {
  bool _pushNotifications = true;
  bool _orderUpdates = true;
  bool _promosAndOffers = false;
  bool _soundAndVibration = true;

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
        title: const Text(
          "Notifications Settings",
          style: TextStyle(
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
              children: [
                SwitchListTile(
                  activeColor: brandPurple,
                  title: Text(
                    "Push Notifications",
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    "Receive alerts when using Dingo",
                    style: TextStyle(color: isDark ? Colors.white60 : Colors.grey, fontSize: 12),
                  ),
                  value: _pushNotifications,
                  onChanged: (val) => setState(() => _pushNotifications = val),
                ),
                Divider(height: 1, color: isDark ? Colors.white24 : Colors.grey.shade200),
                SwitchListTile(
                  activeColor: brandPurple,
                  title: Text(
                    "Live Order Updates",
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    "Get real-time status feeds from your driver",
                    style: TextStyle(color: isDark ? Colors.white60 : Colors.grey, fontSize: 12),
                  ),
                  value: _orderUpdates,
                  onChanged: (val) => setState(() => _orderUpdates = val),
                ),
                Divider(height: 1, color: isDark ? Colors.white24 : Colors.grey.shade200),
                SwitchListTile(
                  activeColor: brandPurple,
                  title: Text(
                    "Promos & Special Offers",
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    "Be the first to hear about discounts and deals",
                    style: TextStyle(color: isDark ? Colors.white60 : Colors.grey, fontSize: 12),
                  ),
                  value: _promosAndOffers,
                  onChanged: (val) => setState(() => _promosAndOffers = val),
                ),
                Divider(height: 1, color: isDark ? Colors.white24 : Colors.grey.shade200),
                SwitchListTile(
                  activeColor: brandPurple,
                  title: Text(
                    "Sound & Vibration",
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    "Play sounds for alerts and notifications",
                    style: TextStyle(color: isDark ? Colors.white60 : Colors.grey, fontSize: 12),
                  ),
                  value: _soundAndVibration,
                  onChanged: (val) => setState(() => _soundAndVibration = val),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}