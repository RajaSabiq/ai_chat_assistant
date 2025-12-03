/// Base exception class for AI Chat Assistant library errors.
abstract class AssistantException implements Exception {
  /// A human-readable error message
  final String message;

  /// Optional underlying cause of the error
  final Object? cause;

  /// Creates an [AssistantException] with the given [message] and optional [cause].
  const AssistantException(this.message, [this.cause]);

  @override
  String toString() {
    // Never expose sensitive data in error messages
    // The message should already be sanitized by factory constructors
    if (cause != null) {
      // Don't include full cause details to avoid exposing sensitive data
      return '$runtimeType: $message\nCaused by: ${cause.runtimeType}';
    }
    return '$runtimeType: $message';
  }
}

/// Exception thrown when the AI Chat Assistant fails to initialize.
///
/// This typically occurs due to:
/// - Invalid or missing API key
/// - Invalid configuration parameters
/// - Platform detection failures
/// - Service initialization failures
class AssistantInitializationException extends AssistantException {
  /// Creates an [AssistantInitializationException] with the given [message].
  ///
  /// Optionally includes the underlying [cause] of the initialization failure.
  const AssistantInitializationException(super.message, [super.cause]);

  /// Creates an exception for invalid API key
  factory AssistantInitializationException.invalidApiKey([String? details]) {
    final message = details != null
        ? 'Invalid API key: $details. Please provide a valid Gemini API key from https://makersuite.google.com/app/apikey'
        : 'Invalid API key. Please provide a valid Gemini API key from https://makersuite.google.com/app/apikey';
    return AssistantInitializationException(message);
  }

  /// Creates an exception for invalid configuration
  factory AssistantInitializationException.invalidConfig(String details) {
    return AssistantInitializationException(
      'Invalid configuration: $details',
    );
  }

  /// Creates an exception for platform detection failure
  factory AssistantInitializationException.platformDetectionFailed(
    Object cause,
  ) {
    return AssistantInitializationException(
      'Failed to detect platform or select appropriate AI service. '
      'The library will attempt to use the default cloud service.',
      cause,
    );
  }

  /// Creates an exception for service initialization failure
  factory AssistantInitializationException.serviceInitializationFailed(
    Object cause,
  ) {
    return AssistantInitializationException(
      'Failed to initialize AI service. Please check your API key and network connection.',
      cause,
    );
  }
}

/// Exception thrown when an AI service operation fails.
///
/// This typically occurs due to:
/// - Network failures
/// - API errors (rate limiting, authentication, etc.)
/// - Invalid responses from the AI service
/// - Timeout errors
class AssistantServiceException extends AssistantException {
  /// Creates an [AssistantServiceException] with the given [message].
  ///
  /// Optionally includes the underlying [cause] of the service failure.
  const AssistantServiceException(super.message, [super.cause]);

  /// Creates an exception for network failures
  factory AssistantServiceException.networkError([Object? cause]) {
    return AssistantServiceException(
      'Network error occurred while communicating with AI service. '
      'Please check your internet connection and try again.',
      cause,
    );
  }

  /// Creates an exception for API authentication failures
  factory AssistantServiceException.authenticationFailed([Object? cause]) {
    return AssistantServiceException(
      'Authentication failed. Please verify your API key is valid and has not expired.',
      cause,
    );
  }

  /// Creates an exception for rate limiting
  factory AssistantServiceException.rateLimitExceeded([Object? cause]) {
    return AssistantServiceException(
      'API rate limit exceeded. Please try again later.',
      cause,
    );
  }

  /// Creates an exception for timeout errors
  factory AssistantServiceException.timeout([Object? cause]) {
    return AssistantServiceException(
      'Request timed out. The AI service took too long to respond. Please try again.',
      cause,
    );
  }

  /// Creates an exception for invalid API responses
  factory AssistantServiceException.invalidResponse(String details,
      [Object? cause]) {
    return AssistantServiceException(
      'Received invalid response from AI service: $details',
      cause,
    );
  }

  /// Creates an exception for service unavailability
  factory AssistantServiceException.serviceUnavailable([Object? cause]) {
    return AssistantServiceException(
      'AI service is currently unavailable. Please try again later.',
      cause,
    );
  }

  /// Creates a generic service error
  factory AssistantServiceException.generic(String message, [Object? cause]) {
    return AssistantServiceException(message, cause);
  }
}
