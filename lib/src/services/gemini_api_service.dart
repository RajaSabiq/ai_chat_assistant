import 'dart:async';
import 'dart:developer' as developer;

import 'package:google_generative_ai/google_generative_ai.dart';

import '../models/chat_message.dart';
import '../utils/exceptions.dart';
import 'ai_service.dart';

/// Implementation of [AIService] using Google's Gemini API (cloud-based).
///
/// This service is used for:
/// - iOS devices (all versions)
/// - Android devices below version 14
/// - Android 14+ devices when Gemini Nano is unavailable
///
/// The service communicates with Google's cloud-based Gemini API to generate
/// contextually relevant reply suggestions based on chat message history.
///
/// SECURITY:
/// - All API communications use HTTPS (enforced by google_generative_ai package)
/// - SSL/TLS certificates are automatically validated by the Dart HTTP client
/// - API keys are never logged or exposed in error messages
/// - API keys are cleared from memory on disposal
class GeminiAPIService implements AIService {
  /// The API key for authenticating with Gemini API
  /// SECURITY: Stored in memory only, never logged, cleared on disposal
  String? _apiKey;

  /// The Gemini generative model instance
  GenerativeModel? _model;

  /// Whether the service has been initialized
  bool _isInitialized = false;

  /// Cache for storing suggestions by context hash
  final Map<String, _CacheEntry> _cache = {};

  /// Cache expiration duration (5 minutes)
  static const _cacheExpiration = Duration(minutes: 5);

  /// Creates a [GeminiAPIService] with the given [apiKey].
  ///
  /// The API key must be valid and obtained from Google AI Studio.
  /// Get your API key at: https://makersuite.google.com/app/apikey
  ///
  /// SECURITY NOTE: The API key is stored in memory only and is never logged
  /// or exposed in error messages. It is cleared when dispose() is called.
  GeminiAPIService(String apiKey) {
    // Validate API key format before storing
    _validateApiKey(apiKey);
    
    // Store API key securely (in memory only)
    _apiKey = apiKey;
  }

  /// Validates the API key format.
  ///
  /// SECURITY: This method performs validation without logging the actual key.
  /// Only validation errors are logged, never the key itself.
  void _validateApiKey(String apiKey) {
    if (apiKey.isEmpty) {
      throw AssistantInitializationException.invalidApiKey(
        'API key cannot be empty',
      );
    }

    // Check for whitespace (security issue)
    if (apiKey.trim() != apiKey) {
      throw AssistantInitializationException.invalidApiKey(
        'API key contains leading or trailing whitespace',
      );
    }

    // Check minimum length (Gemini API keys are typically 39 characters)
    if (apiKey.length < 20) {
      throw AssistantInitializationException.invalidApiKey(
        'API key appears to be too short. Gemini API keys are typically longer.',
      );
    }

    // Check for common placeholder values (security best practice)
    final lowerKey = apiKey.toLowerCase();
    if (lowerKey.contains('your-api-key') ||
        lowerKey.contains('your_api_key') ||
        lowerKey.contains('replace') ||
        lowerKey.contains('example') ||
        lowerKey.contains('test-key') ||
        lowerKey == 'null' ||
        lowerKey == 'undefined') {
      throw AssistantInitializationException.invalidApiKey(
        'API key appears to be a placeholder. Please provide a valid Gemini API key.',
      );
    }

    // Check for valid characters (alphanumeric, hyphens, underscores)
    final validKeyPattern = RegExp(r'^[A-Za-z0-9_-]+$');
    if (!validKeyPattern.hasMatch(apiKey)) {
      throw AssistantInitializationException.invalidApiKey(
        'API key contains invalid characters. API keys should only contain alphanumeric characters, hyphens, and underscores.',
      );
    }
  }

  @override
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    // SECURITY: Verify API key is still available
    if (_apiKey == null || _apiKey!.isEmpty) {
      throw AssistantInitializationException.invalidApiKey(
        'API key is not available. Service may have been disposed.',
      );
    }

