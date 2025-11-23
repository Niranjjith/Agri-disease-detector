import 'package:flutter/material.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import '../../../data/remote/api_service.dart';
import '../services/chat_service.dart';
import '../services/ai_chatbot_service.dart';

class ConsultationPage extends StatefulWidget {
  const ConsultationPage({super.key});

  @override
  State<ConsultationPage> createState() => _ConsultationPageState();
}

class _ConsultationPageState extends State<ConsultationPage> {
  final ChatService _chatService = ChatService();
  final AiChatbotService _aiService = AiChatbotService();
  final ApiService _apiService = ApiService();
  final List<types.Message> _messages = [];
  final types.User _user = const types.User(id: 'user1');
  final types.User _expert = const types.User(id: 'expert');
  bool _isAiMode = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _addWelcomeMessage();
  }

  void _addWelcomeMessage() {
    _messages.add(
      types.TextMessage(
        author: _expert,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        id: 'welcome',
        text: 'Hello! I\'m your AI agricultural assistant. How can I help you today?',
      ),
    );
  }

  Future<void> _loadMessages() async {
    try {
      final messages = await _apiService.getChatMessages('consultation_1');
      setState(() {
        _messages.addAll(
          messages.map((m) => types.TextMessage(
                author: m['sender_id'] == 'expert' ? _expert : _user,
                createdAt: m['timestamp'],
                id: m['id'],
                text: m['message'],
              )),
        );
      });
    } catch (e) {
      print('Error loading messages: $e');
    }
  }

  void _handleSendPressed(types.PartialText message) {
    final textMessage = types.TextMessage(
      author: _user,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: message.text,
    );

    setState(() {
      _messages.insert(0, textMessage);
      _isLoading = true;
    });

    _sendMessage(message.text);
  }

  Future<void> _sendMessage(String text) async {
    try {
      if (_isAiMode) {
        // Use AI chatbot for triage
        final response = await _aiService.getResponse(text);
        
        final aiMessage = types.TextMessage(
          author: _expert,
          createdAt: DateTime.now().millisecondsSinceEpoch,
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: response,
        );

        setState(() {
          _messages.insert(0, aiMessage);
          _isLoading = false;
        });

        // Save to API
        await _apiService.sendChatMessage({
          'conversation_id': 'consultation_1',
          'sender_id': 'user',
          'message': text,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        });
      } else {
        // Send to human expert
        await _apiService.sendChatMessage({
          'conversation_id': 'consultation_1',
          'sender_id': 'user',
          'message': text,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send message: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expert Consultation'),
        actions: [
          Switch(
            value: _isAiMode,
            onChanged: (value) {
              setState(() => _isAiMode = value);
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(_isAiMode ? 'AI' : 'Human'),
          ),
        ],
      ),
      body: Chat(
        messages: _messages,
        onSendPressed: _handleSendPressed,
        user: _user,
        showUserAvatars: true,
        showUserNames: true,
        inputOptions: const InputOptions(
          sendButtonVisibilityMode: SendButtonVisibilityMode.always,
        ),
      ),
    );
  }
}

