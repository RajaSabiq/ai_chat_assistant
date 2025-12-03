import '../models/chat_message.dart';
import '../utils/exceptions.dart';
import 'assistant_controller.dart';

/// Main entry point for the AI Chat Assistant library.
///
/// This class provides a simple static API for integrating AI-powered chat
/// assistance into any Flutter application. It manages a singleton instance
/// of the [AssistantController] and provides convenient methods for:
///
/// - Initializing the library with API credentials
/// - Adding messages to the chat history
/// - Generating AI-powered reply suggestions
/// - Accessing message history
/// - Cleaning up resources
///
/// The library automatically detects the platform and selects the optimal
/// AI service (Gemini Nano for Android 14+, Gemini API for iOS and older Android).
///
/// Example usage:
/// ```dart
/// // 1. Initialize the library
/// await AIChatAssistant.initialize(
///   apiKey: 'your-gemini-api-key',
///   initialHistory: [
///     ChatMessage(text: 'Hello', author: 'user'),
///     ChatMessage(text: 'Hi there!', author: 'agent'),
///   ],
/// );
///
/// // 2. Add new messages
/// await AIChatAssistant.addMessage(
///   ChatMessage(text: 'I need help', author: 'customer'),
/// );
///
/// // 3. Generate suggestions (if auto-generation is disabled)
/// final suggestions = await AIChatAssistant.generateSuggestions();
/// print('Suggestions: $suggestions');
///
/// // 4. Get message history
/// final history = AIChatAssistant.getHistory();
/// print('History has ${history.length} messages');
///
/// // 5. Clean up when done
/// AIChatAssistant.dispose();
/// ```
class AIChatAssistant {
  /// Private constructor to prevent instantiation
  AIChatAssistant._();

  /// Singleton instance of the assistant controller
  static AssistantController? _instance;

  /// Whether the library has been initialized
  static bool get isInitialized => _instance != null;

  /// Initializes the AI Chat Assistant library.
  ///
  /// This method must be called before using any other methods in the library.
  /// It creates and initializes the singleton [AssistantController] instance.
  ///
  /// Parameters:
  /// - [apiKey]: Required. Your Gemini API key for cloud-based AI services.
  ///   Obtain one from https://makersuite.google.com/app/apikey
  /// - [initialHistory]: Optional. List of existing chat messages to provide
  ///   context for AI suggestions. Defaults to an empty list.
  /// - [autoGenerateSuggestions]: Optional. Whether to automatically generate
  ///   suggestions when new messages are added. Defaults to true.
  /// - [onError]: Optional. Callback invoked when errors occur during
  ///   suggestion generation.
  ///
  /// Throws:
  /// - [AssistantInitializationException] if the API key is invalid or
  ///   initialization fails.
  /// - [StateError] if the library is already initialized. Call [dispose]
  ///   first to reinitialize.
  ///
  /// Example:
  /// ```dart
  /// await AIChatAssistant.initialize(
  ///   apiKey: 'your-api-key',
  ///   initialHistory: [
  ///     ChatMessage(text: 'Hello', author: 'user'),
  ///   ],
  ///   autoGenerateSuggestions: true,
  ///   onError: (error) => print('Error: $error'),
  /// );
  /// ```
  static Future<void> initialize({
    required String apiKey,
    List<ChatMessage>? initialHistory,
    bool autoGenerateSuggestions = true,
    void Function(String error)? onError,
  }) async {
    // Ensure single initialization
    if (_instance != null) {
      throw StateError(
        'AIChatAssistant is already initialized. '
        'Call dispose() before reinitializing.',
      );
    }

    // Validate API key
    if (apiKey.isEmpty) {
      throw AssistantInitializationException.invalidApiKey(
        'API key cannot be empty. Please provide a valid Gemini API key.',
      );
    }

    // Validate API key format (basic validation)
    if (apiKey.trim() != apiKey) {
      throw AssistantInitializationException.invalidApiKey(
        'API key contains leading or trailing whitespace. Please check your API key.',
      );
    }

    if (apiKey.length < 20) {
      throw AssistantInitializationException.invalidApiKey(
        'API key appears to be too short. Gemini API keys are typically longer.',
      );
    }

    // Validate initial history if provided
    if (initialHistory != null) {
      for (int i = 0; i < initialHistory.length; i++) {
        final message = initialHistory[i];
        if (message.text.isEmpty) {
          throw AssistantInitializationException.invalidConfig(
            'Message at index $i has empty text. All messages must have non-empty text.',
          );
        }
        if (message.author.isEmpty) {
          throw AssistantInitializationException.invalidConfig(
            'Message at index $i has empty author. All messages must have a non-empty author.',
          );
        }
      }
    }

    // Create and initialize controller
    final controller = AssistantController();
    
    try {
      await controller.initialize(
        apiKey: apiKey,
        initialHistory: initialHistory ?? [],
        autoGenerate: autoGenerateSuggestions,
        onError: onError,
      );

      // Store the initialized instance
      _instance = controller;
    } catch (e) {
      // Clean up controller if initialization fails
      controller.dispose();
      rethrow;
    }
  }

