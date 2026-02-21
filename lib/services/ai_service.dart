import 'dart:async';
import 'package:flutter/foundation.dart';

class AIMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  AIMessage({
    required this.text,
    required this.isUser,
    required DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class AIService extends ChangeNotifier {
  final List<AIMessage> _messages = [
    AIMessage(
      text: "Hello! I'm your Expense Assistant. How can I help you today?",
      isUser: false,
      timestamp: DateTime.now(),
    ),
  ];

  List<AIMessage> get messages => List.unmodifiable(_messages);

  bool _isTyping = false;
  bool get isTyping => _isTyping;

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    _messages.add(
      AIMessage(text: text, isUser: true, timestamp: DateTime.now()),
    );
    notifyListeners();

    _isTyping = true;
    notifyListeners();

    // Simulate AI thinking time
    await Future.delayed(const Duration(seconds: 1));

    String response = _generateResponse(text);
    _messages.add(
      AIMessage(text: response, isUser: false, timestamp: DateTime.now()),
    );

    _isTyping = false;
    notifyListeners();
  }

  String _generateResponse(String input) {
    input = input.toLowerCase();
    if (input.contains("budget") || input.contains("save")) {
      return "To save money, try setting a monthly budget for categories like 'Dining Out' or 'Entertainment'. Would you like me to help you set one?";
    } else if (input.contains("total") || input.contains("spend")) {
      return "You can see your total spending on the Home screen. Tracking daily expenses helps you stay on top of your finances!";
    } else if (input.contains("category")) {
      return "Categories help organize your expenses. Common ones are Food, Transport, and Shopping.";
    } else if (input.contains("hello") || input.contains("hi")) {
      return "Hi there! I'm here to help you manage your expenses better. What's on your mind?";
    } else {
      return "That's interesting! I'm still learning, but I can help you with budgeting, tracking expenses, and analyzing your spending patterns.";
    }
  }

  void clearChat() {
    _messages.clear();
    _messages.add(
      AIMessage(
        text: "Hello! I'm your Expense Assistant. How can I help you today?",
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }
}
