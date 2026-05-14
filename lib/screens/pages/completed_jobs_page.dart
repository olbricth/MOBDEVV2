import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/jobs_provider.dart';

class CompletedJobsPage extends StatefulWidget {
  const CompletedJobsPage({super.key});
  @override
  State<CompletedJobsPage> createState() => _CompletedJobsPageState();
}

class _CompletedJobsPageState extends State<CompletedJobsPage> {
  final _searchCtrl = TextEditingController();
  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final t  = context.watch<ThemeProvider>().theme;
    final jp = context.watch<JobsProvider>();
    final q  = _searchCtrl.text.toLowerCase();
    final filtered = jp.solved.where((j) =>
    q.isEmpty ||
        j.clientName.toLowerCase().contains(q) ||
        j.carType.toLowerCase().contains(q) ||
        j.tireSize.toLowerCase().contains(q)).toList();

    return Container(
      color: t.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ─────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.check_circle_rounded, color: const Color(0xFF4ADE80), size: 22),
                const SizedBox(width: 10),
                Text('Solved Services',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: t.text)),
              ]),
              const SizedBox(height: 4),
              Text('All completed tire services (read-only)',
                  style: TextStyle(fontSize: 13, color: t.textMuted)),
            ]),
          ),

          // ── Table card ──────────────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Container(
                decoration: BoxDecoration(
                    color: t.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: t.cardBorder),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 12, offset: const Offset(0, 4))]),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(children: [
                        Container(
                          width: 22, height: 22,
                          decoration: BoxDecoration(
                              color: const Color(0xFF4ADE80).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFF4ADE80).withValues(alpha: 0.4))),
                          child: const Icon(Icons.check, size: 13, color: Color(0xFF4ADE80)),
                        ),
                        const SizedBox(width: 8),
                        Text('Solved (${filtered.length})',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: t.text)),
                        const Spacer(),
                        SizedBox(
                          width: 200, height: 34,
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (_) => setState(() {}),
                            style: TextStyle(fontSize: 12, color: t.text),
                            decoration: InputDecoration(
                              hintText: 'Search...',
                              hintStyle: TextStyle(color: t.textMuted, fontSize: 12),
                              prefixIcon: Icon(Icons.search_rounded, size: 14, color: t.textMuted),
                              filled: true, fillColor: t.bg,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: t.cardBorder)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: t.cardBorder)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: t.accent, width: 1.5)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            ),
                          ),
                        ),
                      ]),
                    ),
                    Divider(height: 1, color: t.cardBorder),
                    Expanded(
                      child: filtered.isEmpty
                          ? Center(child: Text('No solved records yet',
                          style: TextStyle(color: t.textMuted, fontSize: 12, fontStyle: FontStyle.italic)))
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
                                  columns: const [
                                    DataColumn(label: Text('#')),
                                    DataColumn(label: Text('CLIENT NAME')),
                                    DataColumn(label: Text('TYPE OF CAR')),
                                    DataColumn(label: Text('TIRE SIZE')),
                                    DataColumn(label: Text('PUMP')),
                                    DataColumn(label: Text('DATE')),
                                    DataColumn(label: Text('STATUS')),
                                  ],
                                  rows: filtered.asMap().entries.map((e) {
                                    final j = e.value;
                                    return DataRow(cells: [
                                      DataCell(Text('${e.key + 1}', style: TextStyle(color: t.textMuted, fontSize: 12))),
                                      DataCell(Text(j.clientName, style: TextStyle(color: t.text, fontWeight: FontWeight.w600))),
                                      DataCell(Text(j.carType, style: TextStyle(color: t.text))),
                                      DataCell(Text(j.tireSize, style: TextStyle(color: t.text))),
                                      DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                                        Icon(Icons.air_rounded, size: 13,
                                            color: j.needsPump ? const Color(0xFF38BDF8) : t.textMuted),
                                        const SizedBox(width: 4),
                                        Text(j.needsPump ? 'Yes' : 'No',
                                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                                                color: j.needsPump ? const Color(0xFF38BDF8) : t.textMuted)),
                                      ])),
                                      DataCell(Text(j.createdAt.toLocal().toString().substring(0, 10),
                                          style: TextStyle(color: t.textMuted, fontSize: 12))),
                                      DataCell(Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                            color: const Color(0xFF4ADE80).withValues(alpha: 0.13),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(color: const Color(0xFF4ADE80).withValues(alpha: 0.35))),
                                        child: const Text('Solved',
                                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF4ADE80))),
                                      )),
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
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}