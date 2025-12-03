import '../utils/input_sanitizer.dart';

/// A simple data structure representing a chat message.
///
/// Contains the essential information needed for AI context:
/// - [text]: The message content
/// - [author]: The identifier of who sent the message
/// - [timestamp]: When the message was sent
///
/// SECURITY: All text and author fields are automatically sanitized
/// to prevent injection attacks and ensure data integrity.
class ChatMessage {
  /// The content of the message (sanitized)
  final String text;

  /// The identifier of the message author (sanitized)
  final String author;

  /// When the message was sent
  final DateTime timestamp;

  /// Creates a new [ChatMessage].
  ///
  /// [text] and [author] are required and will be automatically sanitized.
  /// [timestamp] defaults to the current time if not provided.
  ///
  /// SECURITY: Input is sanitized to remove potentially harmful characters
  /// and prevent injection attacks.
  ///
  /// Throws [ArgumentError] if:
  /// - [text] or [author] is empty after sanitization
  /// - [text] exceeds maximum length (10,000 characters)
  /// - [author] exceeds maximum length (100 characters)
  /// - Input contains injection patterns
  ChatMessage({
    required String text,
    required String author,
    DateTime? timestamp,
  })  : text = InputSanitizer.sanitizeMessageText(text),
        author = InputSanitizer.sanitizeAuthor(author),
        timestamp = timestamp ?? DateTime.now() {
    // Additional validation after sanitization
    if (!InputSanitizer.isValidMessageText(this.text)) {
      throw ArgumentError(
        'Message text contains invalid or potentially harmful content',
      );
    }
    if (!InputSanitizer.isValidAuthor(this.author)) {
      throw ArgumentError(
        'Author contains invalid characters. Use only alphanumeric characters, spaces, hyphens, and underscores.',
      );
    }
  }

  /// Creates a [ChatMessage] from a map.
  ///
  /// Expected map format:
  /// ```dart
  /// {
  ///   'text': 'Hello',
  ///   'author': 'user',
  ///   'timestamp': '2024-01-01T12:00:00.000Z' // ISO 8601 string
  /// }
  /// ```
  ///
  /// The timestamp field is optional and will default to current time.
  ///
  /// SECURITY: Input is automatically sanitized and validated.
  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    final text = map['text'] as String?;
    final author = map['author'] as String?;

    if (text == null || text.isEmpty) {
      throw ArgumentError('Map must contain non-empty "text" field');
    }
    if (author == null || author.isEmpty) {
      throw ArgumentError('Map must contain non-empty "author" field');
    }

    DateTime? timestamp;
    if (map['timestamp'] != null) {
      if (map['timestamp'] is String) {
        try {
          timestamp = DateTime.parse(map['timestamp'] as String);
        } catch (e) {
          throw ArgumentError('Invalid timestamp format: ${map['timestamp']}');
        }
      } else if (map['timestamp'] is DateTime) {
        timestamp = map['timestamp'] as DateTime;
      } else {
        throw ArgumentError('Timestamp must be a String or DateTime');
      }
    }

    // Constructor will sanitize and validate the input
    return ChatMessage(
      text: text,
      author: author,
      timestamp: timestamp,
    );
  }

  /// Converts this [ChatMessage] to a map.
  ///
  /// Returns a map with the format:
  /// ```dart
  /// {
  ///   'text': 'Hello',
  ///   'author': 'user',
  ///   'timestamp': '2024-01-01T12:00:00.000Z' // ISO 8601 string
  /// }
  /// ```
  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'author': author,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ChatMessage &&
        other.text == text &&
        other.author == author &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode => text.hashCode ^ author.hashCode ^ timestamp.hashCode;

  @override
  String toString() {
    return 'ChatMessage(text: $text, author: $author, timestamp: $timestamp)';
  }
}
