/// A lightweight, plug-and-play Flutter library for AI-powered chat assistance.
///
/// This library provides AI-generated reply suggestions with automatic platform
/// detection and intelligent service selection. It uses Gemini Nano (on-device)
/// for Android 14+ and Gemini API (cloud) for iOS and older Android devices.
library ai_chat_assistant;

// Core API
export 'src/core/ai_chat_assistant.dart';
export 'src/core/assistant_controller.dart';

// Widgets
export 'src/widgets/ai_suggestion_widget.dart';
export 'src/widgets/ai_text_input_widget.dart';

// Models
export 'src/models/chat_message.dart';
export 'src/models/suggestion_style.dart';
export 'src/models/assistant_config.dart';

// Exceptions
export 'src/utils/exceptions.dart';

// Utilities (for advanced use cases)
export 'src/utils/input_sanitizer.dart';
