import 'package:flutter/material.dart';

/// Defines the visual styling for AI suggestion widgets.
///
/// All properties are optional and will fall back to Material Design defaults
/// when not specified.
class SuggestionStyle {
  /// Background color of the suggestion widget
  final Color? backgroundColor;

  /// Text color for suggestion text
  final Color? textColor;

  /// Text style for suggestion text
  final TextStyle? textStyle;

  /// Padding around suggestion content
  final EdgeInsets? padding;

  /// Border radius for suggestion container
  final BorderRadius? borderRadius;

  /// Elevation (shadow depth) of suggestion widget
  final double? elevation;

  /// Border for suggestion container
  final Border? border;

  /// Creates a [SuggestionStyle] with optional customization properties.
  ///
  /// All parameters are optional. When not provided, the widget will use
  /// Material Design defaults that adapt to the app's theme.
  const SuggestionStyle({
    this.backgroundColor,
    this.textColor,
    this.textStyle,
    this.padding,
    this.borderRadius,
    this.elevation,
    this.border,
  });

  /// Creates a copy of this [SuggestionStyle] with the given fields replaced
  /// with new values.
  ///
  /// This is useful for creating variations of a base style:
  /// ```dart
  /// final baseStyle = SuggestionStyle(backgroundColor: Colors.blue);
  /// final highlightStyle = baseStyle.copyWith(elevation: 4.0);
  /// ```
  SuggestionStyle copyWith({
    Color? backgroundColor,
    Color? textColor,
    TextStyle? textStyle,
    EdgeInsets? padding,
    BorderRadius? borderRadius,
    double? elevation,
    Border? border,
  }) {
    return SuggestionStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      textColor: textColor ?? this.textColor,
      textStyle: textStyle ?? this.textStyle,
      padding: padding ?? this.padding,
      borderRadius: borderRadius ?? this.borderRadius,
      elevation: elevation ?? this.elevation,
      border: border ?? this.border,
    );
  }

  /// Default style with Material Design values
  static const SuggestionStyle defaultStyle = SuggestionStyle(
    padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
    borderRadius: BorderRadius.all(Radius.circular(8.0)),
    elevation: 1.0,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is SuggestionStyle &&
        other.backgroundColor == backgroundColor &&
        other.textColor == textColor &&
        other.textStyle == textStyle &&
        other.padding == padding &&
        other.borderRadius == borderRadius &&
        other.elevation == elevation &&
        other.border == border;
  }

  @override
  int get hashCode {
    return backgroundColor.hashCode ^
        textColor.hashCode ^
        textStyle.hashCode ^
        padding.hashCode ^
        borderRadius.hashCode ^
        elevation.hashCode ^
        border.hashCode;
  }

  @override
  String toString() {
    return 'SuggestionStyle('
        'backgroundColor: $backgroundColor, '
        'textColor: $textColor, '
        'textStyle: $textStyle, '
        'padding: $padding, '
        'borderRadius: $borderRadius, '
        'elevation: $elevation, '
        'border: $border)';
  }
}
