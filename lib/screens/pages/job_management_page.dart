import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/jobs_provider.dart';
import '../../models/job.dart';

const _tabs = [
  {'key': 'pending',    'label': 'Pending'},
  {'key': 'inprogress', 'label': 'In Progress'},
  {'key': 'solved',     'label': 'Solved'},
  {'key': 'cancelled',  'label': 'Cancelled'},
];

class JobManagementPage extends StatefulWidget {
  final String initialSearch;
  final VoidCallback? onSearchClear;
  const JobManagementPage({super.key, this.initialSearch = '', this.onSearchClear});
  @override
  State<JobManagementPage> createState() => _JobManagementPageState();
}

class _JobManagementPageState extends State<JobManagementPage> {
  String _tab = 'pending';
  late TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.initialSearch);
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  List<Job> _filtered(JobsProvider jp) {
    List<Job> base;
    switch (_tab) {
      case 'pending':    base = jp.pending;    break;
      case 'inprogress': base = jp.inProgress; break;
      case 'solved':     base = jp.solved;     break;
      case 'cancelled':  base = jp.cancelled;  break;
      default:           base = jp.jobs;
    }
    final q = _searchCtrl.text.toLowerCase();
    if (q.isEmpty) return base;
    return base.where((j) =>
    j.clientName.toLowerCase().contains(q) ||
        j.carType.toLowerCase().contains(q) ||
        j.tireSize.toLowerCase().contains(q)).toList();
  }

  Color _tabColor(String key) {
    switch (key) {
      case 'pending':    return const Color(0xFFFB923C);
      case 'inprogress': return const Color(0xFF38BDF8);
      case 'solved':     return const Color(0xFF4ADE80);
      case 'cancelled':  return const Color(0xFFF87171);
      default:           return const Color(0xFFFB923C);
    }
  }

  String _tabTitle() {
    switch (_tab) {
      case 'pending':    return 'Pending';
      case 'inprogress': return 'In Progress';
      case 'solved':     return 'Solved';
      case 'cancelled':  return 'Cancelled';
      default:           return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final t  = context.watch<ThemeProvider>().theme;
    final jp = context.watch<JobsProvider>();
    final filtered = _filtered(jp);
    final counts = {
      'pending':    jp.pending.length,
      'inprogress': jp.inProgress.length,
      'solved':     jp.solved.length,
      'cancelled':  jp.cancelled.length,
    };
    final isActionTab = _tab == 'pending' || _tab == 'inprogress';

    return Container(
      color: t.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header + Tabs ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.list_alt_rounded, color: t.accent, size: 22),
                  const SizedBox(width: 10),
                  Text('Service Records',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: t.text)),
                ]),
                const SizedBox(height: 4),
                Text('Manage all tire service records',
                    style: TextStyle(fontSize: 13, color: t.textMuted)),
                const SizedBox(height: 20),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _tabs.map((tab) {
                      final active = _tab == tab['key'];
                      final tc = _tabColor(tab['key']!);
                      return GestureDetector(
                        onTap: () => setState(() {
                          _tab = tab['key']!;
                          _searchCtrl.clear();
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          decoration: BoxDecoration(
                            color: active ? tc.withValues(alpha: 0.15) : t.card,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: active ? tc.withValues(alpha: 0.5) : t.cardBorder,
                                width: active ? 1.5 : 1),
                          ),
                          child: Row(children: [
                            Text(tab['label']!,
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: active ? tc : t.textMuted)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: active ? tc.withValues(alpha: 0.2) : t.cardBorder.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text('${counts[tab['key']]}',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: active ? tc : t.textMuted)),
                            ),
                          ]),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Table card ─────────────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Container(
                decoration: BoxDecoration(
                  color: t.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: t.cardBorder),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Toolbar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                              width: 8, height: 8,
                              decoration: BoxDecoration(
                                  color: _tabColor(_tab), shape: BoxShape.circle)),
                          const SizedBox(width: 8),
                          Text(_tabTitle(),
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: t.text)),
                          const Spacer(),
                          SizedBox(
                            width: 220, height: 36,
                            child: TextField(
                              controller: _searchCtrl,
                              onChanged: (_) => setState(() {}),
                              style: TextStyle(fontSize: 13, color: t.text),
                              decoration: InputDecoration(
                                hintText: 'Search client, car, tire...',
                                hintStyle: TextStyle(color: t.textMuted, fontSize: 12),
                                prefixIcon: Icon(Icons.search_rounded, size: 16, color: t.textMuted),
                                filled: true, fillColor: t.bg,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: t.cardBorder)),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: t.cardBorder)),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: t.accent, width: 1.5)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: t.cardBorder),

                    // Table body
                    Expanded(
                      child: filtered.isEmpty
                          ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.tire_repair_rounded,
                                size: 44, color: t.textMuted.withValues(alpha: 0.3)),
                            const SizedBox(height: 10),
                            Text('No records found',
                                style: TextStyle(color: t.textMuted, fontSize: 13, fontStyle: FontStyle.italic)),
                          ],
                        ),
                      )
                          : Scrollbar(
                        thumbVisibility: true,
                        child: SingleChildScrollView(
                          child: LayoutBuilder(
                            builder: (ctx, constraints) => SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                                child: DataTable(
                                  headingRowColor: WidgetStateProperty.all(t.bg.withValues(alpha: 0.6)),
                                  dataRowMinHeight: 52,
                                  dataRowMaxHeight: 60,
                                  columnSpacing: 28,
                                  horizontalMargin: 20,
                                  headingTextStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: t.textMuted, letterSpacing: 0.8),
                                  dataTextStyle: TextStyle(fontSize: 13, color: t.text),
                                  columns: [
                                    const DataColumn(label: Text('#')),
                                    const DataColumn(label: Text('CLIENT NAME')),
                                    const DataColumn(label: Text('TYPE OF CAR')),
                                    const DataColumn(label: Text('TIRE SIZE')),
                                    const DataColumn(label: Text('PUMP')),
                                    const DataColumn(label: Text('DATE')),
                                    const DataColumn(label: Text('STATUS')),
                                    if (isActionTab) const DataColumn(label: Text('ACTION')),
                                  ],
                                  rows: filtered.asMap().entries.map((e) {
                                    final j = e.value;
                                    return DataRow(cells: [
                                      DataCell(Text('${e.key + 1}', style: TextStyle(color: t.textMuted, fontSize: 12))),
                                      DataCell(Text(j.clientName, style: TextStyle(color: t.text, fontWeight: FontWeight.w600))),
                                      DataCell(Text(j.carType, style: TextStyle(color: t.text))),
                                      DataCell(Text(j.tireSize, style: TextStyle(color: t.text))),
                                      DataCell(_pumpBadge(j.needsPump, t)),
                                      DataCell(Text(j.createdAt.toLocal().toString().substring(0, 10),
                                          style: TextStyle(color: t.textMuted, fontSize: 12))),
                                      DataCell(_statusBadge(j.status)),
                                      if (isActionTab) DataCell(_actions(context, j, jp, t)),
                                    ]);
                                  }).toList(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color c;
    switch (status) {
      case JobStatus.solved:     c = const Color(0xFF4ADE80); break;
      case JobStatus.inProgress: c = const Color(0xFF38BDF8); break;
      case JobStatus.cancelled:  c = const Color(0xFFF87171); break;
      default:                   c = const Color(0xFFFB923C);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: c.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.withValues(alpha: 0.35))),
      child: Text(status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c)),
    );
  }

  Widget _pumpBadge(bool needed, dynamic t) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.air_rounded, size: 13,
          color: needed ? const Color(0xFF38BDF8) : t.textMuted as Color),
      const SizedBox(width: 4),
      Text(needed ? 'Yes' : 'No',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
              color: needed ? const Color(0xFF38BDF8) : t.textMuted as Color)),
    ],
  );

  Widget _actions(BuildContext context, Job j, JobsProvider jp, dynamic t) {
    if (_tab == 'pending') {
      return Row(mainAxisSize: MainAxisSize.min, children: [
        _HoverButton(label: 'In Progress', color: const Color(0xFF38BDF8),
            onTap: () => jp.updateStatus(j.id, JobStatus.inProgress)),
        const SizedBox(width: 4),
        _HoverButton(label: 'Solved', color: const Color(0xFF4ADE80),
            onTap: () => jp.updateStatus(j.id, JobStatus.solved)),
        const SizedBox(width: 4),
        _HoverButton(label: 'Cancel', color: const Color(0xFFF87171),
            onTap: () => jp.updateStatus(j.id, JobStatus.cancelled)),
      ]);
    }
    if (_tab == 'inprogress') {
      return Row(mainAxisSize: MainAxisSize.min, children: [
        _HoverButton(label: 'Solved', color: const Color(0xFF4ADE80),
            onTap: () => jp.updateStatus(j.id, JobStatus.solved)),
        const SizedBox(width: 4),
        _HoverButton(label: 'Cancel', color: const Color(0xFFF87171),
            onTap: () => jp.updateStatus(j.id, JobStatus.cancelled)),
      ]);
    }
    return const SizedBox.shrink();
  }
}

// ── Hover-aware button ────────────────────────────────────────────────────────
class _HoverButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _HoverButton({required this.label, required this.color, required this.onTap});
  @override
  State<_HoverButton> createState() => _HoverButtonState();
}

class _HoverButtonState extends State<_HoverButton> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    const hoverColor = Color(0xFFB91C2A);
    final borderColor = _hovered ? hoverColor : widget.color;
    final fgColor     = _hovered ? hoverColor : widget.color;
    final bgColor     = _hovered ? hoverColor.withValues(alpha: 0.12) : widget.color.withValues(alpha: 0.08);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: borderColor.withValues(alpha: 0.45)),
          ),
          child: Text(widget.label,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fgColor)),
        ),
      ),
    );
  }
}