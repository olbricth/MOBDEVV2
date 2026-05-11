import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  String _themeKey = 'naval';

  ThemeProvider() { _load(); }

  String get themeKey => _themeKey;

  // ── Null-safe fallback: never crashes regardless of stored key ────────────
  AppThemeData get theme {
    if (appThemes.containsKey(_themeKey)) return appThemes[_themeKey]!;
    // Stored key no longer valid — reset to default
    _themeKey = 'naval';
    return appThemes['naval']!;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('vulcatrack_theme') ?? 'naval';
    // Migrate old 'ikotrak' key to 'naval'
    _themeKey = appThemes.containsKey(stored) ? stored : 'naval';
    notifyListeners();
  }

  Future<void> setTheme(String key) async {
    if (!appThemes.containsKey(key)) return;
    _themeKey = key;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('vulcatrack_theme', key);
  }

  ThemeData get materialTheme {
    final t = theme;
    final isDark = t.bg.computeLuminance() < 0.2;

    final redOverlay = WidgetStateProperty.resolveWith<Color?>((states) {
      if (states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.pressed)) {
        return t.accentRed.withValues(alpha: 0.18);
      }
      return null;
    });

    final redForeground = WidgetStateProperty.resolveWith<Color?>((states) {
      if (states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.pressed)) {
        return t.accentRed;
      }
      return null;
    });

    final redBorder = WidgetStateProperty.resolveWith<BorderSide?>((states) {
      if (states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.pressed)) {
        return BorderSide(color: t.accentRed.withValues(alpha: 0.8));
      }
      return null;
    });

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: t.bg,
      colorScheme: isDark
          ? ColorScheme.dark(
          primary: t.accent,
          surface: t.card,
          onSurface: t.text)
          : ColorScheme.light(
          primary: t.accent,
          surface: t.card,
          onSurface: t.text),
      cardColor: t.card,
      splashColor: t.accentRed.withValues(alpha: 0.14),
      highlightColor: t.accentRed.withValues(alpha: 0.08),
      hoverColor: t.accentRed.withValues(alpha: 0.10),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          overlayColor: redOverlay,
          foregroundColor: redForeground,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          overlayColor: redOverlay,
          foregroundColor: redForeground,
          side: redBorder,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          overlayColor: redOverlay,
          foregroundColor: redForeground,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(overlayColor: redOverlay),
      ),
    );
  }
}