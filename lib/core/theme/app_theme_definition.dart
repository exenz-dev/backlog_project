import 'package:material_ui/material_ui.dart';

abstract final class AppThemeIds {
  static const String light = 'light';
  static const String dark = 'dark';
}

@immutable
class AppThemeDefinition {
  const AppThemeDefinition({
    required this.id,
    required this.brightness,
    required this.builder,
  });

  final String id;
  final Brightness brightness;
  final ThemeData Function() builder;

  ThemeData buildTheme() => builder();
}
