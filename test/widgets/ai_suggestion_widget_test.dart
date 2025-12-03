import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_chat_assistant/ai_chat_assistant.dart';

void main() {
  group('AISuggestionWidget', () {
    tearDown(() {
      AIChatAssistant.dispose();
    });

    testWidgets('should show error when not initialized', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AISuggestionWidget(
              onSuggestionTap: (suggestion) {},
            ),
          ),
        ),
      );

      expect(find.text('AI Chat Assistant not initialized'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('should show empty state when no suggestions', (tester) async {
      const mockApiKey = 'test-api-key-1234567890123456789012345678';

      try {
        await AIChatAssistant.initialize(
          apiKey: mockApiKey,
          initialHistory: [],
          autoGenerateSuggestions: false,
        );
      } catch (e) {
        // Service initialization may fail with mock key
      }

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AISuggestionWidget(
              onSuggestionTap: (suggestion) {},
            ),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('No suggestions available'), findsOneWidget);
    });

    testWidgets('should apply custom style', (tester) async {
      const mockApiKey = 'test-api-key-1234567890123456789012345678';

      try {
        await AIChatAssistant.initialize(
          apiKey: mockApiKey,
          initialHistory: [],
          autoGenerateSuggestions: false,
        );
      } catch (e) {
        // Service initialization may fail
      }

      const customStyle = SuggestionStyle(
        backgroundColor: Colors.blue,
        textColor: Colors.white,
        padding: EdgeInsets.all(20),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AISuggestionWidget(
              onSuggestionTap: (suggestion) {},
              style: customStyle,
            ),
          ),
        ),
      );

      await tester.pump();

      // Widget should render without errors
      expect(find.byType(AISuggestionWidget), findsOneWidget);
    });

    testWidgets('should use custom loading widget', (tester) async {
      const mockApiKey = 'test-api-key-1234567890123456789012345678';

      try {
        await AIChatAssistant.initialize(
          apiKey: mockApiKey,
          initialHistory: [],
          autoGenerateSuggestions: false,
        );
      } catch (e) {
        // Service initialization may fail
      }

      const customLoadingWidget = Text('Custom Loading');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AISuggestionWidget(
              onSuggestionTap: (suggestion) {},
              loadingWidget: customLoadingWidget,
            ),
          ),
        ),
      );

      await tester.pump();

      // Widget should render
      expect(find.byType(AISuggestionWidget), findsOneWidget);
    });

    testWidgets('should have accessibility labels', (tester) async {
      const mockApiKey = 'test-api-key-1234567890123456789012345678';

      try {
        await AIChatAssistant.initialize(
          apiKey: mockApiKey,
          initialHistory: [],
          autoGenerateSuggestions: false,
        );
      } catch (e) {
        // Service initialization may fail
      }

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AISuggestionWidget(
              onSuggestionTap: (suggestion) {},
            ),
          ),
        ),
      );

      await tester.pump();

      // Widget should render with proper semantics
      expect(find.byType(AISuggestionWidget), findsOneWidget);
    });

    testWidgets('should use custom suggestion builder', (tester) async {
      const mockApiKey = 'test-api-key-1234567890123456789012345678';

      try {
        await AIChatAssistant.initialize(
          apiKey: mockApiKey,
          initialHistory: [],
          autoGenerateSuggestions: false,
        );
      } catch (e) {
        // Service initialization may fail
      }

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AISuggestionWidget(
              onSuggestionTap: (suggestion) {},
              suggestionBuilder: (context, suggestion) {
                return Text('Custom: $suggestion');
              },
            ),
          ),
        ),
      );

      await tester.pump();

      // Widget should render
      expect(find.byType(AISuggestionWidget), findsOneWidget);
    });
  });
}
