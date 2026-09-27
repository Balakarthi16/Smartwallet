import 'package:flutter/material.dart';

/// Material 3 standard breakpoints for adaptive layouts.
/// 
/// These breakpoints follow the flutter-adaptive-ui skill guidelines:
/// - Compact: width < 600 (phones in portrait)
/// - Medium: 600 <= width < 840 (tablets, foldables, phones in landscape)
/// - Expanded: width >= 840 (desktops, large tablets, web)
class Breakpoints {
  Breakpoints._();

  /// Compact breakpoint upper bound (exclusive).
  static const double compact = 600;

  /// Medium breakpoint upper bound (exclusive).
  static const double medium = 840;

  /// Maximum content width for forms and single-column content.
  static const double maxFormWidth = 520;

  /// Maximum content width for dashboard-style content.
  static const double maxContentWidth = 900;

  /// Maximum content width for multi-column layouts.
  static const double maxWideContentWidth = 1200;
}

/// Represents the current window size class.
/// 
/// Usage:
/// ```dart
/// final windowClass = WindowClass.of(context);
/// if (windowClass == WindowClass.compact) { ... }
/// ```
enum WindowClass {
  /// Phone portrait: width < 600dp
  compact,

  /// Tablet / foldable / phone landscape: 600dp <= width < 840dp
  medium,

  /// Desktop / large tablet / web: width >= 840dp
  expanded;

  /// Determines the current [WindowClass] from the build context.
  /// Uses [MediaQuery.sizeOf] to avoid unnecessary rebuilds.
  static WindowClass of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < Breakpoints.compact) return WindowClass.compact;
    if (width < Breakpoints.medium) return WindowClass.medium;
    return WindowClass.expanded;
  }

  /// Whether this is a compact (phone) layout.
  bool get isCompact => this == WindowClass.compact;

  /// Whether this is a medium (tablet) layout.
  bool get isMedium => this == WindowClass.medium;

  /// Whether this is an expanded (desktop) layout.
  bool get isExpanded => this == WindowClass.expanded;

  /// Whether this is at least medium width (medium or expanded).
  bool get isAtLeastMedium => this == WindowClass.medium || this == WindowClass.expanded;
}

