import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/auth_provider.dart';

class AppSidebar extends StatelessWidget {
  final String activePage;
  final void Function(String) onPageChange;
  final int activeJobCount;

  const AppSidebar({
    super.key,
    required this.activePage,
    required this.onPageChange,
    required this.activeJobCount,
  });

  @override
  Widget build(BuildContext context) {
    final t    = context.watch<ThemeProvider>().theme;
    final auth = context.watch<AuthProvider>();

    return Container(
      width: 240,
      color: t.sidebar,
      child: Column(
        children: [
          // ── Brand ──────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: t.accent.withOpacity(0.18)))),
            child: Row(children: [
              Container(
                width: 38, height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: t.bg,
                  border: Border.all(color: t.accent.withOpacity(0.5), width: 1.5),
                  boxShadow: [BoxShadow(color: t.accent.withOpacity(0.2), blurRadius: 10)],
                ),
                child: Icon(Icons.speed_rounded, color: t.accent, size: 18),
              ),
              const SizedBox(width: 10),
              RichText(text: TextSpan(children: [
                TextSpan(text: 'IKO', style: TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 15,
                    color: t.accent, letterSpacing: 1.5, fontFamily: 'monospace')),
                TextSpan(text: 'TRAK', style: TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 15,
                    color: t.accentRed, letterSpacing: 1.5, fontFamily: 'monospace')),
              ])),
            ]),
          ),

          // ── Nav ────────────────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('OVERVIEW', t),
                  _item(context, 'dashboard', Icons.dashboard_rounded, 'Dashboard', t),
                  _label('TIRE SERVICES', t),
                  _item(context, 'new-job', Icons.add_circle_rounded, 'New Tire Service', t),
                  _item(context, 'job-management', Icons.list_alt_rounded, 'Service Records', t),
                  _item(context, 'nearby-shops', Icons.location_on_rounded, 'Nearby Shops', t),
                  _label('REPORTS', t),
                  _item(context, 'active', Icons.pending_actions_rounded, 'Active Services', t,
                      badge: activeJobCount),
                  _item(context, 'completed', Icons.check_circle_rounded, 'Completed', t),
                  _label('SYSTEM', t),
                  _item(context, 'notifications', Icons.notifications_rounded, 'Notifications', t,
                      badge: activeJobCount),
                  _item(context, 'settings', Icons.settings_rounded, 'Settings', t),
                ],
              ),
            ),
          ),

          // ── User footer ────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                border: Border(top: BorderSide(color: t.accent.withOpacity(0.12)))),
            child: Row(children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: t.accent.withOpacity(0.2),
                child: Text(
                  auth.username.isNotEmpty ? auth.username[0].toUpperCase() : 'A',
                  style: TextStyle(color: t.accent, fontWeight: FontWeight.w800, fontSize: 14),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(auth.username,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: t.text),
                      overflow: TextOverflow.ellipsis),
                  Text(auth.role,
                      style: TextStyle(fontSize: 10, color: t.textMuted)),
                ],
              )),
              Container(
                width: 8, height: 8,
                decoration: BoxDecoration(
                  color: const Color(0xFF4ADE80),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: const Color(0xFF4ADE80).withOpacity(0.6), blurRadius: 5)],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _label(String text, dynamic t) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
    child: Text(text, style: TextStyle(
        fontSize: 9, fontWeight: FontWeight.w700,
        color: (t.textMuted as Color).withOpacity(0.6), letterSpacing: 1.8)),
  );

  Widget _item(BuildContext ctx, String page, IconData icon, String label, dynamic t,
      {int badge = 0}) {
    final active = activePage == page;
    return _SidebarItem(
      page: page,
      icon: icon,
      label: label,
      t: t,
      active: active,
      badge: badge,
      onTap: () => onPageChange(page),
    );
  }
}

// Hover-aware sidebar item
class _SidebarItem extends StatefulWidget {
  final String page;
  final IconData icon;
  final String label;
  final dynamic t;
  final bool active;
  final int badge;
  final VoidCallback onTap;
  const _SidebarItem({
    required this.page, required this.icon, required this.label,
    required this.t, required this.active, required this.badge,
    required this.onTap,
  });
  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final isHoverActive = _hovered && !widget.active;
    // Hover → dark red tint
    final bgColor = widget.active
        ? (t.accent as Color).withOpacity(0.14)
        : isHoverActive
        ? (t.accentRed as Color).withOpacity(0.1)
        : Colors.transparent;
    final borderColor = widget.active
        ? (t.accent as Color).withOpacity(0.35)
        : isHoverActive
        ? (t.accentRed as Color).withOpacity(0.3)
        : Colors.transparent;
    final iconColor = widget.active
        ? t.accent as Color
        : isHoverActive
        ? t.accentRed as Color
        : t.navText as Color;
    final textColor = widget.active
        ? t.accent as Color
        : isHoverActive
        ? t.accentRed as Color
        : t.navText as Color;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor),
          ),
          child: Row(children: [
            Icon(widget.icon, size: 17, color: iconColor),
            const SizedBox(width: 10),
            Expanded(child: Text(widget.label,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: widget.active ? FontWeight.w700 : FontWeight.w400,
                    color: textColor))),
            if (widget.badge > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                    color: t.accentRed as Color,
                    borderRadius: BorderRadius.circular(20)),
                child: Text('${widget.badge}',
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
              ),
          ]),
        ),
      ),
    );
  }
}