import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/theme_provider.dart';
import '../../providers/jobs_provider.dart';
import '../../models/job.dart';

class NewJobPage extends StatefulWidget {
  const NewJobPage({super.key});
  @override
  State<NewJobPage> createState() => _NewJobPageState();
}

class _NewJobPageState extends State<NewJobPage> {
  final _formKey   = GlobalKey<FormState>();
  final _nameCtrl  = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _carType   = kCarTypes.first;
  String _tireSize  = kTireSizes.first;
  bool   _needsPump = false;

  @override
  void dispose() { _nameCtrl.dispose(); _notesCtrl.dispose(); super.dispose(); }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<JobsProvider>().addJob(Job(
      id: DateTime.now().millisecondsSinceEpoch,
      clientName: _nameCtrl.text.trim(),
      carType: _carType,
      tireSize: _tireSize,
      needsPump: _needsPump,
      notes: _notesCtrl.text.trim(),
      status: JobStatus.pending,
      createdAt: DateTime.now(),
    ));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Row(children: [
        Icon(Icons.check_circle_rounded, color: Colors.white, size: 16),
        SizedBox(width: 8),
        Text('Service record added!', style: TextStyle(fontWeight: FontWeight.w600)),
      ]),
      backgroundColor: const Color(0xFF166534),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
    _nameCtrl.clear();
    _notesCtrl.clear();
    setState(() {
      _carType   = kCarTypes.first;
      _tireSize  = kTireSizes.first;
      _needsPump = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t   = context.watch<ThemeProvider>().theme;
    final now = DateFormat('MMMM d, yyyy  hh:mm a').format(DateTime.now());

    return Container(
      color: t.bg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(children: [
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                    color: t.accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: t.accent.withValues(alpha: 0.3))),
                child: Icon(Icons.add_road_rounded, color: t.accent, size: 20),
              ),
              const SizedBox(width: 14),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('New Tire Service',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: t.text)),
                Text('Fill in the details below',
                    style: TextStyle(fontSize: 13, color: t.textMuted)),
              ]),
            ]),
            const SizedBox(height: 28),

            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: t.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: t.cardBorder),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 16, offset: const Offset(0, 6))],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      _label('CLIENT NAME', t),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _nameCtrl,
                        style: TextStyle(fontSize: 14, color: t.text),
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                        decoration: _inputDeco('e.g. Juan dela Cruz', t),
                      ),
                      const SizedBox(height: 20),

                      _label('TYPE OF CAR', t),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _carType,
                        onChanged: (v) => setState(() => _carType = v!),
                        style: TextStyle(fontSize: 14, color: t.text),
                        dropdownColor: t.card,
                        iconEnabledColor: t.textMuted,
                        decoration: _inputDeco('', t),
                        items: kCarTypes.map((c) => DropdownMenuItem(
                          value: c,
                          child: Text(c, style: TextStyle(fontSize: 14, color: t.text)),
                        )).toList(),
                      ),
                      const SizedBox(height: 20),

                      _label('SIZE OF TIRE', t),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _tireSize,
                        onChanged: (v) => setState(() => _tireSize = v!),
                        style: TextStyle(fontSize: 14, color: t.text),
                        dropdownColor: t.card,
                        iconEnabledColor: t.textMuted,
                        decoration: _inputDeco('', t),
                        items: kTireSizes.map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s, style: TextStyle(fontSize: 14, color: t.text)),
                        )).toList(),
                      ),
                      const SizedBox(height: 20),

                      // Pump toggle
                      GestureDetector(
                        onTap: () => setState(() => _needsPump = !_needsPump),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: _needsPump ? t.accent.withValues(alpha: 0.1) : t.bg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _needsPump ? t.accent.withValues(alpha: 0.6) : t.cardBorder,
                              width: _needsPump ? 1.5 : 1,
                            ),
                          ),
                          child: Row(children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 20, height: 20,
                              decoration: BoxDecoration(
                                color: _needsPump ? t.accent : Colors.transparent,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                    color: _needsPump ? t.accent : t.textMuted, width: 1.5),
                              ),
                              child: _needsPump
                                  ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Icon(Icons.air_rounded, size: 18,
                                color: _needsPump ? t.accent : t.textMuted),
                            const SizedBox(width: 8),
                            Text('Pump for tire needed',
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: _needsPump ? t.accent : t.text)),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 20),

                      _label('DATE & TIME', t),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: t.bg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: t.cardBorder),
                        ),
                        child: Row(children: [
                          Icon(Icons.calendar_today_rounded, size: 14, color: t.textMuted),
                          const SizedBox(width: 8),
                          Text(now, style: TextStyle(fontSize: 13, color: t.textMuted)),
                        ]),
                      ),
                      const SizedBox(height: 20),

                      _label('NOTES (OPTIONAL)', t),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _notesCtrl,
                        maxLines: 3,
                        style: TextStyle(fontSize: 14, color: t.text),
                        decoration: _inputDeco('Any additional notes...', t),
                      ),
                      const SizedBox(height: 28),

                      // Submit button with hover
                      _SubmitButton(onTap: _submit, accent: t.accent),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text, dynamic t) => Text(text,
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
          color: t.textMuted as Color, letterSpacing: 1.2));

  InputDecoration _inputDeco(String hint, dynamic t) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: t.textMuted as Color, fontSize: 13),
    filled: true, fillColor: t.bg as Color,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: t.cardBorder as Color)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: t.cardBorder as Color)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: t.accent as Color, width: 1.5)),
    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFF87171))),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
  );
}

class _SubmitButton extends StatefulWidget {
  final VoidCallback onTap;
  final Color accent;
  const _SubmitButton({required this.onTap, required this.accent});
  @override
  State<_SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends State<_SubmitButton> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    const hoverBg = Color(0xFF8B1520);
    final bg = _hovered ? hoverBg : widget.accent;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: double.infinity, height: 50,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: bg.withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_circle_rounded, size: 18, color: Colors.white),
              SizedBox(width: 8),
              Text('Add Service Record',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}