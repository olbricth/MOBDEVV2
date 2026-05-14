import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _showPass = false;
  bool _loading = false;
  String _error = '';

  // ── IkoTrak palette ───────────────────────────────────────────────────────
  static const _beige     = Color(0xFF4F5968); // page background
  static const _navy      = Color(0xFF1B3A5C); // brand panel bg
  static const _blue      = Color(0xFF3A8FD1); // card / input bg on panel
  static const _skyBlue   = Color(0xFF5BBEF7); // accents, button
  static const _red       = Color(0xFFCC2828); // hover / error
  static const _white     = Color(0xFFFFFFFF);
  static const _navyText  = Color(0xFF1B3A5C); // dark text on beige
  static const _mutedNavy = Color(0xFF5A7A9A); // muted text on beige
  static const _paleBlue  = Color(0xFFCDE6F7); // muted text on blue/navy

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = ''; });
    final ok = await context.read<AuthProvider>().login(
        _userCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      setState(() { _error = 'Invalid username or password.'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 720;
    return Scaffold(
      backgroundColor: _beige,
      body: CustomPaint(
        painter: _DotGridPainter(),
        child: SizedBox.expand(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 32),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: _navy.withValues(alpha: 0.18),
                          blurRadius: 48,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: isWide
                          ? IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(flex: 5, child: _formPanel()),
                            Expanded(flex: 4, child: _brandPanel()),
                          ],
                        ),
                      )
                          : _formPanel(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Left: form on white/beige ─────────────────────────────────────────────
  Widget _formPanel() => Container(
    color: _white,
    padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 52),
    child: Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Logo
          Row(children: [
            Image.asset(
              'assets/images/ikotrak_logo.png',
              width: 52, height: 52,
              errorBuilder: (_, __, ___) => _fallbackLogo(52),
            ),
            const SizedBox(width: 14),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              RichText(text: const TextSpan(children: [
                TextSpan(text: 'IKO', style: TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w900,
                    color: _blue, letterSpacing: 2, fontFamily: 'monospace')),
                TextSpan(text: 'TRAK', style: TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w900,
                    color: _red, letterSpacing: 2, fontFamily: 'monospace')),
              ])),
              const Text('Vulcanizing Management', style: TextStyle(
                  fontSize: 10, color: _mutedNavy, letterSpacing: 1.5)),
            ]),
          ]),
          const SizedBox(height: 40),

          const Text('Sign in', style: TextStyle(
              fontSize: 30, fontWeight: FontWeight.w800, color: _navyText)),
          const SizedBox(height: 6),
          const Text('Enter your credentials to access the dashboard',
              style: TextStyle(fontSize: 13, color: _mutedNavy)),
          const SizedBox(height: 32),

          if (_error.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _red.withValues(alpha: 0.4)),
              ),
              child: Row(children: [
                const Icon(Icons.error_outline, color: _red, size: 16),
                const SizedBox(width: 8),
                Text(_error, style: const TextStyle(color: _red, fontSize: 13)),
              ]),
            ),
            const SizedBox(height: 20),
          ],

          _fieldLabel('USERNAME'),
          const SizedBox(height: 8),
          _input(
            controller: _userCtrl,
            hint: 'Enter your username',
            icon: Icons.person_outline_rounded,
            validator: (v) => v == null || v.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 20),

          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _fieldLabel('PASSWORD'),
            GestureDetector(
              onTap: () => setState(() => _showPass = !_showPass),
              child: Text(_showPass ? 'Hide' : 'Show',
                  style: const TextStyle(fontSize: 12, color: _blue,
                      fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 8),
          _input(
            controller: _passCtrl,
            hint: 'Enter your password',
            icon: Icons.lock_outline_rounded,
            obscure: !_showPass,
            validator: (v) => v == null || v.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 36),

          // Button — blue bg, red on hover via MaterialStatesController
          SizedBox(
            width: double.infinity, height: 52,
            child: _HoverButton(
              onPressed: _loading ? null : _handleLogin,
              loading: _loading,
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text('Default: admin / Admin@1234',
                style: TextStyle(fontSize: 11,
                    color: _navyText.withValues(alpha: 0.3))),
          ),
        ],
      ),
    ),
  );

  // ── Right: brand panel on navy ────────────────────────────────────────────
  Widget _brandPanel() => Container(
    color: _navy,
    padding: const EdgeInsets.all(48),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 140, height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _blue.withValues(alpha: 0.15),
            border: Border.all(color: _skyBlue.withValues(alpha: 0.3), width: 2),
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/images/ikotrak_logo.png',
              width: 140, height: 140, fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Icon(
                  Icons.speed_rounded, size: 64, color: _skyBlue),
            ),
          ),
        ),
        const SizedBox(height: 28),
        RichText(text: const TextSpan(children: [
          TextSpan(text: 'IKO', style: TextStyle(
              fontSize: 36, fontWeight: FontWeight.w900,
              color: _skyBlue, letterSpacing: 3, fontFamily: 'monospace')),
          TextSpan(text: 'TRAK', style: TextStyle(
              fontSize: 36, fontWeight: FontWeight.w900,
              color: _red, letterSpacing: 3, fontFamily: 'monospace')),
        ])),
        const SizedBox(height: 6),
        Text('VULCANIZING SHOP SYSTEM', style: TextStyle(
            fontSize: 10, color: _paleBlue.withValues(alpha: 0.5),
            letterSpacing: 2.5, fontWeight: FontWeight.w600)),
        const SizedBox(height: 40),
        Container(height: 1, color: _skyBlue.withValues(alpha: 0.12)),
        const SizedBox(height: 32),
        ...[
          (Icons.speed_rounded,           'Track service jobs in real-time'),
          (Icons.directions_car_rounded,   'Manage vehicle records'),
          (Icons.bar_chart_rounded,        'View analytics & reports'),
          (Icons.notifications_rounded,    'Get live job alerts'),
        ].map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: _blue.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _skyBlue.withValues(alpha: 0.3)),
              ),
              child: Icon(item.$1, size: 17, color: _skyBlue),
            ),
            const SizedBox(width: 14),
            Text(item.$2, style: TextStyle(
                fontSize: 13, color: _paleBlue.withValues(alpha: 0.8),
                fontWeight: FontWeight.w500)),
          ]),
        )),
      ],
    ),
  );

  Widget _fallbackLogo(double size) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: _blue.withValues(alpha: 0.1),
      border: Border.all(color: _blue.withValues(alpha: 0.4)),
    ),
    child: Icon(Icons.speed_rounded, size: size * 0.45, color: _blue),
  );

  Widget _fieldLabel(String label) => Text(label, style: const TextStyle(
      fontSize: 11, fontWeight: FontWeight.w700,
      color: _mutedNavy, letterSpacing: 1.3));

  Widget _input({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: controller,
        obscureText: obscure,
        validator: validator,
        style: const TextStyle(fontSize: 14, color: _navyText),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: _mutedNavy, fontSize: 13),
          prefixIcon: Icon(icon, size: 18, color: _mutedNavy),
          filled: true,
          fillColor: const Color(0xFFF0F7FF),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: _blue.withValues(alpha: 0.25))),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: _blue.withValues(alpha: 0.25))),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _blue, width: 2)),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _red, width: 1.5)),
          focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _red, width: 2)),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        ),
      );
}

// ── Hover-aware login button ──────────────────────────────────────────────────
class _HoverButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final bool loading;
  const _HoverButton({required this.onPressed, required this.loading});
  @override
  State<_HoverButton> createState() => _HoverButtonState();
}

class _HoverButtonState extends State<_HoverButton> {
  bool _hovered = false;

  static const _blue = Color(0xFF3A8FD1);
  static const _red  = Color(0xFFCC2828);

  @override
  Widget build(BuildContext context) {
    final bg = _hovered ? _red : _blue;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: bg.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(14),
            child: Center(
              child: widget.loading
                  ? const SizedBox(width: 22, height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white))
                  : const Text('Access Dashboard',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      letterSpacing: 0.8)),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Subtle dot-grid background painter ───────────────────────────────────────
class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF3A8FD1).withValues(alpha: 0.08)
      ..strokeWidth = 0;
    const spacing = 28.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.5, paint);
      }
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}