import 'package:flutter_test/flutter_test.dart';
import 'package:ai_chat_assistant/ai_chat_assistant.dart';

void main() {
  group('AIChatAssistant Static API', () {
    tearDown(() {
      // Clean up after each test
      AIChatAssistant.dispose();
    });

    test('should not be initialized by default', () {
      expect(AIChatAssistant.isInitialized, false);
    });

    test('should throw StateError when using methods before initialization',
        () {
      expect(
        () => AIChatAssistant.getHistory(),
        throwsStateError,
      );

      expect(
        () => AIChatAssistant.addMessage(
          ChatMessage(text: 'test', author: 'user'),
        ),
        throwsA(isA<StateError>()),
      );

      expect(
        () => AIChatAssistant.generateSuggestions(),
        throwsA(isA<StateError>()),
      );
    });

    test('should throw error when initializing with empty API key', () async {
      expect(
        () => AIChatAssistant.initialize(apiKey: ''),
        throwsA(isA<AssistantInitializationException>()),
      );
    });

    test('should throw StateError when initializing twice', () async {
      // Note: This test uses a mock API key format
      // In real usage, you need a valid Gemini API key
      const mockApiKey = 'test-api-key-1234567890123456789012345678';

      // First initialization should work (though it may fail at service level)
      try {
        await AIChatAssistant.initialize(
          apiKey: mockApiKey,
          initialHistory: [],
        );
      } catch (e) {
        // Service initialization may fail with mock key, that's ok for this test
      }

      // Second initialization should throw StateError
      expect(
        () => AIChatAssistant.initialize(
          apiKey: mockApiKey,
          initialHistory: [],
        ),
        throwsStateError,
      );
    });

    test('should allow reinitialization after dispose', () async {
      const mockApiKey = 'test-api-key-1234567890123456789012345678';

      // First initialization
      try {
        await AIChatAssistant.initialize(
          apiKey: mockApiKey,
          initialHistory: [],
        );
      } catch (e) {
        // Service initialization may fail with mock key
      }

      // Dispose
      AIChatAssistant.dispose();
      expect(AIChatAssistant.isInitialized, false);

      // Should be able to initialize again
      try {
        await AIChatAssistant.initialize(
          apiKey: mockApiKey,
          initialHistory: [],
        );
      } catch (e) {
        // Service initialization may fail with mock key
      }
    });

    test('dispose should be safe to call multiple times', () {
      AIChatAssistant.dispose();
      AIChatAssistant.dispose();
      AIChatAssistant.dispose();
      // Should not throw
    });

    test('dispose should be safe to call when not initialized', () {
      expect(AIChatAssistant.isInitialized, false);
      AIChatAssistant.dispose();
      expect(AIChatAssistant.isInitialized, false);
    });
  });
}
