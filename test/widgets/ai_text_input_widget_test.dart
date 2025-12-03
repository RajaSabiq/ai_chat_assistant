import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_chat_assistant/ai_chat_assistant.dart';

void main() {
  group('AITextInputWidget', () {
    testWidgets('should render with default decoration', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AITextInputWidget(
              onSend: (text) {
                // Callback for testing
              },
            ),
          ),
        ),
      );

      expect(find.byType(TextField), findsOneWidget);
      expect(find.byIcon(Icons.send), findsOneWidget);
    });

    testWidgets('should invoke callback on send', (tester) async {
      String? sentText;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AITextInputWidget(
              onSend: (text) {
                sentText = text;
              },
            ),
          ),
        ),
      );

      // Enter text
      await tester.enterText(find.byType(TextField), 'Hello world');
      await tester.pump();

      // Tap send button
      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      expect(sentText, 'Hello world');
    });

    testWidgets('should clear input after send', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AITextInputWidget(
              onSend: (text) {},
            ),
          ),
        ),
      );

      // Enter text
      await tester.enterText(find.byType(TextField), 'Test message');
      await tester.pump();

      // Tap send button
      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      // Input should be cleared
      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.controller?.text, '');
    });

    testWidgets('should prevent empty submissions', (tester) async {
      String? sentText;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AITextInputWidget(
              onSend: (text) {
                sentText = text;
              },
            ),
          ),
        ),
      );

      // Try to send empty text
      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      expect(sentText, isNull);
    });

    testWidgets('should prevent whitespace-only submissions', (tester) async {
      String? sentText;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AITextInputWidget(
              onSend: (text) {
                sentText = text;
              },
            ),
          ),
        ),
      );

      // Enter whitespace only
      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();

      // Try to send
      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      expect(sentText, isNull);
    });

    testWidgets('should apply custom decoration', (tester) async {
      const customDecoration = InputDecoration(
        hintText: 'Custom hint',
        border: OutlineInputBorder(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AITextInputWidget(
              onSend: (text) {},
              decoration: customDecoration,
            ),
          ),
        ),
      );

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.decoration?.hintText, 'Custom hint');
    });

    testWidgets('should apply custom text style', (tester) async {
      const customStyle = TextStyle(
        fontSize: 20,
        color: Colors.blue,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AITextInputWidget(
              onSend: (text) {},
              textStyle: customStyle,
            ),
          ),
        ),
      );

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.style, customStyle);
    });

    testWidgets('should enforce max length', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AITextInputWidget(
              onSend: (text) {},
              maxLength: 10,
            ),
          ),
        ),
      );

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.maxLength, 10);
    });

    testWidgets('should disable send button when empty', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AITextInputWidget(
              onSend: (text) {},
            ),
          ),
        ),
      );

      // Find the send button
      final sendButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(sendButton.onPressed, isNull);
    });

    testWidgets('should enable send button when text entered', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AITextInputWidget(
              onSend: (text) {},
            ),
          ),
        ),
      );

      // Enter text
      await tester.enterText(find.byType(TextField), 'Hello');
      await tester.pump();

      // Find the send button
      final sendButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(sendButton.onPressed, isNotNull);
    });

    testWidgets('should use custom send button', (tester) async {
      final customButton = Container(
        key: const Key('custom-send'),
        child: const Text('Send'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AITextInputWidget(
              onSend: (text) {},
              sendButton: customButton,
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('custom-send')), findsOneWidget);
    });

    testWidgets('should have accessibility labels', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AITextInputWidget(
              onSend: (text) {},
            ),
          ),
        ),
      );

      // Check for semantic labels
      expect(find.byType(IconButton), findsOneWidget);
      final iconButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(iconButton.tooltip, 'Send message');
    });

    testWidgets('should submit on enter key', (tester) async {
      String? sentText;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AITextInputWidget(
              onSend: (text) {
                sentText = text;
              },
            ),
          ),
        ),
      );

      // Enter text
      await tester.enterText(find.byType(TextField), 'Test message');
      await tester.pump();

      // Submit via text input action
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();

      expect(sentText, 'Test message');
    });
  });
}
