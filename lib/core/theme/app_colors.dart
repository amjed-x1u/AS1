import 'package:material_ui/material_ui.dart';

/// Every color used in Student System lives here.
///
/// Screens never write a color like `Color(0xFF...)` themselves; they ask the
/// theme. Changing a color here changes it everywhere in the app.
abstract final class AppColors {
  // Backgrounds, from darkest to lightest.
  static const background = Color(0xFF0E1116);
  static const surface = Color(0xFF161B22);
  static const surfaceRaised = Color(0xFF1F2630);
  static const outline = Color(0xFF2E3744);

  // Text. Both pass the WCAG AA contrast ratio on [background].
  static const textPrimary = Color(0xFFE9EDF2);
  static const textSecondary = Color(0xFF9AA4B2);

  // One calm accent per pillar.
  static const study = Color(0xFF5B9BFF); // Academic: blue
  static const fitness = Color(0xFF3FCF8E); // Physical: green
  static const mind = Color(0xFFA78BFA); // Mental: violet
  static const discipline = Color(0xFFF5B544); // Personal: amber

  static const error = Color(0xFFFF6B6B);
}