    try {
      developer.log(
        'Initializing Gemini API service with HTTPS enforcement',
        name: 'ai_chat_assistant.GeminiAPIService',
      );

      // Initialize the Gemini model with gemini-1.5-flash-latest
      // Alternative models you can try if this doesn't work:
      // - 'gemini-1.5-flash-8b-latest'
      // - 'gemini-1.5-pro-latest' 
      // - 'gemini-pro' (older but stable)
      // SECURITY: 
      // - API key is passed directly to the model, never logged
      // - All API calls use HTTPS by default (enforced by google_generative_ai package)
      // - SSL/TLS certificates are validated automatically by the Dart HTTP client
      _model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey!,
      );

      _isInitialized = true;

      developer.log(
        'Gemini API service initialized successfully with secure HTTPS connection',
        name: 'ai_chat_assistant.GeminiAPIService',
      );
    } catch (e) {
      // SECURITY: Log error without exposing API key
      developer.log(
        'Failed to initialize Gemini API service',
        name: 'ai_chat_assistant.GeminiAPIService',
        error: 'Initialization failed - check API key validity',
      );
      throw AssistantInitializationException.serviceInitializationFailed(e);
    }
  }

  @override
  Future<List<String>> generateSuggestions({
    required List<ChatMessage> history,
    required ChatMessage lastMessage,
    int maxSuggestions = 5,
  }) async {
    if (!_isInitialized || _model == null) {
      throw AssistantServiceException.generic(
        'Service not initialized. Call initialize() first.',
      );
    }

    // Validate maxSuggestions is within bounds (2-5)
    final clampedMax = maxSuggestions.clamp(2, 5);

    // Generate cache key from context
    final cacheKey = _generateCacheKey(history, lastMessage, clampedMax);

    // Check cache first
    final cachedEntry = _cache[cacheKey];
    if (cachedEntry != null && !cachedEntry.isExpired) {
      return cachedEntry.suggestions;
    }

    // Generate new suggestions with retry logic
    final suggestions = await _generateWithRetry(history, lastMessage, clampedMax);

    // Store in cache
    _cache[cacheKey] = _CacheEntry(
      suggestions: suggestions,
      timestamp: DateTime.now(),
    );

    // Clean up expired cache entries to optimize memory
    _cleanExpiredCache();

    return suggestions;
  }

  /// Generates a cache key from the conversation context.
  ///
  /// The key is based on the message history and parameters to ensure
  /// identical contexts return cached results.
  String _generateCacheKey(
    List<ChatMessage> history,
    ChatMessage lastMessage,
    int maxSuggestions,
  ) {
    final buffer = StringBuffer();
    
    // Include history messages
    for (final message in history) {
      buffer.write('${message.author}:${message.text}|');
    }
    
    // Include last message
    buffer.write('${lastMessage.author}:${lastMessage.text}|');
    
    // Include max suggestions
    buffer.write('max:$maxSuggestions');
    
    return buffer.toString();
  }

  /// Removes expired entries from the cache to optimize memory usage.
  void _cleanExpiredCache() {
    _cache.removeWhere((key, entry) => entry.isExpired);
  }

  /// Generates suggestions with retry logic and exponential backoff.
  ///
  /// Retries up to 3 times with delays of 1s, 2s, and 4s between attempts.
  /// Handles network errors, timeouts, and other transient failures.
  Future<List<String>> _generateWithRetry(
    List<ChatMessage> history,
    ChatMessage lastMessage,
    int maxSuggestions,
  ) async {
    const maxRetries = 3;
    const timeoutDuration = Duration(seconds: 30);
    final backoffDelays = [
      const Duration(seconds: 1),
      const Duration(seconds: 2),
      const Duration(seconds: 4),
    ];

    Exception? lastException;

    for (int attempt = 0; attempt < maxRetries; attempt++) {
      try {
        // Build the prompt from message history
        final prompt = _buildPrompt(history, lastMessage, maxSuggestions);

        // Generate content with timeout
        final response = await _model!
            .generateContent([Content.text(prompt)])
            .timeout(timeoutDuration);

        // Parse the response
        final suggestions = _parseResponse(response, maxSuggestions);

        return suggestions;
      } on TimeoutException catch (e) {
        lastException = AssistantServiceException.timeout(e);
      } catch (e) {
        // Categorize the error and log it (without sensitive data)
        if (_isAuthError(e)) {
          developer.log(
            'Authentication error on attempt ${attempt + 1}/$maxRetries',
            name: 'ai_chat_assistant.GeminiAPIService',
            error: 'Authentication failed - check API key validity',
          );
          // Don't retry auth errors - they won't succeed
          throw AssistantServiceException.authenticationFailed(e);
        } else if (_isNetworkError(e)) {
          developer.log(
            'Network error on attempt ${attempt + 1}/$maxRetries',
            name: 'ai_chat_assistant.GeminiAPIService',
            error: 'Network connectivity issue',
          );
          lastException = AssistantServiceException.networkError(e);
        } else if (_isRateLimitError(e)) {
          developer.log(
            'Rate limit error on attempt ${attempt + 1}/$maxRetries',
            name: 'ai_chat_assistant.GeminiAPIService',
            error: 'API rate limit exceeded',
          );
          // For rate limiting, use longer backoff on subsequent retries
          lastException = AssistantServiceException.rateLimitExceeded(e);
        } else if (_isServiceUnavailable(e)) {
          developer.log(
            'Service unavailable on attempt ${attempt + 1}/$maxRetries',
            name: 'ai_chat_assistant.GeminiAPIService',
            error: 'AI service temporarily unavailable',
          );
          lastException = AssistantServiceException.serviceUnavailable(e);
        } else {
          developer.log(
            'Unknown error on attempt ${attempt + 1}/$maxRetries',
            name: 'ai_chat_assistant.GeminiAPIService',
            error: e.runtimeType.toString(),
          );
          lastException = AssistantServiceException.generic(
            'Failed to generate suggestions: ${e.toString()}',
            e,
          );
        }
      }

      // If this wasn't the last attempt, wait before retrying
      if (attempt < maxRetries - 1) {
        // Use longer backoff for rate limit errors
        if (lastException is AssistantServiceException && 
            _isRateLimitError(lastException)) {
          await Future.delayed(Duration(seconds: 3 * (attempt + 1)));
        } else {
          await Future.delayed(backoffDelays[attempt]);
        }
      }
    }

    // All retries failed, log and throw the last exception
    developer.log(
      'All $maxRetries retry attempts failed',
      name: 'ai_chat_assistant.GeminiAPIService',
      error: 'Suggestion generation failed after retries',
    );
    
    // Note: Fallback suggestions from FallbackSuggestions.get() should be
    // provided by the controller layer when catching this exception
    throw lastException!;
  }

  /// Checks if an error is a network-related error.
  bool _isNetworkError(Object error) {
    final errorString = error.toString().toLowerCase();
    return errorString.contains('socket') ||
        errorString.contains('network') ||
        errorString.contains('connection') ||
        errorString.contains('failed host lookup');
  }

  /// Checks if an error is an authentication error.
  ///
  /// SECURITY: This method checks error types without exposing the API key.
  /// Error messages are sanitized to prevent key leakage.
  bool _isAuthError(Object error) {
    final errorString = error.toString().toLowerCase();
    return errorString.contains('unauthorized') ||
        errorString.contains('invalid api key') ||
        errorString.contains('api key not valid') ||
        errorString.contains('authentication') ||
        errorString.contains('permission denied') ||
        errorString.contains('403') ||
        errorString.contains('401');
  }

  /// Checks if an error is a rate limit error.
  bool _isRateLimitError(Object error) {
    final errorString = error.toString().toLowerCase();
    return errorString.contains('rate limit') ||
        errorString.contains('quota exceeded') ||
        errorString.contains('quota') ||
        errorString.contains('429') ||
        errorString.contains('too many requests') ||
        errorString.contains('resource exhausted');
  }

  /// Checks if an error is a service unavailability error.
  bool _isServiceUnavailable(Object error) {
    final errorString = error.toString().toLowerCase();
    return errorString.contains('503') ||
        errorString.contains('service unavailable') ||
        errorString.contains('temporarily unavailable') ||
        errorString.contains('502') ||
        errorString.contains('bad gateway');
  }

  /// Builds an optimized prompt for the Gemini API from the message history.
  ///
  /// The prompt is concise to reduce token usage and improve response time.
  /// It includes:
  /// - Brief task description
  /// - Recent conversation context (last 10 messages for efficiency)
  /// - Clear output format instructions
  String _buildPrompt(
    List<ChatMessage> history,
    ChatMessage lastMessage,
    int maxSuggestions,
  ) {
    final buffer = StringBuffer();

    // Concise task description
    buffer.write('Generate $maxSuggestions brief reply suggestions for a customer service agent.\n\n');

    // Include only recent history for efficiency (last 10 messages)
    // This reduces token usage while maintaining context
    final recentHistory = history.length > 10 
        ? history.sublist(history.length - 10) 
        : history;

    buffer.write('Recent conversation:\n');
    for (final message in recentHistory) {
      buffer.write('${message.author}: ${message.text}\n');
    }

    // Include the last message if not already in history
    if (recentHistory.isEmpty || recentHistory.last != lastMessage) {
      buffer.write('${lastMessage.author}: ${lastMessage.text}\n');
    }

    // Concise output format instructions
    buffer.write('\nReturn $maxSuggestions helpful, concise replies (1-2 sentences each), one per line, no numbering.');

    return buffer.toString();
  }

  /// Parses the API response to extract suggestion strings.
  ///
  /// Expects the response to contain suggestions separated by newlines.
  /// Returns between 2 and [maxSuggestions] suggestions.
  List<String> _parseResponse(
    GenerateContentResponse response,
    int maxSuggestions,
  ) {
    // Extract text from response
    final text = response.text;

    if (text == null || text.isEmpty) {
      throw AssistantServiceException.invalidResponse(
        'Empty response from API',
      );
    }

    // Split by newlines and filter out empty lines
    final suggestions = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .take(maxSuggestions)
        .toList();

    // Ensure we have at least 2 suggestions
    if (suggestions.length < 2) {
      throw AssistantServiceException.invalidResponse(
        'Received fewer than 2 suggestions from API',
      );
    }

    return suggestions;
  }

  @override
  void dispose() {
    // SECURITY: Clear API key from memory
    // This helps prevent the key from lingering in memory after disposal
    _apiKey = null;
    
    _model = null;
    _isInitialized = false;
    _cache.clear();
    
    developer.log(
      'Gemini API service disposed, API key cleared from memory',
      name: 'ai_chat_assistant.GeminiAPIService',
    );
  }

  /// SECURITY: Override toString to prevent accidental API key exposure in logs.
  ///
  /// This ensures that if the service instance is accidentally logged or printed,
  /// the API key will not be exposed.
  @override
  String toString() {
    return 'GeminiAPIService(initialized: $_isInitialized, cacheSize: ${_cache.length})';
  }
}

/// Internal class for caching suggestion results.
class _CacheEntry {
  /// The cached suggestions
  final List<String> suggestions;

  /// When this entry was created
  final DateTime timestamp;

  _CacheEntry({
    required this.suggestions,
    required this.timestamp,
  });

  /// Checks if this cache entry has expired (older than 5 minutes).
  bool get isExpired {
    return DateTime.now().difference(timestamp) > GeminiAPIService._cacheExpiration;
  }
}
