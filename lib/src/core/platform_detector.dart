import 'dart:developer' as developer;
import 'dart:io';

import '../services/ai_service.dart';
import '../services/gemini_api_service.dart';
import '../services/gemini_nano_service.dart';
import '../utils/exceptions.dart';

/// Detects the current platform and selects the appropriate AI service.
///
/// This class handles the automatic selection of the optimal AI service
/// based on platform capabilities:
/// - iOS: Always uses Gemini API (cloud)
/// - Android 14+: Attempts Gemini Nano (on-device), falls back to API
/// - Android <14: Uses Gemini API (cloud)
///
/// The selection logic ensures optimal performance and privacy while
/// maintaining compatibility across all supported platforms.
class PlatformDetector {
  /// Selects and initializes the appropriate AI service for the current platform.
  ///
  /// The selection logic:
  /// 1. iOS devices → Gemini API Service
  /// 2. Android 14+ with Nano available → Gemini Nano Service
  /// 3. Android 14+ without Nano → Gemini API Service (fallback)
  /// 4. Android <14 → Gemini API Service
  ///
  /// The [apiKey] is required for Gemini API Service initialization.
  /// It's not used for Gemini Nano but must be provided as a fallback.
  ///
  /// Logs the selected service for debugging purposes.
  ///
  /// Throws [AssistantInitializationException] if service initialization fails.
  ///
  /// Example:
  /// ```dart
  /// final service = await PlatformDetector.selectService('your-api-key');
  /// // Service is initialized and ready to use
  /// ```
  static Future<AIService> selectService(String apiKey) async {
    // Validate API key
    if (apiKey.isEmpty) {
      throw AssistantInitializationException.invalidApiKey(
        'API key cannot be empty',
      );
    }

    // iOS always uses Gemini API
    if (Platform.isIOS) {
      _log('Platform: iOS - Selecting Gemini API Service');
      final service = GeminiAPIService(apiKey);
      await service.initialize();
      return service;
    }

    // Android platform detection
    if (Platform.isAndroid) {
      final androidVersion = await getAndroidVersion();
      _log('Platform: Android $androidVersion');

      // Android 14+ may support Gemini Nano
      if (androidVersion >= 14) {
        _log('Android version >= 14 - Checking Gemini Nano availability');
        
        // Check if Gemini Nano is available
        final isNanoAvailable = await isGeminiNanoAvailable();
        
        if (isNanoAvailable) {
          _log('Gemini Nano is available - Attempting to use Gemini Nano Service');
          
          try {
            final service = GeminiNanoService();
            await service.initialize();
            _log('Successfully initialized Gemini Nano Service');
            return service;
          } catch (e) {
            // Gemini Nano initialization failed, fall back to API
            _log('Gemini Nano initialization failed: $e');
            _log('Falling back to Gemini API Service');
          }
        } else {
          _log('Gemini Nano is not available - Using Gemini API Service');
        }
      } else {
        _log('Android version < 14 - Using Gemini API Service');
      }

      // Fallback to Gemini API for Android
      final service = GeminiAPIService(apiKey);
      await service.initialize();
      _log('Successfully initialized Gemini API Service');
      return service;
    }

    // Unsupported platform - default to Gemini API
    _log('Unsupported platform: ${Platform.operatingSystem} - Defaulting to Gemini API Service');
    final service = GeminiAPIService(apiKey);
    await service.initialize();
    return service;
  }

  /// Gets the Android version number.
  ///
  /// Returns the Android API level (e.g., 14 for Android 14, 13 for Android 13).
  /// Returns 0 if not on Android or if version cannot be determined.
  ///
  /// This is used to determine if Gemini Nano is potentially available
  /// (requires Android 14+, API level 34+).
  ///
  /// Example:
  /// ```dart
  /// final version = await PlatformDetector.getAndroidVersion();
  /// if (version >= 14) {
  ///   // Android 14 or higher
  /// }
  /// ```
  static Future<int> getAndroidVersion() async {
    if (!Platform.isAndroid) {
      return 0;
    }

    try {
      // Parse Android version from Platform.operatingSystemVersion
      // Format is typically: "Linux 5.10.x #1 SMP PREEMPT ... Android 14"
      final versionString = Platform.operatingSystemVersion;
      
      // Look for "Android X" pattern
      final androidMatch = RegExp(r'Android (\d+)').firstMatch(versionString);
      if (androidMatch != null) {
        return int.parse(androidMatch.group(1)!);
      }

      // If we can't parse the version, return 0 (unknown)
      _log('Could not parse Android version from: $versionString');
      return 0;
    } catch (e) {
      _log('Error getting Android version: $e');
      return 0;
    }
  }

  /// Checks if Gemini Nano is available on the current device.
  ///
  /// Returns true if:
  /// - The device is running Android 14 or higher
  /// - The Gemini Nano model is installed and available
  ///
  /// Returns false otherwise.
  ///
  /// This method delegates to [GeminiNanoService.isAvailable()] which
  /// performs the actual availability check.
  ///
  /// Example:
  /// ```dart
  /// if (await PlatformDetector.isGeminiNanoAvailable()) {
  ///   // Can use Gemini Nano
  /// } else {
  ///   // Must use Gemini API
  /// }
  /// ```
  static Future<bool> isGeminiNanoAvailable() async {
    try {
      return await GeminiNanoService.isAvailable();
    } catch (e) {
      _log('Error checking Gemini Nano availability: $e');
      return false;
    }
  }

  /// Logs a message for debugging purposes.
  ///
  /// Uses dart:developer log for proper logging without exposing sensitive data.
  static void _log(String message) {
    developer.log(
      message,
      name: 'ai_chat_assistant.PlatformDetector',
    );
  }
}