  /// Adds a new message to the chat history.
  ///
  /// This method appends the message to the internal history and maintains
  /// a maximum of 100 messages (keeping the most recent ones). If
  /// [autoGenerateSuggestions] was enabled during initialization, this will
  /// automatically trigger suggestion generation.
  ///
  /// Parameters:
  /// - [message]: The chat message to add. Must have non-empty text and author.
  ///
  /// Throws:
  /// - [StateError] if the library has not been initialized. Call [initialize]
  ///   first.
  ///
  /// Example:
  /// ```dart
  /// await AIChatAssistant.addMessage(
  ///   ChatMessage(
  ///     text: 'I need help with my order',
  ///     author: 'customer',
  ///   ),
  /// );
  /// ```
  static Future<void> addMessage(ChatMessage message) async {
    _ensureInitialized();
    await _instance!.addMessage(message);
  }

  /// Manually generates AI-powered reply suggestions.
  ///
  /// This method generates 2-5 contextually relevant reply suggestions based
  /// on the current message history. Use this when [autoGenerateSuggestions]
  /// is disabled, or when you want to regenerate suggestions on demand.
  ///
  /// Returns a list of suggestion strings (2-5 items).
  ///
  /// If suggestion generation fails, returns fallback suggestions and invokes
  /// the error callback (if provided during initialization).
  ///
  /// Throws:
  /// - [StateError] if the library has not been initialized. Call [initialize]
  ///   first.
  ///
  /// Example:
  /// ```dart
  /// final suggestions = await AIChatAssistant.generateSuggestions();
  /// for (final suggestion in suggestions) {
  ///   print('Suggestion: $suggestion');
  /// }
  /// ```
  static Future<List<String>> generateSuggestions() async {
    _ensureInitialized();
    return await _instance!.generateSuggestions();
  }

  /// Gets the current message history.
  ///
  /// Returns a read-only copy of the message history to prevent external
  /// modification. The history contains up to 100 of the most recent messages.
  ///
  /// Throws:
  /// - [StateError] if the library has not been initialized. Call [initialize]
  ///   first.
  ///
  /// Example:
  /// ```dart
  /// final history = AIChatAssistant.getHistory();
  /// print('Chat has ${history.length} messages');
  /// for (final message in history) {
  ///   print('${message.author}: ${message.text}');
  /// }
  /// ```
  static List<ChatMessage> getHistory() {
    _ensureInitialized();
    return _instance!.history;
  }

  /// Disposes of the library and releases all resources.
  ///
  /// This method:
  /// - Clears all message history from memory
  /// - Disposes the AI service and releases its resources
  /// - Clears the singleton instance
  ///
  /// After calling dispose, you must call [initialize] again before using
  /// the library.
  ///
  /// It's safe to call dispose multiple times or when not initialized.
  ///
  /// Example:
  /// ```dart
  /// // When done with the library
  /// AIChatAssistant.dispose();
  ///
  /// // Later, reinitialize if needed
  /// await AIChatAssistant.initialize(apiKey: 'your-key');
  /// ```
  static void dispose() {
    if (_instance != null) {
      _instance!.dispose();
      _instance = null;
    }
  }

  /// Ensures the library is initialized before use.
  ///
  /// Throws [StateError] if not initialized.
  static void _ensureInitialized() {
    if (_instance == null) {
      throw StateError(
        'AIChatAssistant is not initialized. '
        'Call AIChatAssistant.initialize() first.',
      );
    }
  }

  /// Gets the current assistant controller instance.
  ///
  /// This is primarily for internal use and testing. Most applications
  /// should use the static methods instead.
  ///
  /// Returns null if the library is not initialized.
  static AssistantController? get instance => _instance;
}
