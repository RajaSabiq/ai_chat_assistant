import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';
import '../services/ai_service.dart';
import '../services/fallback_suggestions.dart';
import '../utils/exceptions.dart';
import 'platform_detector.dart';

/// Controller that manages the AI chat assistant state and operations.
///
/// This class coordinates between the AI service layer and the UI widgets,
/// managing:
/// - Message history (limited to 100 messages)
/// - Suggestion generation and state
/// - Loading and error states
/// - Auto-generation of suggestions
///
/// The controller extends [ChangeNotifier] to notify listeners of state changes,
/// making it easy to integrate with Flutter's reactive UI framework.
///
/// Example:
/// ```dart
/// final controller = AssistantController();
/// await controller.initialize(
///   apiKey: 'your-api-key',
///   initialHistory: [
///     ChatMessage(text: 'Hello', author: 'user'),
///   ],
/// );
///
/// // Listen to state changes
/// controller.addListener(() {
///   print('Suggestions: ${controller.currentSuggestions}');
/// });
///
/// // Add a message and generate suggestions
/// await controller.addMessage(
///   ChatMessage(text: 'How can I help?', author: 'customer'),
/// );
/// ```
class AssistantController extends ChangeNotifier {
  /// The AI service used for generating suggestions
  AIService? _aiService;

  /// Internal message history (limited to 100 messages)
  final List<ChatMessage> _history = [];

  /// Current list of generated suggestions
  List<String> _currentSuggestions = [];

  /// Whether suggestions are currently being generated
  bool _isLoading = false;

  /// Current error message, if any
  String? _error;

  /// Whether to automatically generate suggestions when new messages are added
  bool _autoGenerateSuggestions = true;

  /// Maximum number of messages to keep in history
  static const int _maxHistorySize = 100;

  /// Optional callback for error notifications
  void Function(String error)? _onError;

  /// Timer for debouncing suggestion generation requests
  Timer? _debounceTimer;

  /// Debounce duration for suggestion generation (500ms)
  static const Duration _debounceDuration = Duration(milliseconds: 500);

  /// Gets the current list of suggestions.
  ///
  /// Returns an unmodifiable list to prevent external modification.
  List<String> get currentSuggestions => List.unmodifiable(_currentSuggestions);

  /// Gets whether suggestions are currently being generated.
  bool get isLoading => _isLoading;

  /// Gets the current error message, if any.
  String? get error => _error;

  /// Gets the current message history.
  ///
  /// Returns an unmodifiable list to prevent external modification.
  List<ChatMessage> get history => List.unmodifiable(_history);

  /// Gets whether auto-generation of suggestions is enabled.
  bool get autoGenerateSuggestions => _autoGenerateSuggestions;

