import 'package:ai_chat_assistant/src/utils/input_sanitizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InputSanitizer', () {
    group('sanitizeMessageText', () {
      test('removes leading and trailing whitespace', () {
        expect(
          InputSanitizer.sanitizeMessageText('  Hello  '),
          equals('Hello'),
        );
      });

      test('removes null bytes', () {
        expect(
          InputSanitizer.sanitizeMessageText('Hello\u0000World'),
          equals('HelloWorld'),
        );
      });

      test('removes control characters', () {
        expect(
          InputSanitizer.sanitizeMessageText('Hello\x01\x02World'),
          equals('HelloWorld'),
        );
      });

      test('normalizes line breaks', () {
        expect(
          InputSanitizer.sanitizeMessageText('Hello\r\nWorld\rTest'),
          equals('Hello\nWorld\nTest'),
        );
      });

      test('limits consecutive newlines', () {
        expect(
          InputSanitizer.sanitizeMessageText('Hello\n\n\n\n\nWorld'),
          equals('Hello\n\n\nWorld'),
        );
      });

      test('throws on empty text', () {
        expect(
          () => InputSanitizer.sanitizeMessageText(''),
          throwsArgumentError,
        );
      });

      test('throws on whitespace-only text', () {
        expect(
          () => InputSanitizer.sanitizeMessageText('   '),
          throwsArgumentError,
        );
      });

      test('throws on text that becomes empty after sanitization', () {
        expect(
          () => InputSanitizer.sanitizeMessageText('\x00\x01\x02'),
          throwsArgumentError,
        );
      });

      test('throws on text exceeding max length', () {
        final longText = 'a' * (InputSanitizer.maxMessageLength + 1);
        expect(
          () => InputSanitizer.sanitizeMessageText(longText),
          throwsArgumentError,
        );
      });

      test('accepts valid text', () {
        expect(
          InputSanitizer.sanitizeMessageText('Hello, World!'),
          equals('Hello, World!'),
        );
      });
    });

    group('sanitizeAuthor', () {
      test('removes leading and trailing whitespace', () {
        expect(
          InputSanitizer.sanitizeAuthor('  user  '),
          equals('user'),
        );
      });

      test('removes control characters', () {
        expect(
          InputSanitizer.sanitizeAuthor('user\x01\x02'),
          equals('user'),
        );
      });

      test('throws on empty author', () {
        expect(
          () => InputSanitizer.sanitizeAuthor(''),
          throwsArgumentError,
        );
      });

      test('throws on whitespace-only author', () {
        expect(
          () => InputSanitizer.sanitizeAuthor('   '),
          throwsArgumentError,
        );
      });

      test('throws on author exceeding max length', () {
        final longAuthor = 'a' * (InputSanitizer.maxAuthorLength + 1);
        expect(
          () => InputSanitizer.sanitizeAuthor(longAuthor),
          throwsArgumentError,
        );
      });

      test('accepts valid author', () {
        expect(
          InputSanitizer.sanitizeAuthor('user123'),
          equals('user123'),
        );
      });
    });

    group('containsSqlInjectionPatterns', () {
      test('detects SQL injection patterns', () {
        expect(
          InputSanitizer.containsSqlInjectionPatterns("'; DROP TABLE users--"),
          isTrue,
        );
        expect(
          InputSanitizer.containsSqlInjectionPatterns("' OR '1'='1"),
          isTrue,
        );
        expect(
          InputSanitizer.containsSqlInjectionPatterns("admin'--"),
          isTrue,
        );
      });

      test('returns false for safe text', () {
        expect(
          InputSanitizer.containsSqlInjectionPatterns('Hello, World!'),
          isFalse,
        );
      });
    });

    group('containsScriptInjectionPatterns', () {
      test('detects script injection patterns', () {
        expect(
          InputSanitizer.containsScriptInjectionPatterns(
              '<script>alert("XSS")</script>'),
          isTrue,
        );
        expect(
          InputSanitizer.containsScriptInjectionPatterns('javascript:alert(1)'),
          isTrue,
        );
        expect(
          InputSanitizer.containsScriptInjectionPatterns(
              '<iframe src="evil.com"></iframe>'),
          isTrue,
        );
      });

      test('returns false for safe text', () {
        expect(
          InputSanitizer.containsScriptInjectionPatterns('Hello, World!'),
          isFalse,
        );
      });
    });

    group('isValidMessageText', () {
      test('returns false for empty text', () {
        expect(InputSanitizer.isValidMessageText(''), isFalse);
        expect(InputSanitizer.isValidMessageText('   '), isFalse);
      });

      test('returns false for text exceeding max length', () {
        final longText = 'a' * (InputSanitizer.maxMessageLength + 1);
        expect(InputSanitizer.isValidMessageText(longText), isFalse);
      });

      test('returns false for text with SQL injection patterns', () {
        expect(
          InputSanitizer.isValidMessageText("'; DROP TABLE users--"),
          isFalse,
        );
      });

      test('returns false for text with script injection patterns', () {
        expect(
          InputSanitizer.isValidMessageText('<script>alert("XSS")</script>'),
          isFalse,
        );
      });

      test('returns true for valid text', () {
        expect(InputSanitizer.isValidMessageText('Hello, World!'), isTrue);
      });
    });

    group('isValidAuthor', () {
      test('returns false for empty author', () {
        expect(InputSanitizer.isValidAuthor(''), isFalse);
        expect(InputSanitizer.isValidAuthor('   '), isFalse);
      });

      test('returns false for author exceeding max length', () {
        final longAuthor = 'a' * (InputSanitizer.maxAuthorLength + 1);
        expect(InputSanitizer.isValidAuthor(longAuthor), isFalse);
      });

      test('returns false for author with invalid characters', () {
        expect(InputSanitizer.isValidAuthor('user@domain'), isFalse);
        expect(InputSanitizer.isValidAuthor('user<script>'), isFalse);
        expect(InputSanitizer.isValidAuthor('user;drop'), isFalse);
      });

      test('returns true for valid author', () {
        expect(InputSanitizer.isValidAuthor('user123'), isTrue);
        expect(InputSanitizer.isValidAuthor('user_name'), isTrue);
        expect(InputSanitizer.isValidAuthor('user-name'), isTrue);
        expect(InputSanitizer.isValidAuthor('User Name'), isTrue);
      });
    });
  });
}
