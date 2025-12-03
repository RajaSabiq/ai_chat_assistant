/// Utility class for sanitizing and validating user input.
///
/// This class provides methods to:
/// - Sanitize message text to prevent injection attacks
/// - Validate input length and format
/// - Remove potentially harmful characters
///
/// SECURITY: All user input should be sanitized before being processed
/// or sent to external services.
class InputSanitizer {
  /// Private constructor to prevent instantiation
  InputSanitizer._();

  /// Maximum allowed length for a single message (10,000 characters)
  static const int maxMessageLength = 10000;

  /// Maximum allowed length for author field (100 characters)
  static const int maxAuthorLength = 100;

  /// Sanitizes message text by removing potentially harmful content.
  ///
  /// This method:
  /// - Trims leading and trailing whitespace
  /// - Removes null bytes and other control characters
  /// - Limits length to prevent memory issues
  /// - Normalizes line breaks
  ///
  /// Returns the sanitized text.
  ///
  /// Throws [ArgumentError] if the text is empty after sanitization.
  static String sanitizeMessageText(String text) {
    if (text.isEmpty) {
      throw ArgumentError('Message text cannot be empty');
    }

    // Trim whitespace
    String sanitized = text.trim();

    // Remove null bytes (security risk)
    sanitized = sanitized.replaceAll('\u0000', '');

    // Remove other potentially harmful control characters
    // Keep only printable characters, newlines, tabs, and carriage returns
    sanitized = sanitized.replaceAll(
      RegExp(r'[\x00-\x08\x0B-\x0C\x0E-\x1F\x7F]'),
      '',
    );

    // Normalize line breaks (convert \r\n and \r to \n)
    sanitized = sanitized.replaceAll('\r\n', '\n');
    sanitized = sanitized.replaceAll('\r', '\n');

    // Limit consecutive newlines to prevent formatting abuse
    sanitized = sanitized.replaceAll(RegExp(r'\n{4,}'), '\n\n\n');

    // Trim again after sanitization
    sanitized = sanitized.trim();

    // Validate length
    if (sanitized.isEmpty) {
      throw ArgumentError('Message text is empty after sanitization');
    }

    if (sanitized.length > maxMessageLength) {
      throw ArgumentError(
        'Message text exceeds maximum length of $maxMessageLength characters',
      );
    }

    return sanitized;
  }

  /// Sanitizes author field by removing potentially harmful content.
  ///
  /// This method:
  /// - Trims leading and trailing whitespace
  /// - Removes control characters
  /// - Limits length
  /// - Ensures only safe characters are used
  ///
  /// Returns the sanitized author string.
  ///
  /// Throws [ArgumentError] if the author is empty after sanitization.
  static String sanitizeAuthor(String author) {
    if (author.isEmpty) {
      throw ArgumentError('Author cannot be empty');
    }

    // Trim whitespace
    String sanitized = author.trim();

    // Remove null bytes and control characters
    sanitized = sanitized.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '');

    // Trim again after sanitization
    sanitized = sanitized.trim();

    // Validate length
    if (sanitized.isEmpty) {
      throw ArgumentError('Author is empty after sanitization');
    }

    if (sanitized.length > maxAuthorLength) {
      throw ArgumentError(
        'Author exceeds maximum length of $maxAuthorLength characters',
      );
    }

    return sanitized;
  }

  /// Validates that a string doesn't contain SQL injection patterns.
  ///
  /// This is a defense-in-depth measure. While the library doesn't use SQL,
  /// this helps prevent issues if the host application uses the data in SQL queries.
  ///
  /// Returns true if the text appears safe, false otherwise.
  static bool containsSqlInjectionPatterns(String text) {
    final lowerText = text.toLowerCase();

    // Common SQL injection patterns
    final patterns = [
      "'; drop table",
      "'; delete from",
      "'; update ",
      "'; insert into",
      "' or '1'='1",
      "' or 1=1",
      "admin'--",
      "admin' #",
      "' union select",
      "' and '1'='1",
    ];

    for (final pattern in patterns) {
      if (lowerText.contains(pattern)) {
        return true;
      }
    }

    return false;
  }

  /// Validates that a string doesn't contain script injection patterns.
  ///
  /// This helps prevent XSS (Cross-Site Scripting) attacks if the text
  /// is displayed in a web context.
  ///
  /// Returns true if the text appears safe, false otherwise.
  static bool containsScriptInjectionPatterns(String text) {
    final lowerText = text.toLowerCase();

    // Common script injection patterns
    final patterns = [
      '<script',
      '</script>',
      'javascript:',
      'onerror=',
      'onload=',
      'onclick=',
      '<iframe',
      '</iframe>',
      'eval(',
      'expression(',
    ];

    for (final pattern in patterns) {
      if (lowerText.contains(pattern)) {
        return true;
      }
    }

    return false;
  }

  /// Performs comprehensive validation on message text.
  ///
  /// This method checks for:
  /// - Empty or whitespace-only text
  /// - Excessive length
  /// - Injection patterns
  ///
  /// Returns true if the text is valid, false otherwise.
  static bool isValidMessageText(String text) {
    if (text.trim().isEmpty) {
      return false;
    }

    if (text.length > maxMessageLength) {
      return false;
    }

    if (containsSqlInjectionPatterns(text)) {
      return false;
    }

    if (containsScriptInjectionPatterns(text)) {
      return false;
    }

    return true;
  }

  /// Performs comprehensive validation on author field.
  ///
  /// This method checks for:
  /// - Empty or whitespace-only author
  /// - Excessive length
  /// - Invalid characters
  ///
  /// Returns true if the author is valid, false otherwise.
  static bool isValidAuthor(String author) {
    if (author.trim().isEmpty) {
      return false;
    }

    if (author.length > maxAuthorLength) {
      return false;
    }

    // Author should only contain alphanumeric, spaces, hyphens, underscores
    final validAuthorPattern = RegExp(r'^[a-zA-Z0-9\s_-]+$');
    if (!validAuthorPattern.hasMatch(author.trim())) {
      return false;
    }

    return true;
  }
}
