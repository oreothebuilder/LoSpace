import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/foundation.dart';

class ChatService {
  late final GenerativeModel _model;
  late final ChatSession _chat;
  // Note: In production, do not hardcode API keys. Use --dart-define or .env
  static const String _apiKey = "AIzaSyCaBOtXB3ui8vWMrXV8663Mq4Pa0jnfNSE";

  ChatService() {
    _init();
  }

  void _init() {
    // Initialize the model
    _model = GenerativeModel(model: 'gemini-pro', apiKey: _apiKey);
    _chat = _model.startChat();
  }

  Stream<String> sendMessage(String message) async* {
    try {
      final content = Content.text(message);
      final response = _chat.sendMessageStream(content);

      await for (final chunk in response) {
        if (chunk.text != null) {
          yield chunk.text!;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error sending message to Gemini: $e');
      }
      yield "Error: ${e.toString()}";
    }
  }
}
