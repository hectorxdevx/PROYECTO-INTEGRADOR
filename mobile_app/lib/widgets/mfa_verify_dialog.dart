import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';

/// Diálogo seguro de verificación MFA (Google Authenticator TOTP RFC 6238).
/// - Nunca muestra ni autocompleta códigos TOTP.
/// - Solo muestra QR y llave Base32 durante la vinculación inicial (`mfaSetupRequired == true`).
/// - Incluye temporizador real de ciclo TOTP de 30s y control de errores del servidor (intentos / bloqueo).
class MfaVerifyDialog extends StatefulWidget {
  final String correo;
  final bool mfaSetupRequired;
  final String? qrUrl;
  final String? mfaSecret;
  final Widget? headerBanner;
  final VoidCallback onVerified;
  final VoidCallback? onCancel;

  const MfaVerifyDialog({
    super.key,
    required this.correo,
    required this.mfaSetupRequired,
    this.qrUrl,
    this.mfaSecret,
    this.headerBanner,
    required this.onVerified,
    this.onCancel,
  });

  static Future<void> show({
    required BuildContext context,
    required String correo,
    required bool mfaSetupRequired,
    String? qrUrl,
    String? mfaSecret,
    Widget? headerBanner,
    required VoidCallback onVerified,
    VoidCallback? onCancel,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => MfaVerifyDialog(
        correo: correo,
        mfaSetupRequired: mfaSetupRequired,
        qrUrl: qrUrl,
        mfaSecret: mfaSecret,
        headerBanner: headerBanner,
        onVerified: onVerified,
        onCancel: onCancel,
      ),
    );
  }

  @override
  State<MfaVerifyDialog> createState() => _MfaVerifyDialogState();
}

class _MfaVerifyDialogState extends State<MfaVerifyDialog> {
  final _otpCtrl = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 30;
  bool _verifying = false;
  String? _errorMsg;
  bool _copiedSecret = false;

  @override
  void initState() {
    super.initState();
    _updateCountdown();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) _updateCountdown();
    });
  }

  void _updateCountdown() {
    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final rem = 30 - (nowSec % 30);
    setState(() => _secondsLeft = rem);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _otpCtrl.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _errorMsg = 'Ingresa los 6 dígitos de Google Authenticator.');
      return;
    }

    setState(() {
      _verifying = true;
      _errorMsg = null;
    });

    final verify = await ApiService.verificarMfa(widget.correo, code);
    if (!mounted) return;

    if (verify['ok'] == true) {
      HapticFeedback.mediumImpact();
      Navigator.pop(context);
      widget.onVerified();
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _verifying = false;
        _errorMsg = verify['error']?.toString() ??
            'Código MFA inválido o expirado.';
        _otpCtrl.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryBlue = const Color(0xFF0038A8);
    final softBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final mutedColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final showSetup = widget.mfaSetupRequired &&
        (widget.mfaSecret != null && widget.mfaSecret!.isNotEmpty);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: primaryBlue.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              showSetup
                  ? Icons.qr_code_2_rounded
                  : Icons.verified_user_outlined,
              color: primaryBlue,
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              showSetup
                  ? 'Vincular Google Authenticator'
                  : 'Verificación MFA (2FA)',
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.headerBanner != null) ...[
              widget.headerBanner!,
              const SizedBox(height: 12),
            ],
            Text(
              showSetup
                  ? 'Primera vinculación obligatoria: escanea el QR o copia la clave en Google Authenticator y escribe el código de 6 dígitos.'
                  : 'Abre tu app Google Authenticator e ingresa el código vigente de 6 dígitos para ${widget.correo}:',
              style: TextStyle(fontSize: 12.5, color: mutedColor),
            ),
            if (showSetup) ...[
              const SizedBox(height: 12),
              if (widget.qrUrl != null && widget.qrUrl!.isNotEmpty)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: primaryBlue.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Image.network(
                      widget.qrUrl!,
                      width: 156,
                      height: 156,
                      errorBuilder: (_, __, ___) => const SizedBox(
                        width: 156,
                        height: 84,
                        child: Center(
                          child: Text(
                            'Sin vista QR offline.\nUsa la clave Base32.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: softBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: primaryBlue.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LLAVE SECRETA BASE32 (SOLO UNA VEZ)',
                            style: TextStyle(
                              color: mutedColor,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          SelectableText(
                            widget.mfaSecret!,
                            style: TextStyle(
                              color: primaryBlue,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: widget.mfaSecret!),
                        );
                        if (!mounted) return;
                        setState(() => _copiedSecret = true);
                      },
                      icon: Icon(
                        _copiedSecret
                            ? Icons.check_circle_rounded
                            : Icons.copy_rounded,
                        color: _copiedSecret
                            ? const Color(0xFF059669)
                            : primaryBlue,
                        size: 20,
                      ),
                      tooltip: 'Copiar llave',
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: _otpCtrl,
              autofocus: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: 8,
              ),
              onSubmitted: (_) {
                if (!_verifying) _submit();
              },
              decoration: InputDecoration(
                counterText: '',
                hintText: '000000',
                hintStyle: TextStyle(
                  color: mutedColor.withValues(alpha: 0.45),
                  letterSpacing: 8,
                ),
                filled: true,
                fillColor: softBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.timer_outlined, size: 14, color: primaryBlue),
                const SizedBox(width: 6),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _secondsLeft / 30.0,
                      minHeight: 5,
                      backgroundColor: primaryBlue.withValues(alpha: 0.14),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _secondsLeft <= 6 ? Colors.orange : primaryBlue,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${_secondsLeft}s',
                  style: TextStyle(
                    color: _secondsLeft <= 6 ? Colors.orange : primaryBlue,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Protección anti fuerza bruta: máx. 5 intentos cada 10 min.',
              style: TextStyle(fontSize: 11, color: mutedColor),
            ),
            if (_errorMsg != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _errorMsg!,
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _verifying
              ? null
              : () {
                  Navigator.pop(context);
                  widget.onCancel?.call();
                },
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _verifying ? null : _submit,
          child: _verifying
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(showSetup ? 'Activar y Entrar' : 'Verificar y Entrar'),
        ),
      ],
    );
  }
}
