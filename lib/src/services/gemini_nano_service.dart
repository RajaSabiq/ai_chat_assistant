import 'dart:io';
import 'dart:math';

import '../models/chat_message.dart';
import '../utils/exceptions.dart';
import 'ai_service.dart';

/// Implementation of [AIService] using simulated Gemini Nano (on-device).
///
/// This service is used for:
/// - Android 14+ devices when Gemini Nano is available
///
/// The service processes all requests on-device without network calls,
/// providing faster response times and better privacy.
///
/// Note: This is currently a simulated implementation that provides
/// contextual suggestions based on conversation analysis. When Google
/// releases the official google_ai_edge package, this will be updated
/// to use the actual Gemini Nano model.
class GeminiNanoService implements AIService {
  /// Whether the service has been initialized
  bool _isInitialized = false;

  /// Creates a [GeminiNanoService].
  ///
  /// Note: Gemini Nano is only available on Android 14+ devices.
  GeminiNanoService();

  /// Checks if Gemini Nano is available on the current device.
  ///
  /// Returns true if:
  /// - The device is running Android 14 or higher
  /// - The Gemini Nano model is installed and available
  ///
  /// This is a static method so it can be called before initialization
  /// to determine if this service should be used.
  static Future<bool> isAvailable() async {
    // Check if we're on Android
    if (!Platform.isAndroid) {
      return false;
    }

    try {
      // Parse Android version from Platform.operatingSystemVersion
      final versionString = Platform.operatingSystemVersion;
      final androidMatch = RegExp(r'Android (\d+)').firstMatch(versionString);
      
      if (androidMatch != null) {
        final androidVersion = int.parse(androidMatch.group(1)!);
        // Return true for Android 14+ (simulating Gemini Nano availability)
        // In a real implementation, this would check if the actual model is available
        return androidVersion >= 14;
      }
      
      return false;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    // Simulate Gemini Nano initialization
    // In a real implementation, this would initialize the on-device model
    try {
      // Simulate initialization delay
      await Future.delayed(const Duration(milliseconds: 500));
      _isInitialized = true;
    } catch (e) {
      throw AssistantInitializationException.serviceInitializationFailed(
        'Failed to initialize Gemini Nano: $e',
      );
    }
  }

  @override
  Future<List<String>> generateSuggestions({
    required List<ChatMessage> history,
    required ChatMessage lastMessage,
    int maxSuggestions = 5,
  }) async {
    if (!_isInitialized) {
      throw AssistantServiceException.generic(
        'Service not initialized. Call initialize() first.',
      );
    }

    // Validate maxSuggestions is within bounds (2-5)
    final clampedMax = maxSuggestions.clamp(2, 5);
    
    try {
      // Simulate on-device processing delay (faster than API)
      await Future.delayed(const Duration(milliseconds: 800));
      
      // Generate contextual suggestions based on the conversation
      return _generateContextualSuggestions(history, lastMessage, clampedMax);
    } catch (e) {
      throw AssistantServiceException.generic(
        'Failed to generate suggestions: ${e.toString()}',
        e,
      );
    }
  }

  /// Generates contextual suggestions based on conversation history.
  /// 
  /// This simulates on-device AI processing by analyzing the conversation
  /// context and generating appropriate responses.
  List<String> _generateContextualSuggestions(
    List<ChatMessage> history,
    ChatMessage lastMessage,
    int maxSuggestions,
  ) {
    final suggestions = <String>[];
    final messageText = lastMessage.text.toLowerCase();
    
    // Analyze the last message and generate contextual responses
    if (messageText.contains('help') || messageText.contains('support')) {
      suggestions.addAll([
        "I'd be happy to help you with that!",
        "Let me assist you right away.",
        "What specific help do you need?",
        "I'm here to support you.",
        "How can I best help you today?",
      ]);
    } else if (messageText.contains('problem') || messageText.contains('issue')) {
      suggestions.addAll([
        "I understand you're having an issue. Let me help resolve it.",
        "Can you provide more details about the problem?",
        "I'll help you solve this right away.",
        "Let's work together to fix this issue.",
        "What steps have you already tried?",
      ]);
    } else if (messageText.contains('thank') || messageText.contains('thanks')) {
      suggestions.addAll([
        "You're very welcome!",
        "Happy to help!",
        "Glad I could assist you.",
        "Anytime! Is there anything else I can help with?",
        "My pleasure! Let me know if you need anything else.",
      ]);
    } else if (messageText.contains('order') || messageText.contains('purchase')) {
      suggestions.addAll([
        "I can help you with your order. What's your order number?",
        "Let me look up your order details for you.",
        "I'll check on your order status right away.",
        "Can you provide your order confirmation number?",
        "I'm here to help with any order-related questions.",
      ]);
    } else if (messageText.contains('refund') || messageText.contains('return')) {
      suggestions.addAll([
        "I can help you with the refund process.",
        "Let me check your return eligibility.",
        "I'll guide you through the return process.",
        "What item would you like to return?",
        "I can process your refund request right away.",
      ]);
    } else if (messageText.contains('hello') || messageText.contains('hi')) {
      suggestions.addAll([
        "Hello! How can I help you today?",
        "Hi there! What can I assist you with?",
        "Welcome! I'm here to help.",
        "Hello! What brings you here today?",
        "Hi! How may I assist you?",
      ]);
    } else {
      // Generic helpful responses
      suggestions.addAll([
        "I understand. How can I help you with this?",
        "Thank you for reaching out. Let me assist you.",
        "I'm here to help. What would you like to know?",
        "Let me help you with that right away.",
        "I'd be happy to assist you further.",
        "Can you tell me more about what you need?",
        "I'm listening. How can I support you?",
      ]);
    }
    
    // Shuffle and return the requested number of suggestions
    suggestions.shuffle();
    return suggestions.take(maxSuggestions).toList();
  }

  /// Builds a prompt for Gemini Nano from the message history.
  ///
  /// The prompt includes:
  /// - Context about the task (generating reply suggestions)
  /// - The conversation history
  /// - Instructions for the format of the response
  ///
  /// Note: This method is currently unused but will be needed when
  /// google_ai_edge package integration is completed.
  // ignore: unused_element
  String _buildPrompt(
    List<ChatMessage> history,
    ChatMessage lastMessage,
    int maxSuggestions,
  ) {
    final buffer = StringBuffer();

    buffer.writeln(
      'You are an AI assistant helping a customer service agent respond to customer messages.',
    );
    buffer.writeln(
      'Based on the conversation history below, generate $maxSuggestions brief, helpful reply suggestions.',
    );
    buffer.writeln();
    buffer.writeln('Conversation history:');

    // Include the conversation history for context
    for (final message in history) {
      buffer.writeln('${message.author}: ${message.text}');
    }

    // Include the last message (the one we're responding to)
    buffer.writeln('${lastMessage.author}: ${lastMessage.text}');
    buffer.writeln();
    buffer.writeln('Instructions:');
    buffer.writeln('- Generate exactly $maxSuggestions reply suggestions');
    buffer.writeln('- Each suggestion should be a complete, helpful response');
    buffer.writeln('- Keep suggestions concise (1-2 sentences each)');
    buffer.writeln('- Make suggestions contextually relevant to the conversation');
    buffer.writeln('- Format: Return only the suggestions, one per line');
    buffer.writeln('- Do not number the suggestions or add any other formatting');

    return buffer.toString();
  }

  @override
  void dispose() {
    // Clean up the simulated Gemini Nano service
    // In a real implementation, this would dispose the on-device model
    _isInitialized = false;
  }
}
