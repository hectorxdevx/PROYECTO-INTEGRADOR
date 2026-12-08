import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../widgets/mfa_verify_dialog.dart';
import '../widgets/server_config_dialog.dart';

/// Bandera de desarrollo: muestra el panel desplegable de cuentas de prueba solo en modo debug.
/// En compilaciones finales de producción (`--release`), `kDebugMode` es `false` y se oculta automáticamente.
const bool _kEnableDemoAccounts = kDebugMode;

/// PANTALLA 3: Réplica fiel de "SysMonitor - Iniciar Sesión (Minimalist Blue)" (Google Stitch Imagen 3)
/// Conecta con la API REST e incluye verificación obligatoria de Google Authenticator (6 dígitos).
class LoginScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const LoginScreen({super.key, required this.onToggleTheme});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl =
      TextEditingController(text: 'alex.vargas@infraops.sysmonitor.com');
  final _passCtrl = TextEditingController(text: 'InfraOps2026!');
  bool _obscurePass = true;
  bool _rememberDevice = true;
  bool _loading = false;
  bool _showDemoAccounts = ApiService.kDemoSinMfa;

  static const List<Map<String, String>> _demoAccounts = [
    {
      'rol': 'SuperAdmin',
      'nivel': 'Control total (5 pestañas)',
      'correo': 'admin@sysmonitor.com',
      'pass': 'Admin123!',
    },
    {
      'rol': 'Jefe de TI',
      'nivel': 'Racks, umbrales y alertas',
      'correo': 'alex.vargas@infraops.sysmonitor.com',
      'pass': 'InfraOps2026!',
    },
    {
      'rol': 'Operador',
      'nivel': 'Monitoreo y alertas en vivo',
      'correo': 'elena.torres@infraops.sysmonitor.com',
      'pass': 'InfraOps2026!',
    },
    {
      'rol': 'Representante',
      'nivel': 'Empresa, Plan B2B y SMTP',
      'correo': 'carlos.mendoza@gmail.com',
      'pass': 'Rep12345!',
    },
  ];

  void _fillDemoAccount(Map<String, String> acc) {
    HapticFeedback.lightImpact();
    setState(() {
      _emailCtrl.text = acc['correo']!;
      _passCtrl.text = acc['pass']!;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Credenciales de ${acc['rol']} cargadas. Pulsa Ingresar.'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _iniciarSesionConMfa() async {
    setState(() => _loading = true);
    final correo = _emailCtrl.text.trim();
    final res = await ApiService.loginInstitucional(
      correo,
      _passCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (res['ok'] == true) {
      if (ApiService.kDemoSinMfa) {
        Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (_) => false);
      } else {
        await _abrirDialogoMfa(res, correo);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['error']?.toString() ?? 'Credenciales inválidas'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _abrirDialogoMfa(Map<String, dynamic> res, String correo) async {
    await MfaVerifyDialog.show(
      context: context,
      correo: correo,
      mfaSetupRequired: res['mfa_setup_required'] == true,
      qrUrl: res['mfa_setup_qr_url']?.toString(),
      mfaSecret: res['mfa_secret']?.toString(),
      onVerified: () {
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (_) => false);
      },
    );
  }

  Future<void> _iniciarOAuth(String provider) async {
    final emailCtrl = TextEditingController();
    final nombreCtrl = TextEditingController(text: 'Carlos');
    final apellidosCtrl = TextEditingController(text: 'Mendoza');
    final primaryBlue = const Color(0xFF0038A8);
    final label = provider == 'microsoft' ? 'Microsoft' : 'Google';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'Continuar con $label OAuth 2.0',
          style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                ApiService.kDemoSinMfa
                    ? 'Ingresa el correo de tu cuenta $label para autenticarte como Representante en modo prueba.'
                    : 'Ingresa el correo de tu cuenta $label para autenticarte como Representante. Luego deberás validar tu código de Google Authenticator.',
                style: const TextStyle(fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Correo $label',
                  hintText: 'representante@empresa.com',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: nombreCtrl,
                      decoration: InputDecoration(
                        labelText: 'Nombre',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: apellidosCtrl,
                      decoration: InputDecoration(
                        labelText: 'Apellidos',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryBlue,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final correo = emailCtrl.text.trim();
    if (correo.isEmpty || !correo.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa un correo electrónico válido.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _loading = true);
    final res = await ApiService.loginOAuth(
      provider: provider,
      correo: correo,
      nombre: nombreCtrl.text.trim(),
      apellidos: apellidosCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (res['ok'] == true) {
      if (ApiService.kDemoSinMfa) {
        Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (_) => false);
      } else {
        await _abrirDialogoMfa(res, correo);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['error']?.toString() ?? 'Error al iniciar OAuth.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF090D16) : const Color(0xFFF8FAFC);
    final cardColor = isDark ? const Color(0xFF111827) : Colors.white;
    final inputBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF3F6FC);
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final mutedColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final primaryBlue = const Color(0xFF0038A8);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Barra Superior idéntica a la Imagen 3 de Google Stitch
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            } else {
                              Navigator.pushReplacementNamed(context, '/');
                            }
                          },
                          icon: Icon(Icons.arrow_back_rounded, color: textColor),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'INICIAR SESION',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () async {
                          final changed =
                              await ServerConfigDialog.show(context);
                          if (changed && mounted) setState(() {});
                        },
                        icon: Icon(
                          Icons.wifi_tethering_rounded,
                          color: primaryBlue,
                          size: 21,
                        ),
                        tooltip: 'Configurar IP del Servidor',
                      ),
                      IconButton(
                        onPressed: widget.onToggleTheme,
                        icon: Icon(
                          isDark
                              ? Icons.wb_sunny_rounded
                              : Icons.dark_mode_rounded,
                          color: primaryBlue,
                        ),
                      ),
                      GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, '/register'),
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: primaryBlue,
                          child: const Icon(Icons.person_outline_rounded,
                              color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Squircle azul claro con ícono de Servidor (Imagen 3 de Stitch)
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E7FF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.dns_outlined, color: primaryBlue, size: 28),
              ),

              const SizedBox(height: 18),

              Text(
                'Iniciar Sesión',
                style: TextStyle(
                  color: textColor,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Accede a tu consola centralizada de SysMonitor',
                style: TextStyle(color: mutedColor, fontSize: 14),
              ),

              const SizedBox(height: 22),

              // Tarjeta Blanca de Login Corporativo (Imagen 3 de Stitch)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Correo corporativo',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: inputBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: TextField(
                        controller: _emailCtrl,
                        style: TextStyle(color: textColor, fontSize: 14.5),
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.mail_outline_rounded,
                              color: mutedColor, size: 20),
                          hintText: 'alex.vargas@infraops.cloud',
                          hintStyle: TextStyle(color: mutedColor),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 14),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Contraseña',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_kEnableDemoAccounts)
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              setState(
                                () => _showDemoAccounts = !_showDemoAccounts,
                              );
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.key_rounded,
                                  size: 14,
                                  color: primaryBlue,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Cuentas de prueba',
                                  style: TextStyle(
                                    color: primaryBlue,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Icon(
                                  _showDemoAccounts
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  size: 16,
                                  color: primaryBlue,
                                ),
                              ],
                            ),
                          )
                        else
                          Text(
                            '¿Olvidaste tu contraseña?',
                            style: TextStyle(
                              color: primaryBlue,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: inputBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: TextField(
                        controller: _passCtrl,
                        obscureText: _obscurePass,
                        style: TextStyle(color: textColor, fontSize: 14.5),
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.lock_outline_rounded,
                              color: mutedColor, size: 20),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePass
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: mutedColor,
                              size: 20,
                            ),
                            onPressed: () =>
                                setState(() => _obscurePass = !_obscurePass),
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 14),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Checkbox(
                          value: _rememberDevice,
                          activeColor: primaryBlue,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5)),
                          onChanged: (v) =>
                              setState(() => _rememberDevice = v ?? true),
                        ),
                        Text(
                          'Recordar en este dispositivo',
                          style: TextStyle(color: textColor, fontSize: 13),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _iniciarSesionConMfa,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBlue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2.5),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Ingresar',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward_rounded, size: 19),
                                ],
                              ),
                      ),
                    ),

                    // Panel desplegable de Cuentas de Prueba (solo modo desarrollo/debug)
                    if (_kEnableDemoAccounts && _showDemoAccounts) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: inputBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: primaryBlue.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'ACCESOS DE PRUEBA (4 ROLES)',
                                  style: TextStyle(
                                    color: primaryBlue,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    ApiService.kDemoSinMfa
                                        ? 'MODO SIN MFA'
                                        : 'SOLO DEBUG',
                                    style: const TextStyle(
                                      color: Colors.orange,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ..._demoAccounts.map((acc) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Material(
                                  color: cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () => _fillDemoAccount(acc),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 11, vertical: 9),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Text(
                                                      acc['rol']!,
                                                      style: TextStyle(
                                                        color: textColor,
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: Text(
                                                        '• ${acc['nivel']}',
                                                        style: TextStyle(
                                                          color: mutedColor,
                                                          fontSize: 10.5,
                                                        ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${acc['correo']}  |  ${acc['pass']}',
                                                  style: TextStyle(
                                                    color: primaryBlue,
                                                    fontSize: 10.8,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Icon(
                                            Icons.touch_app_rounded,
                                            size: 16,
                                            color: primaryBlue,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Divisor "O CONTINÚA CON" (Imagen 3 de Stitch)
              Row(
                children: [
                  Expanded(
                      child: Divider(color: mutedColor.withValues(alpha: 0.25))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Text(
                      'O CONTINÚA CON',
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  Expanded(
                      child: Divider(color: mutedColor.withValues(alpha: 0.25))),
                ],
              ),

              const SizedBox(height: 18),

              // Botones Google y Microsoft (OAuth 2.0 + MFA real)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          _loading ? null : () => _iniciarOAuth('google'),
                      icon: const Icon(Icons.cloud_outlined,
                          color: Color(0xFF1D58E8), size: 20),
                      label: Text(
                        'Google',
                        style: TextStyle(
                            color: textColor, fontWeight: FontWeight.w700),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: cardColor,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(
                            color: mutedColor.withValues(alpha: 0.2)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          _loading ? null : () => _iniciarOAuth('microsoft'),
                      icon: Icon(Icons.business_rounded,
                          color: primaryBlue, size: 20),
                      label: Text(
                        'Microsoft',
                        style: TextStyle(
                            color: textColor, fontWeight: FontWeight.w700),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: cardColor,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(
                            color: mutedColor.withValues(alpha: 0.2)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Sello inferior en píldora
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: inputBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock_rounded, size: 14, color: mutedColor),
                      const SizedBox(width: 6),
                      Text(
                        'Conexión cifrada de extremo a extremo',
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: GestureDetector(
                  onTap: () async {
                    final changed = await ServerConfigDialog.show(context);
                    if (changed && mounted) setState(() {});
                  },
                  child: Text(
                    ApiService.kDemoSinMfa
                        ? 'Modo Prueba Standalone (Sin MFA • Offline)'
                        : 'Servidor API: ${ApiService.serverHost}  •  Cambiar IP',
                    style: TextStyle(
                      color: primaryBlue,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