  /// Initializes the controller with an API key and initial message history.
  ///
  /// This method:
  /// 1. Validates the API key
  /// 2. Selects and initializes the appropriate AI service via [PlatformDetector]
  /// 3. Stores the initial message history
  /// 4. Limits history to the most recent 100 messages if needed
  ///
  /// The [apiKey] is required for cloud-based AI services (Gemini API).
  /// The [initialHistory] provides context for suggestion generation.
  /// The [autoGenerate] flag controls whether suggestions are automatically
  /// generated when new messages are added (default: true).
  /// The [onError] callback is invoked when errors occur during suggestion generation.
  ///
  /// Throws [AssistantInitializationException] if initialization fails.
  ///
  /// SECURITY: The API key is never logged or exposed in error messages.
  ///
  /// Example:
  /// ```dart
  /// await controller.initialize(
  ///   apiKey: 'your-api-key',
  ///   initialHistory: [
  ///     ChatMessage(text: 'Hello', author: 'user'),
  ///     ChatMessage(text: 'Hi there!', author: 'agent'),
  ///   ],
  ///   autoGenerate: true,
  ///   onError: (error) => print('Error: $error'),
  /// );
  /// ```
  Future<void> initialize({
    required String apiKey,
    required List<ChatMessage> initialHistory,
    bool autoGenerate = true,
    void Function(String error)? onError,
  }) async {
    try {
      // SECURITY: Log initialization without exposing API key
      developer.log(
        'Initializing AssistantController',
        name: 'ai_chat_assistant.AssistantController',
      );

      // Validate API key (basic checks, detailed validation in service)
      if (apiKey.isEmpty) {
        throw AssistantInitializationException.invalidApiKey(
          'API key cannot be empty',
        );
      }

      // Validate API key format
      if (apiKey.trim() != apiKey) {
        throw AssistantInitializationException.invalidApiKey(
          'API key contains leading or trailing whitespace',
        );
      }

      if (apiKey.length < 20) {
        throw AssistantInitializationException.invalidApiKey(
          'API key appears to be too short',
        );
      }

      // Validate initial history
      for (int i = 0; i < initialHistory.length; i++) {
        final message = initialHistory[i];
        if (message.text.isEmpty) {
          throw AssistantInitializationException.invalidConfig(
            'Message at index $i has empty text',
          );
        }
        if (message.author.isEmpty) {
          throw AssistantInitializationException.invalidConfig(
            'Message at index $i has empty author',
          );
        }
      }

      developer.log(
        'Validation passed, selecting AI service',
        name: 'ai_chat_assistant.AssistantController',
      );

      // SECURITY: Pass API key to service selector
      // The key is validated and stored securely by the service
      _aiService = await PlatformDetector.selectService(apiKey);

      // Store auto-generation preference
      _autoGenerateSuggestions = autoGenerate;

      // Store error callback
      _onError = onError;

      // Store initial history
      _history.clear();
      _history.addAll(initialHistory);

      // Limit history to max size (keep most recent messages)
      if (_history.length > _maxHistorySize) {
        _history.removeRange(0, _history.length - _maxHistorySize);
      }

      // Clear any previous state
      _currentSuggestions = [];
      _isLoading = false;
      _error = null;

      developer.log(
        'AssistantController initialized successfully with ${_history.length} messages',
        name: 'ai_chat_assistant.AssistantController',
      );

      // Notify listeners of initialization
      notifyListeners();
    } catch (e) {
      // SECURITY: Log error without exposing API key
      developer.log(
        'Failed to initialize AssistantController',
        name: 'ai_chat_assistant.AssistantController',
        error: e is AssistantInitializationException
            ? e.message
            : 'Initialization failed',
      );

      if (e is AssistantInitializationException) {
        rethrow;
      }
      throw AssistantInitializationException(
        'Failed to initialize assistant controller: ${e.runtimeType}',
      );
    }
  }

  /// Adds a new message to the history.
  ///
  /// This method:
  /// 1. Validates the message
  /// 2. Appends the message to the internal history
  /// 3. Maintains chronological order (messages are added to the end)
  /// 4. Limits history to the most recent 100 messages
  /// 5. Triggers auto-generation of suggestions if enabled
  ///
  /// The [message] must be a valid [ChatMessage] with non-empty text and author.
  ///
  /// If [autoGenerateSuggestions] is enabled, this method will automatically
  /// call [generateSuggestions] after adding the message.
  ///
  /// Throws [ArgumentError] if the message has empty text or author.
  ///
  /// Example:
  /// ```dart
  /// await controller.addMessage(
  ///   ChatMessage(text: 'I need help', author: 'customer'),
  /// );
  /// // If auto-generate is enabled, suggestions will be generated automatically
  /// ```
  Future<void> addMessage(ChatMessage message) async {
    // Validate message
    if (message.text.isEmpty) {
      throw ArgumentError('Message text cannot be empty');
    }
    if (message.author.isEmpty) {
      throw ArgumentError('Message author cannot be empty');
    }

    // Add message to history
    _history.add(message);

    // Limit history to max size (remove oldest messages)
    if (_history.length > _maxHistorySize) {
      _history.removeAt(0);
    }

    // Notify listeners of history change
    notifyListeners();

    // Auto-generate suggestions if enabled (with debouncing)
    if (_autoGenerateSuggestions) {
      _debouncedGenerateSuggestions();
    }
  }

