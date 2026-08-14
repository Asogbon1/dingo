// 4. faq_screen.dart
import 'package:flutter/material.dart';
import 'package:dingo/screens/settings/live_chat_screen.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> _faqs = [
    {
      'q': 'How do I track my order in real-time?',
      'a': 'You can track your order live from the active orders timeline on your dashboard or order history screen, viewing driver telemetry streams via Supabase.',
      'category': 'Orders & Delivery',
    },
    {
      'q': 'What payment methods are supported?',
      'a': 'We support card payments, bank transfers, USSD, and secure digital wallet integrations.',
      'category': 'Payments',
    },
    {
      'q': 'How can I change my delivery address?',
      'a': 'You can adjust your state, LGA, and exact radius filter on the discovery screen before placing an order, or manage saved spots in your profile.',
      'category': 'Orders & Delivery',
    },
    {
      'q': 'How do I contact customer support or launch live chat?',
      'a': 'You can tap the Live Support icon at the top right of this screen anytime for 24/7 AI-powered assistance.',
      'category': 'Support',
    },
    {
      'q': 'How do promo codes and perks work?',
      'a': 'You can view active vouchers in the Promo Codes section. Enter code perks at checkout or apply eligible discounts automatically to your orders.',
      'category': 'Promos & Perks',
    },
    {
      'q': 'How do I switch the app appearance or theme?',
      'a': 'Go to Settings & Preferences, tap Appearance, and choose between System Default, Light Mode, or Dark Mode.',
      'category': 'Account & Settings',
    },
    {
      'q': 'Can I change the language of the application?',
      'a': 'Yes! Go to Language Selection under settings. Changes (including Nigerian Pidgin, Yoruba, and others) apply across the app immediately.',
      'category': 'Account & Settings',
    },
    {
      'q': 'How do I permanently delete my account and data?',
      'a': 'Navigate to Settings & Preferences, tap "Delete account & data", review the data wipe policies, and confirm your account termination.',
      'category': 'Account & Settings',
    },
  ];

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredFaqs = _faqs.where((faq) {
      final query = _searchQuery.toLowerCase();
      return faq['q']!.toLowerCase().contains(query) ||
          faq['a']!.toLowerCase().contains(query) ||
          faq['category']!.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1B1428) : Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: brandPurple),
        title: const Text(
          "FAQ & Help Center",
          style: TextStyle(
            color: brandPurple,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // Live Support Icon Button positioned right beside the title area in AppBar
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: brandPurple.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.support_agent,
                  color: brandPurple,
                  size: 20,
                ),
              ),
              tooltip: 'Live Support / AI Assistant',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LiveChatScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Header Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: isDark ? const Color(0xFF1B1428) : Colors.white,
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search questions, topics...',
                hintStyle: TextStyle(color: isDark ? Colors.white54 : Colors.grey),
                prefixIcon: const Icon(Icons.search, color: brandPurple),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                            _searchController.clear();
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: isDark ? const Color(0xFF2A213D) : Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
            ),
          ),

          // FAQ List View
          Expanded(
            child: filteredFaqs.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 48, color: isDark ? Colors.white30 : Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            "No matching questions found",
                            style: TextStyle(
                              color: isDark ? Colors.white70 : Colors.black54,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Try searching with different keywords or tap the support icon above.",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: isDark ? Colors.white60 : Colors.grey, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredFaqs.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final faq = filteredFaqs[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1B1428) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: isDark ? Border.all(color: Colors.white24) : null,
                        ),
                        child: ExpansionTile(
                          iconColor: brandPurple,
                          collapsedIconColor: isDark ? Colors.white70 : Colors.grey,
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(bottom: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: brandPurple.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  faq['category']!,
                                  style: const TextStyle(
                                    color: brandPurple,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                faq['q']!,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              child: Text(
                                faq['a']!,
                                style: TextStyle(
                                  color: isDark ? Colors.white70 : Colors.black54,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}