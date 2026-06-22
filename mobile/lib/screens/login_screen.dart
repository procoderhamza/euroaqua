import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.length != 10 || int.tryParse(phone) == null) {
      setState(() => _error = 'Enter a valid 10-digit phone number');
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      await context.read<AppState>().api.requestOtp(phone);
      setState(() { _otpSent = true; _busy = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _busy = false; });
    }
  }

  Future<void> _verifyOtp() async {
    final phone = _phoneCtrl.text.trim();
    final code = _otpCtrl.text.trim();
    if (code.length != 6) {
      setState(() => _error = 'Enter the 6-digit code');
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      final user = await context.read<AppState>().api.verifyOtp(phone, code);
      await context.read<AppState>().onLoggedIn(user);
    } catch (e) {
      setState(() { _error = e.toString(); _busy = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: EuroAquaTheme.heroGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: MediaQuery.sizeOf(context).height - MediaQuery.paddingOf(context).vertical),
              child: Column(
                children: [
                  const SizedBox(height: 48),
                  // ── Logo block ──
                  EuroAquaTheme.logo(size: 96),
                  const SizedBox(height: 16),
                  RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      children: [
                        TextSpan(text: 'EURO ', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 2)),
                        TextSpan(text: 'AQUA', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Color(0xFFBFDBFE), letterSpacing: 2)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text('Health Comes First',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Colors.white70, letterSpacing: 1.5, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 48),

                  // ── Glass card ──
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: EuroAquaTheme.elevatedShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _otpSent ? 'Verify OTP' : 'Welcome',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: EuroAquaTheme.onSurface),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _otpSent ? 'Enter the code sent to +91 ${_phoneCtrl.text}' : 'Login or sign up with your phone',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, color: EuroAquaTheme.muted, height: 1.5),
                        ),
                        const SizedBox(height: 28),

                        if (!_otpSent) ...[
                          _phoneField(),
                          const SizedBox(height: 24),
                          _primaryButton('Send OTP', _busy ? null : _sendOtp),
                        ] else ...[
                          _otpField(),
                          const SizedBox(height: 24),
                          _primaryButton('Verify & Continue', _busy ? null : _verifyOtp),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _busy ? null : () => setState(() { _otpSent = false; _otpCtrl.clear(); }),
                            child: const Text('Change phone number', style: TextStyle(color: EuroAquaTheme.primaryLight)),
                          ),
                        ],

                        if (_error != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: EuroAquaTheme.error.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline, color: EuroAquaTheme.error, size: 18),
                                const SizedBox(width: 8),
                                Expanded(child: Text(_error!, style: const TextStyle(color: EuroAquaTheme.error, fontSize: 13))),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'Earn cash rewards on every genuine EuroAqua product scan. 1 point = ₹1.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.75), height: 1.6),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _phoneField() {
    return Container(
      decoration: BoxDecoration(
        color: EuroAquaTheme.lavender,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EuroAquaTheme.lavenderBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
            decoration: const BoxDecoration(
              border: Border(right: BorderSide(color: EuroAquaTheme.lavenderBorder)),
            ),
            child: const Text('+91', style: TextStyle(fontWeight: FontWeight.w700, color: EuroAquaTheme.primary, fontSize: 15)),
          ),
          Expanded(
            child: TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: 1.5),
              decoration: const InputDecoration(
                hintText: '98765 43210',
                hintStyle: TextStyle(color: EuroAquaTheme.outline, fontWeight: FontWeight.w500),
                counterText: '',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _otpField() {
    return Container(
      decoration: BoxDecoration(
        color: EuroAquaTheme.lavender,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EuroAquaTheme.lavenderBorder),
      ),
      child: TextField(
        controller: _otpCtrl,
        keyboardType: TextInputType.number,
        maxLength: 6,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 12, color: EuroAquaTheme.primary),
        decoration: const InputDecoration(
          hintText: '------',
          hintStyle: TextStyle(color: EuroAquaTheme.outline, fontWeight: FontWeight.w800, letterSpacing: 12),
          counterText: '',
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _primaryButton(String label, VoidCallback? onPressed) {
    return Container(
      decoration: BoxDecoration(
        gradient: EuroAquaTheme.buttonGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: EuroAquaTheme.primary.withOpacity(0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onPressed,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            alignment: Alignment.center,
            child: _busy
                ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                : Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.5)),
          ),
        ),
      ),
    );
  }
}
