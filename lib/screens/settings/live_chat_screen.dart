// live_chat_screen.dart
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class LiveChatScreen extends StatefulWidget {
  const LiveChatScreen({super.key});

  @override
  State<LiveChatScreen> createState() => _LiveChatScreenState();
}

class _LiveChatScreenState extends State<LiveChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  bool _isLoading = false;
  late final GenerativeModel _model;
  late final ChatSession _chatSession;

  // Using your active token key safely as a fallback string
  final String _apiKey = '';

  final List<ChatMessage> _messages = [
    ChatMessage(
      text: "Hello Chief Dlamini! I'm your Dingo AI Assistant. Ask me anything about deliveries, orders, app features, or general topics!",
      isUser: false,
      timestamp: DateTime.now(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    
    // Fallback safely to prevent null-safety crashes
    const envKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
    final apiKey = envKey.isNotEmpty ? envKey : _apiKey;
    
    _model = GenerativeModel(
      model: 'gemini-3.5-flash',
      apiKey: apiKey,
    );
    
    _chatSession = _model.startChat(
      history: [
        Content.text('You are Dingo AI, a helpful, friendly customer support and general assistant inside the Dingo logistics and delivery application.'),
        Content.model([TextPart('Understood! I am ready to help Dingo app users with any questions they have.')]),
      ],
    );
  }

  Future<String> _callGeminiApi(String prompt) async {
    try {
      final response = await _chatSession.sendMessage(Content.text(prompt));
      return response.text ?? "I couldn't generate a response. Please try again.";
    } catch (e) {
      return "Network or API error: ${e.toString()}";
    }
  }

  void _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userText = text.trim();
    setState(() {
      _messages.add(
        ChatMessage(text: userText, isUser: true, timestamp: DateTime.now()),
      );
      _isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    final aiResponseText = await _callGeminiApi(userText);

    if (mounted) {
      setState(() {
        _messages.add(
          ChatMessage(text: aiResponseText, isUser: false, timestamp: DateTime.now()),
        );
        _isLoading = false;
      });
      _scrollToBottom();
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

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1B1428) : Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: brandPurple),
        title: Row(
          children: [
            Stack(
              children: [
                const CircleAvatar(
                  radius: 16,
                  backgroundColor: brandPurple,
                  child: Icon(Icons.auto_awesome, color: Colors.white, size: 16),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Dingo AI Assistant",
                  style: TextStyle(
                    color: brandPurple,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "Online 24/7",
                  style: TextStyle(
                    color: isDark ? Colors.white60 : Colors.grey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return Align(
                  alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(
                      color: message.isUser
                          ? brandPurple
                          : (isDark ? const Color(0xFF2A213D) : Colors.grey.shade200),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(message.isUser ? 16 : 4),
                        bottomRight: Radius.circular(message.isUser ? 4 : 16),
                      ),
                    ),
                    child: Text(
                      message.text,
                      style: TextStyle(
                        color: message.isUser
                            ? Colors.white
                            : (isDark ? Colors.white : Colors.black87),
                        fontSize: 14,
                        height: 1.3,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: brandPurple),
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1B1428) : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                StandardTextFieldInput(
                  controller: _controller,
                  isDark: isDark,
                  brandPurple: brandPurple,
                  onSubmitted: _sendMessage,
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: brandPurple,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 18),
                    onPressed: () => _sendMessage(_controller.text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StandardTextFieldInput extends StatelessWidget {
  final TextEditingController controller;
  final bool isDark;
  final Color brandPurple;
  final Function(String) onSubmitted;

  const StandardTextFieldInput({
    super.key,
    required this.controller,
    required this.isDark,
    required this.brandPurple,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextField(
        controller: controller,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: "Ask me anything...",
          hintStyle: TextStyle(color: isDark ? Colors.white54 : Colors.grey),
          filled: true,
          fillColor: isDark ? const Color(0xFF2A213D) : Colors.grey.shade100,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide.none,
          ),
        ),
        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        onSubmitted: onSubmitted,
      ),
    );
  }
}