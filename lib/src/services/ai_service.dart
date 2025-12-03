import '../models/chat_message.dart';

/// Abstract interface for AI services that generate chat suggestions.
///
/// This interface defines the contract for all AI service implementations,
/// whether they use cloud APIs (like Gemini API) or on-device models
/// (like Gemini Nano).
///
/// Implementations must handle:
/// - Service initialization and resource management
/// - Suggestion generation from message history
/// - Error handling and recovery
/// - Proper cleanup on disposal
abstract class AIService {
  /// Generates contextually relevant reply suggestions based on message history.
  ///
  /// Takes the complete [history] of chat messages and the [lastMessage]
  /// (typically from a customer) to generate appropriate reply suggestions.
  ///
  /// The [maxSuggestions] parameter controls how many suggestions to generate
  /// (default: 5, must be between 2-5 as per requirements).
  ///
  /// Returns a list of suggestion strings. The number of suggestions should
  /// be between 2 and 5 inclusive.
  ///
  /// Throws [AssistantServiceException] if suggestion generation fails.
  ///
  /// Example:
  /// ```dart
  /// final suggestions = await service.generateSuggestions(
  ///   history: messageHistory,
  ///   lastMessage: ChatMessage(text: 'I need help', author: 'customer'),
  ///   maxSuggestions: 3,
  /// );
  /// // Returns: ['How can I assist you?', 'What do you need help with?', ...]
  /// ```
  Future<List<String>> generateSuggestions({
    required List<ChatMessage> history,
    required ChatMessage lastMessage,
    int maxSuggestions = 5,
  });

  /// Initializes the AI service and prepares it for use.
  ///
  /// This method should be called before any suggestion generation.
  /// It handles:
  /// - API client setup
  /// - Model loading (for on-device services)
  /// - Authentication verification
  /// - Resource allocation
  ///
  /// Throws [AssistantInitializationException] if initialization fails.
  ///
  /// Example:
  /// ```dart
  /// final service = GeminiAPIService(apiKey);
  /// await service.initialize();
  /// // Service is now ready to generate suggestions
  /// ```
  Future<void> initialize();

  /// Disposes of the service and releases all resources.
  ///
  /// This method should be called when the service is no longer needed.
  /// It handles:
  /// - Closing network connections
  /// - Releasing memory
  /// - Clearing caches
  /// - Unloading models (for on-device services)
  ///
  /// After calling dispose, the service should not be used again.
  ///
  /// Example:
  /// ```dart
  /// await service.dispose();
  /// // Service is now disposed and cannot be used
  /// ```
  void dispose();
}
