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

  // ── 1. Naval Command (default) — dark navy ────────────────────────────────
  'naval': AppTheme(
    name: 'Naval Command',
    desc: 'Deep navy professional',
    swatches: [Color(0xFF0F1E36), Color(0xFF1B3A6B), Color(0xFF3B8BE0)],

    bg:         Color(0xFF0F1E36),   // deep navy page background
    sidebar:    Color(0xFF0A1628),   // darker navy sidebar
    topbar:     Color(0xFF0A1628),   // matches sidebar
    card:       Color(0xFF162844),   // slightly lighter navy card

    cardBorder: Color(0xFF1E3A5F),   // subtle blue border

    text:       Color(0xFFE8F0FA),   // near-white text
    textMuted:  Color(0xFF7A9CC0),   // muted steel blue
    navText:    Color(0xFFB8D4F0),   // nav item text

    accent:     Color(0xFF3B8BE0),   // sky blue accent
    accentRed:  Color(0xFFB91C2A),   // dark crimson red for urgency
  ),

  // ── 2. Midnight Steel — deep charcoal blue-gray ───────────────────────────
  'midnight': AppTheme(
    name: 'Midnight Steel',
    desc: 'Cool blue-gray slate',
    swatches: [Color(0xFF0E1B2E), Color(0xFF1A2E4A), Color(0xFF4A9EE8)],

    bg:         Color(0xFF111827),   // dark charcoal background
    sidebar:    Color(0xFF0D1117),   // near-black sidebar
    topbar:     Color(0xFF0D1117),   // matches sidebar
    card:       Color(0xFF1C2A3A),   // blue-gray card

    cardBorder: Color(0xFF1F3451),   // dark blue border

    text:       Color(0xFFE2EAF4),   // light text
    textMuted:  Color(0xFF6B8CAE),   // muted blue-gray
    navText:    Color(0xFFAACCEE),   // nav text

    accent:     Color(0xFF4A9EE8),   // bright blue accent
    accentRed:  Color(0xFFC0202E),   // red urgency
  ),

  // ── 3. Abyssal Dark — near-black with teal ────────────────────────────────
  'abyssal': AppTheme(
    name: 'Abyssal Dark',
    desc: 'Near-black with teal',
    swatches: [Color(0xFF080E1A), Color(0xFF0D1B30), Color(0xFF0EA5B0)],

    bg:         Color(0xFF080E1A),   // near-black background
    sidebar:    Color(0xFF050A12),   // deepest black sidebar
    topbar:     Color(0xFF050A12),   // matches sidebar
    card:       Color(0xFF0D1B2E),   // very dark blue card

    cardBorder: Color(0xFF142640),   // dark border

    text:       Color(0xFFD4EAF0),   // cool white text
    textMuted:  Color(0xFF4A7A8A),   // muted teal-gray
    navText:    Color(0xFF88BAD8),   // nav text

    accent:     Color(0xFF0EA5B0),   // teal accent
    accentRed:  Color(0xFFA81827),   // deep red urgency
  ),

  // ── Legacy key — kept so old SharedPreferences value doesn't cause null crash
  'ikotrak': AppTheme(
    name: 'Naval Command',
    desc: 'Deep navy professional',
    swatches: [Color(0xFF0F1E36), Color(0xFF1B3A6B), Color(0xFF3B8BE0)],
    bg:         Color(0xFF0F1E36),
    sidebar:    Color(0xFF0A1628),
    topbar:     Color(0xFF0A1628),
    card:       Color(0xFF162844),
    cardBorder: Color(0xFF1E3A5F),
    text:       Color(0xFFE8F0FA),
    textMuted:  Color(0xFF7A9CC0),
    navText:    Color(0xFFB8D4F0),
    accent:     Color(0xFF3B8BE0),
    accentRed:  Color(0xFFB91C2A),
  ),
};