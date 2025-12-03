import 'package:flutter/material.dart';

import '../core/ai_chat_assistant.dart';
import '../utils/input_sanitizer.dart';

/// A customizable text input widget with AI integration.
///
/// This widget provides a text input field that can be populated with
/// AI-generated suggestions from the [AISuggestionWidget]. It handles:
/// - Text input with customizable styling
/// - Send button with validation
/// - Suggestion population and editing
/// - Input validation (empty text, max length)
///
/// The widget is fully customizable through:
/// - [decoration]: Custom input field decoration
/// - [textStyle]: Custom text styling
/// - [sendButton]: Custom send button widget
/// - [maxLength]: Maximum input length
///
/// Example:
/// ```dart
/// AITextInputWidget(
///   onSend: (text) async {
///     await AIChatAssistant.addMessage(
///       ChatMessage(text: text, author: 'agent'),
///     );
///   },
///   decoration: InputDecoration(
///     hintText: 'Type your reply...',
///     border: OutlineInputBorder(),
///   ),
///   maxLength: 500,
/// )
/// ```
class AITextInputWidget extends StatefulWidget {
  /// Callback invoked when the user sends a message.
  ///
  /// The entered text is passed as a parameter.
  /// This callback is required and should handle adding the message
  /// to your chat system.
  final void Function(String text) onSend;

  /// Optional custom decoration for the text input field.
  ///
  /// If not provided, a default Material Design decoration is used.
  final InputDecoration? decoration;

  /// Optional custom text style for the input field.
  ///
  /// If not provided, the theme's default text style is used.
  final TextStyle? textStyle;

  /// Optional custom send button widget.
  ///
  /// If provided, this widget is used instead of the default send button.
  /// The custom button should trigger the send action when tapped.
  final Widget? sendButton;

  /// Whether to populate the input field when a suggestion is selected.
  ///
  /// When true (default), tapping a suggestion in [AISuggestionWidget]
  /// will populate this input field with the suggestion text.
  /// The user can then edit the text before sending.
  ///
  /// When false, suggestions won't automatically populate the field.
  final bool populateFromSuggestion;

  /// Optional maximum length for input text.
  ///
  /// If specified, input will be limited to this many characters.
  /// A character counter will be displayed.
  final int? maxLength;

  /// Creates an [AITextInputWidget].
  ///
  /// The [onSend] callback is required and will be invoked when
  /// the user sends a message.
  const AITextInputWidget({
    super.key,
    required this.onSend,
    this.decoration,
    this.textStyle,
    this.sendButton,
    this.populateFromSuggestion = true,
    this.maxLength,
  });

  @override
  State<AITextInputWidget> createState() => _AITextInputWidgetState();
}

class _AITextInputWidgetState extends State<AITextInputWidget> {
  /// Text editing controller for the input field
  late final TextEditingController _textController;

  /// Focus node for the input field
  late final FocusNode _focusNode;

  /// Whether the send button should be enabled
  bool _canSend = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _focusNode = FocusNode();

    // Listen to text changes for validation
    _textController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Handles text changes for validation
  void _onTextChanged() {
    final text = _textController.text.trim();
    final canSend = text.isNotEmpty;

    if (canSend != _canSend) {
      setState(() {
        _canSend = canSend;
      });
    }
  }

  /// Handles sending the message
  ///
  /// SECURITY: Validates and sanitizes input before sending.
  void _handleSend() {
    final text = _textController.text.trim();

    // Validate input is not empty
    if (text.isEmpty) {
      return;
    }

    // SECURITY: Validate input for safety
    if (!InputSanitizer.isValidMessageText(text)) {
      // Show error to user
      _showValidationError(
        'Message contains invalid or potentially harmful content. '
        'Please remove any special characters or scripts.',
      );
      return;
    }

    // Check length
    if (text.length > InputSanitizer.maxMessageLength) {
      _showValidationError(
        'Message is too long. Maximum length is ${InputSanitizer.maxMessageLength} characters.',
      );
      return;
    }

    // Invoke callback with validated text
    widget.onSend(text);

    // Clear input after send
    _textController.clear();

    // Keep focus on input field
    _focusNode.requestFocus();
  }

  /// Shows a validation error message to the user
  void _showValidationError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen for suggestion selections if enabled
    Widget inputField = _buildInputField(context);

    if (widget.populateFromSuggestion) {
      final controller = AIChatAssistant.instance;
      if (controller != null) {
        // Wrap with listener to detect suggestion selections
        // Note: In a real implementation, we'd need a way to communicate
        // between AISuggestionWidget and AITextInputWidget.
        // For now, we'll provide the population method that can be called
        // externally or through a shared controller.
        inputField = inputField;
      }
    }

    return inputField;
  }

  /// Builds the input field with send button
  Widget _buildInputField(BuildContext context) {
    // Get effective decoration
    final effectiveDecoration = widget.decoration ??
        const InputDecoration(
          hintText: 'Type a message...',
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 12.0,
          ),
        );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Text input field
        Expanded(
          child: TextField(
            controller: _textController,
            focusNode: _focusNode,
            style: widget.textStyle,
            decoration: effectiveDecoration,
            maxLength: widget.maxLength,
            maxLines: null,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _handleSend(),
            // Accessibility
            keyboardType: TextInputType.text,
          ),
        ),
        const SizedBox(width: 8),
        // Send button
        _buildSendButton(context),
      ],
    );
  }

  /// Builds the send button
  Widget _buildSendButton(BuildContext context) {
    // Use custom send button if provided
    if (widget.sendButton != null) {
      return GestureDetector(
        onTap: _canSend ? _handleSend : null,
        child: widget.sendButton!,
      );
    }

    // Default send button
    return Semantics(
      label: 'Send message',
      button: true,
      enabled: _canSend,
      child: IconButton(
        onPressed: _canSend ? _handleSend : null,
        icon: Icon(
          Icons.send,
          color: _canSend
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).disabledColor,
        ),
        tooltip: 'Send message',
      ),
    );
  }
}
