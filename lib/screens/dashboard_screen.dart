import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/jobs_provider.dart';
import '../widgets/sidebar.dart';
import '../widgets/notification_bell.dart';
import 'pages/dashboard_home.dart';
import 'pages/new_job_page.dart';
import 'pages/job_management_page.dart';
import 'pages/active_jobs_page.dart';
import 'pages/completed_jobs_page.dart';
import 'pages/notifications_page.dart';
import 'pages/settings_page.dart';
import 'pages/nearby_shops_page.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _activePage = 'dashboard';
  bool _sidebarCollapsed = false;
  String _globalSearch = '';
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.read<AuthProvider>().isLoggedIn) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    });
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  Widget _renderPage() {
    switch (_activePage) {
      case 'dashboard':      return const DashboardHome();
      case 'new-job':        return const NewJobPage();
      case 'job-management': return JobManagementPage(
          initialSearch: _globalSearch,
          onSearchClear: () => setState(() => _globalSearch = ''));
      case 'active':         return const ActiveJobsPage();
      case 'completed':      return const CompletedJobsPage();
      case 'notifications':  return const NotificationsPage();
      case 'settings':       return const SettingsPage();
      case 'nearby-shops':   return const NearbyShopsPage();
      default:               return const DashboardHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<ThemeProvider>().theme;
    final jp = context.watch<JobsProvider>();
    final activeCount = jp.pending.length + jp.inProgress.length;

    return Scaffold(
      backgroundColor: t.bg,
      body: Row(
        children: [
          // Sidebar
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: _sidebarCollapsed ? 0 : 240,
            child: _sidebarCollapsed
                ? const SizedBox.shrink()
                : AppSidebar(
              activePage: _activePage,
              onPageChange: (p) => setState(() => _activePage = p),
              activeJobCount: activeCount,
            ),
          ),

          // Main
          Expanded(
            child: Column(
              children: [
                // ── Topbar ──────────────────────────────────────────────
                Container(
                  height: 58,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: t.topbar,
                    border: Border(bottom: BorderSide(color: t.cardBorder)),
                  ),
                  child: Row(children: [
                    // Toggle sidebar
                    IconButton(
                      icon: Icon(Icons.menu_rounded, color: t.navText, size: 20),
                      onPressed: () => setState(() => _sidebarCollapsed = !_sidebarCollapsed),
                    ),
                    const SizedBox(width: 6),

                    // Search bar
                    Expanded(
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          color: t.bg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: t.cardBorder),
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          style: TextStyle(fontSize: 13, color: t.text),
                          decoration: InputDecoration(
                            hintText: 'Search jobs, plates, customers...',
                            hintStyle: TextStyle(color: t.textMuted, fontSize: 13),
                            prefixIcon: Icon(Icons.search_rounded, size: 16, color: t.textMuted),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 9),
                          ),
                          onSubmitted: (v) => setState(() {
                            _globalSearch = v;
                            _activePage = 'job-management';
                          }),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Active badge
                    if (activeCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: t.accentRed.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: t.accentRed.withValues(alpha: 0.35)),
                        ),
                        child: Row(children: [
                          Container(width: 6, height: 6,
                              decoration: BoxDecoration(color: t.accentRed, shape: BoxShape.circle)),
                          const SizedBox(width: 6),
                          Text('$activeCount active',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: t.accentRed)),
                        ]),
                      ),
                    const SizedBox(width: 8),

                    NotificationBell(count: jp.pending.length),
                    const SizedBox(width: 4),

                    // Logout button
                    _LogoutButton(t: t, onTap: () {
                      context.read<AuthProvider>().logout().then((_) {
                        if (mounted) Navigator.pushReplacementNamed(context, '/login');
                      });
                    }),
                  ]),
                ),

                // ── Page content ────────────────────────────────────────
                Expanded(child: _renderPage()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoutButton extends StatefulWidget {
  final dynamic t;
  final VoidCallback onTap;
  const _LogoutButton({required this.t, required this.onTap});
  @override
  State<_LogoutButton> createState() => _LogoutButtonState();
}

class _LogoutButtonState extends State<_LogoutButton> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final hoverColor = t.accentRed as Color;
    final fgColor = _hovered ? hoverColor : t.textMuted as Color;
    final borderColor = _hovered ? hoverColor.withValues(alpha: 0.5) : (t.cardBorder as Color);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: _hovered ? hoverColor.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor),
          ),
          child: Row(children: [
            Icon(Icons.logout_rounded, size: 14, color: fgColor),
            const SizedBox(width: 6),
            Text('Logout',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fgColor)),
          ]),
        ),
      ),
    );
  }
}