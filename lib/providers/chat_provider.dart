import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../models/campus_place.dart';
import '../models/event_today.dart';
import '../services/ai_chat_service.dart';

/// ──────────────────────────────────────────────
///  CHAT PROVIDER
/// ──────────────────────────────────────────────

class ChatProvider extends ChangeNotifier {
  final AIChatService _aiService = AIChatService();

  final List<ChatMessage> _messages = [];
  bool _isTyping = false;

  List<ChatMessage> get messages => _messages;
  bool get isTyping => _isTyping;

  /// Send a user message and get AI reply.
  Future<void> sendMessage({
    required String text,
    required double userLat,
    required double userLng,
    required List<CampusPlace> campusPlaces,
    required List<EventToday> events,
  }) async {
    // Add user message
    _messages.add(ChatMessage(
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    ));
    _isTyping = true;
    notifyListeners();

    // Get AI reply
    final reply = await _aiService.sendMessage(
      userMessage: text,
      userLat: userLat,
      userLng: userLng,
      campusPlaces: campusPlaces,
      events: events,
    );

    _messages.add(ChatMessage(
      text: reply,
      isUser: false,
      timestamp: DateTime.now(),
    ));
    _isTyping = false;
    notifyListeners();
  }
}
