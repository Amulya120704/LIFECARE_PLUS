import 'package:flutter/material.dart';

extension ColorExtensions on Color {
  /// Compatibility replacement for the deprecated `withOpacity` API.
  /// Uses `withAlpha` internally to avoid deprecation warnings.
  Color withOpacityCompat(double opacity) => withAlpha((opacity * 255).round());
}
