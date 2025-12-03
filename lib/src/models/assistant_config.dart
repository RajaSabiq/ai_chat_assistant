import 'chat_message.dart';

/// Configuration for initializing the AI Chat Assistant.
///
/// Contains all necessary settings for library initialization including
/// API credentials, message history, and behavior options.
class AssistantConfig {
  /// The API key for accessing Gemini AI services
  final String apiKey;

  /// Initial message history to provide context to the AI
  final List<ChatMessage> initialHistory;

  /// Whether to automatically generate suggestions when new messages are added
  final bool autoGenerateSuggestions;

  /// Maximum number of messages to retain in history
  final int maxHistorySize;

  /// Maximum number of suggestions to generate
  final int maxSuggestions;

  /// Creates an [AssistantConfig] with the specified settings.
  ///
  /// [apiKey] is required and must be a valid Gemini API key.
  /// [initialHistory] defaults to an empty list if not provided.
  /// [autoGenerateSuggestions] defaults to true.
  /// [maxHistorySize] defaults to 100 messages.
  /// [maxSuggestions] defaults to 5.
  ///
  /// Throws [ArgumentError] if validation fails.
  AssistantConfig({
    required this.apiKey,
    List<ChatMessage>? initialHistory,
    this.autoGenerateSuggestions = true,
    this.maxHistorySize = 100,
    this.maxSuggestions = 5,
  }) : initialHistory = initialHistory ?? [] {
    _validate();
  }

  /// Validates the configuration parameters.
  ///
  /// Throws [ArgumentError] if any validation fails.
  void _validate() {
    if (apiKey.isEmpty) {
      throw ArgumentError(
        'API key cannot be empty. Please provide a valid Gemini API key. '
        'You can obtain one from https://makersuite.google.com/app/apikey',
      );
    }

    // Basic API key format validation (Gemini keys typically start with specific patterns)
    if (apiKey.length < 20) {
      throw ArgumentError(
        'API key appears to be invalid (too short). '
        'Please verify your Gemini API key.',
      );
    }

    if (maxHistorySize < 1) {
      throw ArgumentError(
        'maxHistorySize must be at least 1, got: $maxHistorySize',
      );
    }

    if (maxHistorySize > 1000) {
      throw ArgumentError(
        'maxHistorySize cannot exceed 1000 for performance reasons, got: $maxHistorySize',
      );
    }

    if (maxSuggestions < 1) {
      throw ArgumentError(
        'maxSuggestions must be at least 1, got: $maxSuggestions',
      );
    }

    if (maxSuggestions > 10) {
      throw ArgumentError(
        'maxSuggestions cannot exceed 10, got: $maxSuggestions',
      );
    }
  }

  /// Creates a copy of this [AssistantConfig] with the given fields replaced.
  AssistantConfig copyWith({
    String? apiKey,
    List<ChatMessage>? initialHistory,
    bool? autoGenerateSuggestions,
    int? maxHistorySize,
    int? maxSuggestions,
  }) {
    return AssistantConfig(
      apiKey: apiKey ?? this.apiKey,
      initialHistory: initialHistory ?? this.initialHistory,
      autoGenerateSuggestions:
          autoGenerateSuggestions ?? this.autoGenerateSuggestions,
      maxHistorySize: maxHistorySize ?? this.maxHistorySize,
      maxSuggestions: maxSuggestions ?? this.maxSuggestions,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is AssistantConfig &&
        other.apiKey == apiKey &&
        _listEquals(other.initialHistory, initialHistory) &&
        other.autoGenerateSuggestions == autoGenerateSuggestions &&
        other.maxHistorySize == maxHistorySize &&
        other.maxSuggestions == maxSuggestions;
  }

  @override
  int get hashCode {
    return apiKey.hashCode ^
        initialHistory.hashCode ^
        autoGenerateSuggestions.hashCode ^
        maxHistorySize.hashCode ^
        maxSuggestions.hashCode;
  }

  @override
  String toString() {
    return 'AssistantConfig('
        'apiKey: ${_maskApiKey(apiKey)}, '
        'initialHistory: ${initialHistory.length} messages, '
        'autoGenerateSuggestions: $autoGenerateSuggestions, '
        'maxHistorySize: $maxHistorySize, '
        'maxSuggestions: $maxSuggestions)';
  }

  /// Masks the API key for safe logging
  String _maskApiKey(String key) {
    if (key.length <= 8) return '***';
    return '${key.substring(0, 4)}...${key.substring(key.length - 4)}';
  }

  /// Helper to compare lists
  bool _listEquals<T>(List<T>? a, List<T>? b) {
    if (a == null) return b == null;
    if (b == null || a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
