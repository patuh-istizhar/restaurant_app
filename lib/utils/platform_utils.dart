import 'package:flutter/foundation.dart' show kIsWeb;

/// Small wrapper around platform checks to centralize usage and
/// make intent clearer across the codebase.
class PlatformUtils {
  /// True when running on the web platform.
  static bool get isWeb => kIsWeb;
}
