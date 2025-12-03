import 'package:flutter/material.dart';

import '../core/ai_chat_assistant.dart';
import '../core/assistant_controller.dart';
import '../models/suggestion_style.dart';

/// A widget that displays AI-generated reply suggestions.
///
/// This widget listens to the [AssistantController] state and displays
/// suggestions in a scrollable list. It handles loading states, errors,
/// and user interactions automatically.
///
/// The widget is fully customizable through:
/// - [style]: Visual styling (colors, padding, borders, etc.)
/// - [suggestionBuilder]: Custom widget builder for each suggestion
/// - [loadingWidget]: Custom loading indicator
/// - [errorWidget]: Custom error display
///
/// Example:
/// ```dart
/// AISuggestionWidget(
///   onSuggestionTap: (suggestion) {
///     print('Selected: $suggestion');
///     // Use the suggestion in your app
///   },
///   style: SuggestionStyle(
///     backgroundColor: Colors.blue.shade50,
///     textColor: Colors.blue.shade900,
///     borderRadius: BorderRadius.circular(12),
///   ),
///   maxSuggestions: 5,
/// )
/// ```
class AISuggestionWidget extends StatelessWidget {
  /// Callback invoked when a user taps a suggestion.
  ///
  /// The selected suggestion text is passed as a parameter.
  final void Function(String suggestion) onSuggestionTap;

  /// Optional custom styling for suggestions.
  ///
  /// If not provided, Material Design defaults will be used.
  final SuggestionStyle? style;

  /// Optional custom builder for suggestion items.
  ///
  /// If provided, this builder is used instead of the default suggestion card.
  /// The builder receives the [BuildContext] and suggestion text.
  ///
  /// Example:
  /// ```dart
  /// suggestionBuilder: (context, suggestion) {
  ///   return Card(
  ///     child: ListTile(
  ///       title: Text(suggestion),
  ///       trailing: Icon(Icons.arrow_forward),
  ///     ),
  ///   );
  /// }
  /// ```
  final Widget Function(BuildContext context, String suggestion)?
      suggestionBuilder;

  /// Optional custom loading widget.
  ///
  /// Displayed while suggestions are being generated.
  /// If not provided, a default [CircularProgressIndicator] is used.
  final Widget? loadingWidget;

  /// Optional custom error widget.
  ///
  /// Displayed when suggestion generation fails.
  /// If not provided, a default error message with retry button is shown.
  final Widget? errorWidget;

  /// Maximum number of suggestions to display.
  ///
  /// Defaults to 5. The AI service typically generates 2-5 suggestions.
  final int maxSuggestions;

  /// Creates an [AISuggestionWidget].
  ///
  /// The [onSuggestionTap] callback is required and will be invoked when
  /// a user taps on a suggestion.
  const AISuggestionWidget({
    super.key,
    required this.onSuggestionTap,
    this.style,
    this.suggestionBuilder,
    this.loadingWidget,
    this.errorWidget,
    this.maxSuggestions = 5,
  });

  @override
  Widget build(BuildContext context) {
    // Get the controller instance
    final controller = AIChatAssistant.instance;

    // If not initialized, show error
    if (controller == null) {
      return _buildError(
        context,
        'AI Chat Assistant not initialized',
        showRetry: false,
      );
    }

    // Listen to controller state changes
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        // Show loading state
        if (controller.isLoading) {
          return _buildLoading(context);
        }

        // Show error state
        if (controller.error != null) {
          return _buildError(
            context,
            controller.error!,
            showRetry: true,
          );
        }

        // Show suggestions
        final suggestions = controller.currentSuggestions;
        if (suggestions.isEmpty) {
          return _buildEmpty(context);
        }

        return _buildSuggestions(context, suggestions);
      },
    );
  }

  /// Builds the loading state widget.
  Widget _buildLoading(BuildContext context) {
    if (loadingWidget != null) {
      return loadingWidget!;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 12),
            Text(
              'Generating suggestions...',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the error state widget.
  Widget _buildError(BuildContext context, String error,
      {required bool showRetry}) {
    if (errorWidget != null) {
      return errorWidget!;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
              semanticLabel: 'Error',
            ),
            const SizedBox(height: 12),
            Text(
              error,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
            if (showRetry) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  final controller = AIChatAssistant.instance;
                  if (controller != null) {
                    await controller.generateSuggestions();
                  }
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Builds the empty state widget.
  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          'No suggestions available',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.6),
              ),
        ),
      ),
    );
  }

  /// Builds the suggestions list.
  Widget _buildSuggestions(BuildContext context, List<String> suggestions) {
    // Limit to maxSuggestions
    final displaySuggestions = suggestions.take(maxSuggestions).toList();

    return ListView.separated(
      padding: const EdgeInsets.all(8.0),
      itemCount: displaySuggestions.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final suggestion = displaySuggestions[index];

        // Use custom builder if provided
        if (suggestionBuilder != null) {
          return Semantics(
            button: true,
            label: 'Suggestion: $suggestion',
            child: InkWell(
              onTap: () => onSuggestionTap(suggestion),
              child: suggestionBuilder!(context, suggestion),
            ),
          );
        }

        // Use default suggestion card
        return _buildSuggestionCard(context, suggestion);
      },
    );
  }

  /// Builds a default suggestion card.
  Widget _buildSuggestionCard(BuildContext context, String suggestion) {
    // Get style values with defaults
    final effectiveStyle = style ?? SuggestionStyle.defaultStyle;
    final backgroundColor = effectiveStyle.backgroundColor ??
        Theme.of(context).colorScheme.surfaceContainerHighest;
    final textColor = effectiveStyle.textColor ??
        Theme.of(context).colorScheme.onSurfaceVariant;
    final padding = effectiveStyle.padding ??
        const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0);
    final borderRadius = effectiveStyle.borderRadius ??
        const BorderRadius.all(Radius.circular(8.0));
    final elevation = effectiveStyle.elevation ?? 1.0;

    return Semantics(
      button: true,
      label: 'Suggestion: $suggestion',
      child: Material(
        color: backgroundColor,
        elevation: elevation,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: () => onSuggestionTap(suggestion),
          borderRadius: borderRadius,
          child: Container(
            padding: padding,
            decoration: effectiveStyle.border != null
                ? BoxDecoration(
                    border: effectiveStyle.border,
                    borderRadius: borderRadius,
                  )
                : null,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    suggestion,
                    style: effectiveStyle.textStyle ??
                        Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: textColor,
                            ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward,
                  size: 16,
                  color: textColor.withValues(alpha: 0.6),
                  semanticLabel: 'Use suggestion',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
