import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/server_config_dialog.dart';

/// Pantalla de Perfil & Seguridad MFA (Google Authenticator)
/// Incluye botón de Cerrar Sesión en la esquina superior derecha.
class ProfileTab extends StatefulWidget {
  final AppColors colors;
  final Map<String, dynamic> perfil;
  final VoidCallback onToggleTheme;
  final VoidCallback onLogout;
  final Future<void> Function() onProfileUpdated;
  final void Function(String msg, {bool isError}) onSnack;

  const ProfileTab({
    super.key,
    required this.colors,
    required this.perfil,
    required this.onToggleTheme,
    required this.onLogout,
    required this.onProfileUpdated,
    required this.onSnack,
  });

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _apellidosCtrl;
  final _passCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _saving = false;
  bool _controllersSynced = false;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController();
    _apellidosCtrl = TextEditingController();
    _syncControllers();
  }

  @override
  void didUpdateWidget(covariant ProfileTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_controllersSynced ||
        oldWidget.perfil['nombre_usuario'] != widget.perfil['nombre_usuario'] ||
        oldWidget.perfil['apellidos'] != widget.perfil['apellidos']) {
      _syncControllers();
    }
  }

  void _syncControllers() {
    final nombre = (widget.perfil['nombre_usuario'] ?? '').toString().trim();
    final apellidos = (widget.perfil['apellidos'] ?? '').toString().trim();
    if (nombre.isNotEmpty || apellidos.isNotEmpty) {
      _nombreCtrl.text = nombre;
      _apellidosCtrl.text = apellidos;
      _controllersSynced = true;
    } else {
      final full = (ApiService.currentUser['nombre'] ?? '').toString().trim();
      final parts = full.split(RegExp(r'\s+'));
      _nombreCtrl.text = parts.isNotEmpty ? parts.first : '';
      _apellidosCtrl.text = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidosCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardarPerfil() async {
    final nombre = _nombreCtrl.text.trim();
    final apellidos = _apellidosCtrl.text.trim();
    final pass = _passCtrl.text;

    if (nombre.isEmpty || apellidos.isEmpty) {
      widget.onSnack('Nombre y apellidos son obligatorios.', isError: true);
      return;
    }
    if (pass.isNotEmpty && pass.length < 8) {
      widget.onSnack('La nueva contraseña debe tener al menos 8 caracteres.',
          isError: true);
      return;
    }

    HapticFeedback.lightImpact();
    setState(() => _saving = true);
    final res = await ApiService.actualizarPerfil(
      nombre: nombre,
      apellidos: apellidos,
      nuevaContrasena: pass.isEmpty ? null : pass,
    );
    if (!mounted) return;
    setState(() => _saving = false);

    if (res['ok'] == true) {
      _passCtrl.clear();
      await widget.onProfileUpdated();
      widget.onSnack(
          (res['message'] ?? 'Perfil actualizado correctamente.').toString());
    } else {
      widget.onSnack(
        (res['error'] ?? 'No se pudo actualizar el perfil.').toString(),
        isError: true,
      );
    }
  }

  Future<void> _confirmarCerrarSesion() async {
    HapticFeedback.mediumImpact();
    final colors = widget.colors;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.logout_rounded, color: Colors.redAccent),
            const SizedBox(width: 8),
            Text(
              'Cerrar sesión',
              style: TextStyle(
                color: colors.text,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        content: Text(
          '¿Seguro que deseas salir de tu cuenta segura de SysMonitor IoT?',
          style: TextStyle(color: colors.muted, fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (confirmar == true) {
      widget.onLogout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final fullName = (widget.perfil['nombre_completo'] ??
            ApiService.currentUser['nombre'] ??
            'Usuario SysMonitor')
        .toString();
    final correo = (widget.perfil['correo_electronico'] ??
            ApiService.currentUser['correo'] ??
            '')
        .toString();
    final idRol = parseInt(
        widget.perfil['id_rol'] ?? ApiService.currentUser['id_rol'], 4);
    final empresa = (widget.perfil['nombre_empresa'] ??
            ApiService.currentUser['empresa'] ??
            'SysMonitor IoT')
        .toString();
    final secret = (widget.perfil['mfa_secret'] ?? 'JBSWY3DPEHPK3PXP')
        .toString();
    final qrUrl = (widget.perfil['mfa_qr_url'] ?? '').toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // BARRA SUPERIOR: Título a la izquierda y CERRAR SESIÓN en la esquina superior derecha
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Mi Perfil',
                style: TextStyle(
                  color: colors.text,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: widget.onToggleTheme,
                  icon: Icon(
                    colors.isDark
                        ? Icons.wb_sunny_rounded
                        : Icons.dark_mode_rounded,
                    color: colors.primaryBlue,
                    size: 20,
                  ),
                  tooltip: 'Cambiar tema',
                ),
                const SizedBox(width: 4),
                TextButton.icon(
                  onPressed: _confirmarCerrarSesion,
                  icon: const Icon(Icons.logout_rounded,
                      size: 17, color: Colors.redAccent),
                  label: const Text(
                    'Cerrar sesión',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.redAccent.withValues(alpha: 0.10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 16),

        // TARJETA DE IDENTIDAD CON INICIALES DINÁMICAS
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: colors.primaryBlue.withValues(alpha: 0.18),
            ),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: colors.isDark
                    ? const Color(0xFF1E3A8A)
                    : const Color(0xFFE0E7FF),
                child: Text(
                  initialsFromName(fullName),
                  style: TextStyle(
                    color: colors.isDark
                        ? const Color(0xFF93C5FD)
                        : colors.primaryBlue,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                fullName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                correo,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.primaryBlue,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                    decoration: BoxDecoration(
                      color: colors.primaryBlue.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      roleLabelFromId(idRol).toUpperCase(),
                      style: TextStyle(
                        color: colors.primaryBlue,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                    decoration: BoxDecoration(
                      color: colors.softBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      empresa,
                      style: TextStyle(
                        color: colors.muted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // FORMULARIO: ACTUALIZAR INFORMACIÓN Y CONTRASEÑA
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Actualizar Información y Contraseña',
                style: TextStyle(
                  color: colors.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              _buildField(
                label: 'NOMBRE(S)',
                controller: _nombreCtrl,
                icon: Icons.person_outline_rounded,
                hint: 'Tu nombre',
                colors: colors,
              ),
              const SizedBox(height: 12),
              _buildField(
                label: 'APELLIDOS',
                controller: _apellidosCtrl,
                icon: Icons.badge_outlined,
                hint: 'Tus apellidos',
                colors: colors,
              ),
              const SizedBox(height: 12),
              _buildField(
                label: 'NUEVA CONTRASEÑA (OPCIONAL)',
                controller: _passCtrl,
                icon: Icons.lock_outline_rounded,
                hint: 'Mínimo 8 caracteres',
                obscure: _obscurePass,
                colors: colors,
                suffix: IconButton(
                  icon: Icon(
                    _obscurePass
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: colors.muted,
                    size: 19,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePass = !_obscurePass),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _guardarPerfil,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.check_circle_outline_rounded,
                          size: 19),
                  label: Text(
                    _saving ? 'Guardando...' : 'Guardar Cambios',
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        if (!ApiService.kDemoSinMfa) ...[
          // TARJETA DE SEGURIDAD MFA (GOOGLE AUTHENTICATOR + QR)
          Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFF059669).withValues(alpha: 0.25),
            ),
          ),
          child: Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified_user_rounded,
                        size: 15, color: Color(0xFF059669)),
                    SizedBox(width: 6),
                    Text(
                      'MFA TOTP ACTIVO',
                      style: TextStyle(
                        color: Color(0xFF059669),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Llave Google Authenticator',
                style: TextStyle(
                  color: colors.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              if (qrUrl.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.border),
                  ),
                  child: Image.network(
                    qrUrl,
                    width: 156,
                    height: 156,
                    errorBuilder: (_, __, ___) => SizedBox(
                      width: 156,
                      height: 156,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.qr_code_2_rounded,
                              size: 64, color: colors.primaryBlue),
                          const SizedBox(height: 6),
                          Text(
                            'Usa el secreto Base32',
                            style: TextStyle(
                              color: colors.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: colors.softBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SECRETO BASE32',
                            style: TextStyle(
                              color: colors.muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            secret,
                            style: TextStyle(
                              color: colors.primaryBlue,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Clipboard.setData(ClipboardData(text: secret));
                        widget.onSnack('Secreto Base32 copiado al portapapeles.');
                      },
                      icon: Icon(Icons.copy_rounded,
                          size: 18, color: colors.primaryBlue),
                      tooltip: 'Copiar secreto',
                    ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
        ],

        // CONFIGURACIÓN DE IP DEL SERVIDOR (Wi-Fi Escuela / Casa / Emulador)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colors.softBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.wifi_tethering_rounded,
                    color: colors.primaryBlue, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Servidor API conectado',
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      ApiService.serverHost,
                      style: TextStyle(
                        color: colors.primaryBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: () async {
                  final updated = await ServerConfigDialog.show(context);
                  if (updated && mounted) {
                    setState(() {});
                    await widget.onProfileUpdated();
                    widget.onSnack(
                        'Servidor actualizado a ${ApiService.serverHost}');
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.primaryBlue,
                  side: BorderSide(
                    color: colors.primaryBlue.withValues(alpha: 0.45),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Cambiar IP',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    required AppColors colors,
    bool obscure = false,
    Widget? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: colors.muted,
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: colors.softBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscure,
            style: TextStyle(color: colors.text, fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: colors.muted.withValues(alpha: 0.7)),
              prefixIcon: Icon(icon, color: colors.muted, size: 19),
              suffixIcon: suffix,
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            ),
          ),
        ),
      ],
    );
  }
}
