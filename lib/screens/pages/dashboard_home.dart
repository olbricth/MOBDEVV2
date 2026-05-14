import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/theme_provider.dart';
import '../../providers/jobs_provider.dart';
import '../../models/job.dart';

class DashboardHome extends StatelessWidget {
  const DashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    final t  = context.watch<ThemeProvider>().theme;
    final jp = context.watch<JobsProvider>();
    final jobs = jp.jobs;

    final total     = jobs.length;
    final pending   = jp.pending.length;
    final inProg    = jp.inProgress.length;
    final done      = jp.solved.length;
    final cancelled = jp.cancelled.length;

    // Card highlight — slightly lighter than card for inner contrast
    final cardHighlight = Color.lerp(t.card, const Color(0xFF3B8BE0), 0.07)!;

    return Container(
      color: t.bg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 28, 28, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Page header ──────────────────────────────────────────────────
            Row(children: [
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dashboard', style: TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w800,
                      color: t.text, letterSpacing: -0.5)),
                  const SizedBox(height: 4),
                  Text('IkoTrak Vulcanizing Shop Overview',
                      style: TextStyle(fontSize: 13, color: t.textMuted)),
                ],
              )),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: t.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.cardBorder),
                  boxShadow: [BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: Row(children: [
                  Icon(Icons.speed_rounded, size: 16, color: t.accent),
                  const SizedBox(width: 8),
                  RichText(text: TextSpan(children: [
                    TextSpan(text: 'IKO', style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w900,
                        color: t.accent, letterSpacing: 1.5,
                        fontFamily: 'monospace')),
                    TextSpan(text: 'TRAK', style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w900,
                        color: t.accentRed, letterSpacing: 1.5,
                        fontFamily: 'monospace')),
                  ])),
                ]),
              ),
            ]),
            const SizedBox(height: 24),

            // ── Stat cards ────────────────────────────────────────────────────
            LayoutBuilder(builder: (ctx, c) {
              final cols = c.maxWidth > 800 ? 5 : c.maxWidth > 500 ? 3 : 2;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 1.65,
                children: [
                  _statCard('Total',       total,     Icons.receipt_long_rounded,
                      const Color(0xFF60A5FA), t, cardHighlight),
                  _statCard('Pending',     pending,   Icons.hourglass_top_rounded,
                      const Color(0xFFFB923C), t, cardHighlight),
                  _statCard('In Progress', inProg,    Icons.build_circle_rounded,
                      const Color(0xFF38BDF8), t, cardHighlight),
                  _statCard('Solved',      done,      Icons.check_circle_rounded,
                      const Color(0xFF4ADE80), t, cardHighlight),
                  _statCard('Cancelled',   cancelled, Icons.cancel_rounded,
                      const Color(0xFFF87171), t, cardHighlight),
                ],
              );
            }),
            const SizedBox(height: 20),

            // ── Charts ────────────────────────────────────────────────────────
            LayoutBuilder(builder: (ctx, c) {
              final isWide = c.maxWidth > 700;
              if (isWide) {
                return Row(children: [
                  Expanded(child: _pieCard(done, pending + inProg, cancelled, t, cardHighlight)),
                  const SizedBox(width: 14),
                  Expanded(child: _barCard(jp.monthlyData, t, cardHighlight)),
                ]);
              }
              return Column(children: [
                _pieCard(done, pending + inProg, cancelled, t, cardHighlight),
                const SizedBox(height: 14),
                _barCard(jp.monthlyData, t, cardHighlight),
              ]);
            }),
            const SizedBox(height: 20),

            // ── Car type breakdown ─────────────────────────────────────────────
            _card(t, cardHighlight, child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _cardHeader('Car Type Breakdown', Icons.directions_car_rounded, t),
                const SizedBox(height: 18),
                if (jp.jobs.isEmpty)
                  _emptyState('No records yet', t)
                else
                  ...(jp.jobs.fold<Map<String, int>>({}, (map, j) {
                    map[j.carType] = (map[j.carType] ?? 0) + 1;
                    return map;
                  }).entries.toList()
                    ..sort((a, b) => b.value.compareTo(a.value)))
                      .take(6)
                      .map((e) => _barRow(e.key, e.value, total, t)),
              ],
            )),
            const SizedBox(height: 20),

            // ── Recent jobs ────────────────────────────────────────────────────
            _card(t, cardHighlight, child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  _cardHeader('Recent Jobs', Icons.history_rounded, t),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: t.accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: t.accent.withValues(alpha: 0.3)),
                    ),
                    child: Text('${jobs.length} total',
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w700,
                            color: t.accent)),
                  ),
                ]),
                const SizedBox(height: 16),
                if (jobs.isEmpty)
                  _emptyState('No jobs recorded yet', t)
                else
                  ...jobs.take(8).map((j) => _jobRow(j, t)),
              ],
            )),
          ],
        ),
      ),
    );
  }

  // ── Stat card ──────────────────────────────────────────────────────────────
  Widget _statCard(String label, int value, IconData icon,
      Color iconColor, dynamic t, Color cardHighlight) =>
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: t.card as Color,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: (t.cardBorder as Color).withValues(alpha: 0.8)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              Text('$value', style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w900,
                  color: iconColor, height: 1)),
            ]),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600,
                color: (t.textMuted as Color), letterSpacing: 0.3)),
          ],
        ),
      );

  // ── Pie chart card ─────────────────────────────────────────────────────────
  Widget _pieCard(int done, int active, int cancelled,
      dynamic t, Color cardHighlight) =>
      _card(t, cardHighlight, child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader('Job Status', Icons.pie_chart_rounded, t),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: (done + active + cancelled) == 0
                ? _emptyState('No data yet', t)
                : PieChart(PieChartData(
              sections: [
                if (done > 0)
                  PieChartSectionData(
                      value: done.toDouble(),
                      color: const Color(0xFF4ADE80),
                      title: 'Solved\n$done',
                      radius: 68,
                      titleStyle: const TextStyle(
                          fontSize: 10, color: Colors.white,
                          fontWeight: FontWeight.w700)),
                if (active > 0)
                  PieChartSectionData(
                      value: active.toDouble(),
                      color: const Color(0xFF38BDF8),
                      title: 'Active\n$active',
                      radius: 68,
                      titleStyle: const TextStyle(
                          fontSize: 10, color: Colors.white,
                          fontWeight: FontWeight.w700)),
                if (cancelled > 0)
                  PieChartSectionData(
                      value: cancelled.toDouble(),
                      color: const Color(0xFFF87171),
                      title: 'Cancel\n$cancelled',
                      radius: 68,
                      titleStyle: const TextStyle(
                          fontSize: 10, color: Colors.white,
                          fontWeight: FontWeight.w700)),
              ],
              centerSpaceRadius: 40,
              sectionsSpace: 3,
            )),
          ),
        ],
      ));

  // ── Bar chart card ─────────────────────────────────────────────────────────
  Widget _barCard(List<Map<String, dynamic>> data,
      dynamic t, Color cardHighlight) =>
      _card(t, cardHighlight, child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader('Monthly Jobs', Icons.bar_chart_rounded, t),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: BarChart(BarChartData(
              barGroups: List.generate(12, (i) {
                final d = data[i];
                return BarChartGroupData(x: i, barRods: [
                  BarChartRodData(
                      toY: ((d['total'] as int?) ?? 0).toDouble(),
                      color: (t.accent as Color).withValues(alpha: 0.5),
                      width: 7,
                      borderRadius: BorderRadius.circular(4)),
                  BarChartRodData(
                      toY: ((d['solved'] as int?) ?? 0).toDouble(),
                      color: const Color(0xFF4ADE80),
                      width: 7,
                      borderRadius: BorderRadius.circular(4)),
                ]);
              }),
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) {
                    final idx = v.toInt();
                    if (idx < 0 || idx >= data.length) return const SizedBox.shrink();
                    return Text(data[idx]['month']?.toString() ?? '',
                        style: TextStyle(fontSize: 9, color: t.textMuted as Color));
                  },
                )),
                leftTitles: AxisTitles(sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (v, _) => Text('${v.toInt()}',
                      style: TextStyle(fontSize: 9, color: t.textMuted as Color)),
                )),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: FlGridData(
                getDrawingHorizontalLine: (_) => FlLine(
                    color: (t.cardBorder as Color).withValues(alpha: 0.5),
                    strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
            )),
          ),
        ],
      ));

  // ── Progress bar row ───────────────────────────────────────────────────────
  Widget _barRow(String label, int count, int total, dynamic t) {
    final pct = total > 0 ? count / total : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: TextStyle(
              fontSize: 13, color: t.text as Color,
              fontWeight: FontWeight.w600)),
          Text('$count', style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w800,
              color: t.accent as Color)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: (t.cardBorder as Color).withValues(alpha: 0.4),
            valueColor: AlwaysStoppedAnimation(t.accent as Color),
            minHeight: 6,
          ),
        ),
      ]),
    );
  }

  // ── Job row ────────────────────────────────────────────────────────────────
  Widget _jobRow(Job j, dynamic t) {
    Color sc;
    String sl;
    switch (j.status) {
      case JobStatus.solved:
        sc = const Color(0xFF4ADE80); sl = 'Solved'; break;
      case JobStatus.inProgress:
        sc = const Color(0xFF38BDF8); sl = 'In Progress'; break;
      case JobStatus.cancelled:
        sc = const Color(0xFFF87171); sl = 'Cancelled'; break;
      default:
        sc = const Color(0xFFFB923C); sl = 'Pending';
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: (t.bg as Color).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: t.cardBorder as Color),
      ),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: sc.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(Icons.speed_rounded, size: 17, color: sc),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(j.clientName, style: TextStyle(
                fontWeight: FontWeight.w700, fontSize: 13, color: t.text as Color)),
            Text('${j.carType}  •  ${j.tireSize}${j.needsPump ? "  •  Pump" : ""}',
                style: TextStyle(fontSize: 11, color: t.textMuted as Color)),
          ],
        )),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: sc.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: sc.withValues(alpha: 0.4)),
            ),
            child: Text(sl, style: TextStyle(
                fontSize: 10, fontWeight: FontWeight.w800, color: sc)),
          ),
          const SizedBox(height: 4),
          Text(j.createdAt.toLocal().toString().substring(0, 10),
              style: TextStyle(fontSize: 10, color: t.textMuted as Color)),
        ]),
      ]),
    );
  }

  // ── Shared card shell ──────────────────────────────────────────────────────
  Widget _card(dynamic t, Color cardHighlight, {required Widget child}) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: t.card as Color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: t.cardBorder as Color),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 16,
                offset: const Offset(0, 6)),
          ],
        ),
        child: child,
      );

  Widget _cardHeader(String title, IconData icon, dynamic t) => Row(
    children: [
      Icon(icon, size: 16, color: t.accent as Color),
      const SizedBox(width: 8),
      Text(title, style: TextStyle(
          fontSize: 14, fontWeight: FontWeight.w800,
          color: t.text as Color, letterSpacing: 0.2)),
    ],
  );

  Widget _emptyState(String msg, dynamic t) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Center(child: Text(msg,
        style: TextStyle(
            color: t.textMuted as Color, fontSize: 13,
            fontStyle: FontStyle.italic))),
  );
}