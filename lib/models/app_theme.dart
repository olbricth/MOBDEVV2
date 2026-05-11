import 'package:flutter/material.dart';

// ── AppTheme model ────────────────────────────────────────────────────────────
class AppTheme {
  final String name;
  final String desc;
  final List<Color> swatches;

  // Backgrounds
  final Color bg;          // page background
  final Color sidebar;     // sidebar background
  final Color topbar;      // topbar background
  final Color card;        // card / container background

  // Borders
  final Color cardBorder;

  // Text
  final Color text;        // primary text  ← MUST be light on dark bg
  final Color textMuted;   // secondary text

  // Nav
  final Color navText;

  // Accents
  final Color accent;      // primary accent (buttons, highlights)
  final Color accentRed;   // secondary accent (badges, urgency)

  const AppTheme({
    required this.name,
    required this.desc,
    required this.swatches,
    required this.bg,
    required this.sidebar,
    required this.topbar,
    required this.card,
    required this.cardBorder,
    required this.text,
    required this.textMuted,
    required this.navText,
    required this.accent,
    required this.accentRed,
  });
}

// Backwards-compatible alias — theme_provider.dart uses AppThemeData
typedef AppThemeData = AppTheme;

// ── Theme definitions ─────────────────────────────────────────────────────────

const Map<String, AppTheme> appThemes = {

  // ── 1. Naval Command (default) ────────────────────────────────────────────
  'naval': AppTheme(
    name: 'Naval Command',
    desc: 'Deep navy professional',
    swatches: [Color(0xFF0F1E36), Color(0xFF1B3A6B), Color(0xFF3B8BE0)],

    bg:         Color(0xFFFFFFFF),
    sidebar:    Color(0xFF4F5968),   // navy sidebar
    topbar:     Color(0xFF4F5968),   // matches sidebar
    card:       Color(0xFF4F5968),   // card containers — dark blue

    cardBorder: Color(0xFF1E3A5F),   // subtle blue border

    text:       Color(0xFF002639),   // near-white, clearly legible
    textMuted:  Color(0xFF002639),   // muted steel blue
    navText:    Color(0xFFB8D4F0),   // nav item text

    accent:     Color(0xFF3B8BE0),   // sky blue accent
    accentRed:  Color(0xFFB91C2A),   // dark crimson red for urgency
  ),

  // ── 2. Midnight Steel ─────────────────────────────────────────────────────
  'midnight': AppTheme(
    name: 'Midnight Steel',
    desc: 'Cool blue-gray slate',
    swatches: [Color(0xFF0E1B2E), Color(0xFF1A2E4A), Color(0xFF4A9EE8)],

    bg:         Color(0xFFFFFFFF),
    sidebar:    Color(0xFF4F5968),
    topbar:     Color(0xFF4F5968),
    card:       Color(0xFF4F5968),

    cardBorder: Color(0xFF1F3451),

    text:       Color(0xFF002639),
    textMuted:  Color(0xFF002639),
    navText:    Color(0xFFAACCEE),

    accent:     Color(0xFF4A9EE8),
    accentRed:  Color(0xFFC0202E),
  ),

  // ── 3. Abyssal Dark ───────────────────────────────────────────────────────
  'abyssal': AppTheme(
    name: 'Abyssal Dark',
    desc: 'Near-black with teal',
    swatches: [Color(0xFF080E1A), Color(0xFF0D1B30), Color(0xFF0EA5B0)],

    bg:         Color(0xFFFFFFFF),
    sidebar:    Color(0xFF4F5968),
    topbar:     Color(0xFF4F5968),
    card:       Color(0xFF4F5968),

    cardBorder: Color(0xFF142640),

    text:      Color(0xFF002639),
    textMuted:  Color(0xFF002639),
    navText:    Color(0xFF88BAD8),

    accent:     Color(0xFF0EA5B0),
    accentRed:  Color(0xFFA81827),
  ),

  // ── Legacy key — kept so old SharedPreferences value doesn't cause null crash
  'ikotrak': AppTheme(
    name: 'Naval Command',
    desc: 'Deep navy professional',
    swatches: [Color(0xFF0F1E36), Color(0xFF1B3A6B), Color(0xFF3B8BE0)],
    bg:         Color(0xFFFFFFFF),
    sidebar:    Color(0xFF4F5968),
    topbar:     Color(0xFF4F5968),
    card:       Color(0xFF4F5968),
    cardBorder: Color(0xFF1E3A5F),
    text:       Color(0xFF002639),
    textMuted:  Color(0xFF002639),
    navText:    Color(0xFFB8D4F0),
    accent:     Color(0xFF3B8BE0),
    accentRed:  Color(0xFFB91C2A),
  ),
};