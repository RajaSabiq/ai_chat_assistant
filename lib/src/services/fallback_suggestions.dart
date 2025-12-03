/// Provides default fallback suggestions when AI services fail.
///
/// These suggestions are used when:
/// - All retry attempts fail
/// - Network is unavailable
/// - API errors occur
/// - Service is temporarily unavailable
class FallbackSuggestions {
  /// Default fallback suggestions that are contextually neutral
  /// and can be used in most customer service scenarios.
  static const List<String> defaults = [
    'I understand. Let me help you with that.',
    'Thank you for reaching out. Could you provide more details?',
    'I appreciate your patience. Let me look into this for you.',
    'I\'m here to help. Can you tell me more about the issue?',
    'Let me assist you with this right away.',
  ];

  /// Returns a subset of fallback suggestions.
  ///
  /// [count] specifies how many suggestions to return (default: 3).
  /// The count is clamped between 2 and 5 to match the requirement.
  static List<String> get({int count = 3}) {
    final clampedCount = count.clamp(2, 5);
    return defaults.take(clampedCount).toList();
  }

  /// Returns all available fallback suggestions.
  static List<String> getAll() {
    return List.unmodifiable(defaults);
  }
}