  /// Debounced version of [generateSuggestions] for auto-generation.
  ///
  /// This method cancels any pending generation requests and schedules a new one
  /// after a 500ms delay. This prevents excessive API calls when messages are
  /// added rapidly in succession.
  void _debouncedGenerateSuggestions() {
    // Cancel any pending timer
    _debounceTimer?.cancel();

    // Schedule new generation after debounce duration
    _debounceTimer = Timer(_debounceDuration, () {
      generateSuggestions();
    });
  }

  /// Generates AI-powered reply suggestions based on the current message history.
  ///
  /// This method:
  /// 1. Checks if the AI service is initialized
  /// 2. Prevents duplicate concurrent requests
  /// 3. Sets loading state and notifies listeners
  /// 4. Calls the AI service to generate suggestions
  /// 5. Updates state with results or errors
  /// 6. Notifies listeners of completion
  ///
  /// Returns a list of 2-5 suggestion strings.
  ///
  /// If the history is empty, returns an empty list without calling the AI service.
  /// If a request is already in progress, returns the current suggestions without
  /// making a new request.
  ///
  /// Throws [AssistantServiceException] if the AI service is not initialized.
  ///
  /// Example:
  /// ```dart
  /// final suggestions = await controller.generateSuggestions();
  /// print('Generated ${suggestions.length} suggestions');
  /// ```
  Future<List<String>> generateSuggestions() async {
    // Check if service is initialized
    if (_aiService == null) {
      throw const AssistantServiceException(
        'AI service not initialized. Call initialize() first.',
      );
    }

    // Prevent duplicate requests
    if (_isLoading) {
      return _currentSuggestions;
    }

    // Return empty if no history
    if (_history.isEmpty) {
      return [];
    }

    // Set loading state
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Get the last message for context
      final lastMessage = _history.last;

      // Generate suggestions using the AI service
      final suggestions = await _aiService!.generateSuggestions(
        history: _history,
        lastMessage: lastMessage,
        maxSuggestions: 5,
      );

      // Update state with results
      _currentSuggestions = suggestions;
      _isLoading = false;
      _error = null;

      // Notify listeners of success
      notifyListeners();

      return suggestions;
    } catch (e) {
      // Handle service errors gracefully
      _isLoading = false;

      // Set error message (user-friendly, no sensitive data)
      final errorMessage = e is AssistantServiceException
          ? e.message
          : 'Failed to generate suggestions: $e';
      _error = errorMessage;

      // Log error for debugging (without sensitive data)
      developer.log(
        'Suggestion generation failed, using fallback suggestions',
        name: 'ai_chat_assistant.AssistantController',
        error: e is AssistantServiceException
            ? e.message
            : e.runtimeType.toString(),
      );

      // Provide fallback suggestions
      _currentSuggestions = FallbackSuggestions.get(count: 3);

      // Invoke error callback if provided
      if (_onError != null) {
        _onError!(errorMessage);
      }

      // Notify listeners of error state (with fallback suggestions)
      notifyListeners();

      // Return fallback suggestions instead of throwing
      // This keeps the library in a usable state
      return _currentSuggestions;
    }
  }

  /// Disposes of the controller and releases all resources.
  ///
  /// This method:
  /// 1. Clears the message history from memory
  /// 2. Disposes the AI service and releases its resources
  /// 3. Clears all state (suggestions, errors, etc.)
  /// 4. Calls the parent dispose to clean up listeners
  ///
  /// After calling dispose, the controller should not be used again.
  /// A new controller must be created and initialized for further use.
  ///
  /// Example:
  /// ```dart
  /// controller.dispose();
  /// // Controller is now disposed and cannot be used
  /// ```
  @override
  void dispose() {
    // Cancel any pending debounce timer
    _debounceTimer?.cancel();
    _debounceTimer = null;

    // Clear message history from memory
    _history.clear();

    // Dispose AI service
    _aiService?.dispose();
    _aiService = null;

    // Clear all state
    _currentSuggestions = [];
    _isLoading = false;
    _error = null;
    _onError = null;

    // Call parent dispose to clean up listeners
    super.dispose();
  }
}
