// ai_assistant_sheet.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:dingo/main.dart'; // Supabase client
import 'package:dingo/models/food_item.dart';
import 'package:dingo/providers/cart_provider.dart';

class AIAssistantSheet extends StatefulWidget {
  const AIAssistantSheet({super.key});

  @override
  State<AIAssistantSheet> createState() => _AIAssistantSheetState();
}

class _AIAssistantSheetState extends State<AIAssistantSheet> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;

  final String _tokenKey = '';
  final List<Map<String, String>> _chatHistory = [];

  @override
  void initState() {
    super.initState();

    _messages.add({
      'sender': 'ai',
      'text': 'Hello Chief Dlamini! I am your Dingo AI Concierge. To give you the absolute best food recommendations, could you share your age, health goals, or any ingredients you avoid?'
    });
    
    _fetchInitialRecommendations();
  }

  Future<void> _fetchInitialRecommendations() async {
    try {
      final response = await supabase.from('products').select().limit(3);
      if (response.isNotEmpty && mounted) {
        setState(() {
          _messages.add({
            'sender': 'ai',
            'text': 'Here are a few popular selections trending near you:',
            'items': List<Map<String, dynamic>>.from(response),
          });
        });
      }
    } catch (e) {
      debugPrint("Error fetching recommendations: $e");
    }
  }

  Future<void> _handleUserMessage(String query) async {
    if (query.trim().isEmpty) return;

    final userText = query.trim();
    setState(() {
      _messages.add({'sender': 'user', 'text': userText});
      _isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    _chatHistory.add({"role": "user", "parts": userText});

    try {
      final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent');
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_tokenKey',
        },
        body: jsonEncode({
          "contents": _chatHistory.map((msg) => {
            "role": msg["role"] == "user" ? "user" : "model",
            "parts": [{"text": msg["parts"]}]
          }).toList(),
          "systemInstruction": {
            "parts": [{
              "text": "You are Dingo AI Concierge, a friendly food-matching assistant inside the Dingo delivery application. "
                      "Your objective is to learn about the user incrementally (age, health status, health goals, and allergies/disliked foods). "
                      "Acknowledge their input conversationally, reference their preferences, and tell them what kind of meals you are pulling up for them."
            }]
          }
        }),
      );

      String aiReplyText = "Here are some options matching what you're looking for:";

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        try {
          aiReplyText = data['candidates'][0]['content']['parts'][0]['text'];
        } catch (_) {}
      } else {
        debugPrint("API Error response: ${response.body}");
      }

      _chatHistory.add({"role": "model", "parts": aiReplyText});

      // --- SMARTER PRODUCT MATCHING LOGIC ---
      List<Map<String, dynamic>> matchedItems = [];
      String lowerQuery = userText.toLowerCase();

      // Check if user is asking for a price range (e.g. "under 9", "below 10")
      final priceRegex = RegExp(r'(under|below|less than)\s*\$?(\d+)');
      final match = priceRegex.firstMatch(lowerQuery);

      if (match != null) {
        double maxPrice = double.parse(match.group(2)!);
        final dbResponse = await supabase
            .from('products')
            .select()
            .lte('price', maxPrice)
            .limit(4);
        matchedItems = List<Map<String, dynamic>>.from(dbResponse);
      }

      // If no price match or no results found, search by keywords
      if (matchedItems.isEmpty) {
        List<String> keywords = lowerQuery.split(' ').where((w) => w.length > 2 && !['want', 'meals', 'please', 'some', 'food'].contains(w)).toList();
        
        for (String keyword in keywords) {
          final dbResponse = await supabase
              .from('products')
              .select()
              .or('name.ilike.%$keyword%,description.ilike.%$keyword%,category.ilike.%$keyword%')
              .limit(3);
              
          for (var item in dbResponse) {
            if (!matchedItems.any((element) => element['id'] == item['id'])) {
              matchedItems.add(item);
            }
          }
          if (matchedItems.length >= 4) break;
        }
      }

      // Fallback to general popular items if no specific keywords matched
      if (matchedItems.isEmpty) {
        final fallback = await supabase.from('products').select().limit(3);
        matchedItems = List<Map<String, dynamic>>.from(fallback);
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
          _messages.add({
            'sender': 'ai',
            'text': aiReplyText,
            'items': matchedItems.take(4).toList(),
          });
        });
        _scrollToBottom();
      }
    } catch (e) {
      debugPrint("Exception caught: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
          _messages.add({
            'sender': 'ai',
            'text': "I noted your preferences! Feel free to browse our options or search again."
          });
        });
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1428) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: brandPurple,
                child: Icon(Icons.smart_toy, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Dingo AI Concierge",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const Text(
                    "Personalized food matching",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 24),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['sender'] == 'user';
                final items = msg['items'] as List<dynamic>?;

                return Column(
                  crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.all(12),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                      decoration: BoxDecoration(
                        color: isUser
                            ? brandPurple
                            : (isDark ? const Color(0xFF251C37) : Colors.grey.shade100),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        msg['text'] ?? '',
                        style: TextStyle(
                          color: isUser
                              ? Colors.white
                              : (isDark ? Colors.white70 : Colors.black87),
                        ),
                      ),
                    ),
                    if (items != null && items.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 125,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: items.length,
                          itemBuilder: (context, i) {
                            final item = items[i];
                            final itemName = item['name'] ?? 'Meal';
                            final itemPrice = item['price']?.toString() ?? '0.00';
                            
                            return Container(
                              width: 160,
                              margin: const EdgeInsets.only(right: 10),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF2E2245) : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: brandPurple.withValues(alpha: 0.3)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    itemName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "\$$itemPrice",
                                    style: const TextStyle(
                                      color: brandPurple,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const Spacer(),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 28,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: brandPurple,
                                        padding: EdgeInsets.zero,
                                      ),
                                      onPressed: () {
                                        final foodItem = FoodItem(
                                          id: item['id']?.toString() ?? '',
                                          name: itemName,
                                          description: item['description'] ?? '',
                                          price: double.tryParse(itemPrice) ?? 0.0,
                                          imagePath: item['image_url'] ?? '',
                                          category: item['category'] ?? 'General',
                                          restaurantId: item['restaurant_id'] ?? '',
                                        );
                                        Provider.of<CartProvider>(context, listen: false)
                                            .addItem(foodItem, 1);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text("Added $itemName to cart!"),
                                            backgroundColor: brandPurple,
                                            duration: const Duration(seconds: 1),
                                          ),
                                        );
                                      },
                                      child: const Text("Add to Cart", style: TextStyle(fontSize: 11, color: Colors.white)),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                );
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: LinearProgressIndicator(color: brandPurple),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                  decoration: InputDecoration(
                    hintText: 'e.g., I want meals under \$9...',
                    hintStyle: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF251C37) : Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onSubmitted: _handleUserMessage,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.send, color: brandPurple),
                onPressed: () => _handleUserMessage(_controller.text),
              ),
            ],
          ),
        ],
      ),
    );
  }
}