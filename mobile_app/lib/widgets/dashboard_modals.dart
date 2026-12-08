import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';

/// Modales interactivos del Dashboard B2B / IoT de SysMonitor.
class DashboardModals {
  static Future<void> openRackModal({
    required BuildContext context,
    required AppColors colors,
    Map<String, dynamic>? rackEditar,
    required Future<void> Function() onSaved,
    required void Function(String msg, {bool isError}) onSnack,
  }) async {
    final isEdit = rackEditar != null;
    final codigoCtrl = TextEditingController(
        text: isEdit ? (rackEditar['codigo_rack'] ?? '').toString() : '');
    final nombreCtrl = TextEditingController(
        text: isEdit ? (rackEditar['nombre_rack'] ?? '').toString() : '');
    final ubicacionCtrl = TextEditingController(
        text: isEdit
            ? (rackEditar['ubicacion'] ?? 'Site Principal').toString()
            : 'Site Principal');
    final tempCtrl = TextEditingController(
        text: isEdit
            ? parseDouble(rackEditar['temp_max'], 27.0).toStringAsFixed(1)
            : '27.0');
    final humCtrl = TextEditingController(
        text: isEdit
            ? parseDouble(rackEditar['hum_max'], 60.0).toStringAsFixed(0)
            : '60');
    final kwCtrl = TextEditingController(
        text: isEdit
            ? parseDouble(rackEditar['kw_max'], 2.5).toStringAsFixed(1)
            : '2.5');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          isEdit
              ? 'Umbrales (${rackEditar['codigo_rack']})'
              : 'Nuevo Rack IoT',
          style: TextStyle(
              color: colors.text, fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isEdit)
                _field(codigoCtrl, 'Código (ej. RACK-05)', colors),
              _field(nombreCtrl, 'Nombre del Rack', colors),
              _field(ubicacionCtrl, 'Ubicación física', colors),
              Row(
                children: [
                  Expanded(
                    child: _field(tempCtrl, 'Máx °C', colors,
                        keyboardType: TextInputType.number),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _field(humCtrl, 'Máx %H', colors,
                        keyboardType: TextInputType.number),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _field(kwCtrl, 'Máx kW', colors,
                        keyboardType: TextInputType.number),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final nombre = nombreCtrl.text.trim();
              if (nombre.isEmpty) {
                onSnack('Ingresa el nombre del rack.', isError: true);
                return;
              }
              final res = await ApiService.crearOActualizarRack(
                idRack: isEdit ? parseInt(rackEditar['id_rack']) : null,
                codigoRack: isEdit ? null : codigoCtrl.text.trim(),
                nombreRack: nombre,
                ubicacion: ubicacionCtrl.text.trim().isEmpty
                    ? 'Site Principal'
                    : ubicacionCtrl.text.trim(),
                tempMax: double.tryParse(tempCtrl.text.trim()) ?? 27.0,
                humMax: double.tryParse(humCtrl.text.trim()) ?? 60.0,
                kwMax: double.tryParse(kwCtrl.text.trim()) ?? 2.5,
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              if (res['ok'] == true) {
                await onSaved();
                onSnack(
                    (res['message'] ?? 'Rack guardado correctamente.').toString());
              } else {
                onSnack(
                  (res['error'] ?? 'No se pudo guardar el rack.').toString(),
                  isError: true,
                );
              }
            },
            child: Text(isEdit ? 'Guardar' : 'Crear Rack'),
          ),
        ],
      ),
    );
  }

  static Future<void> openSimulateEsp32Modal({
    required BuildContext context,
    required AppColors colors,
    required Map<String, dynamic> rack,
    required Future<void> Function() onSimulated,
    required void Function(String msg, {bool isError}) onSnack,
  }) async {
    final lectura = (rack['lectura'] is Map)
        ? Map<String, dynamic>.from(rack['lectura'] as Map)
        : <String, dynamic>{};
    double temp = parseDouble(lectura['temperatura'], 23.5);
    double hum = parseDouble(lectura['humedad'], 46.0);
    double kw = parseDouble(lectura['consumo_kw'], 1.25);
    bool puerta = parseInt(lectura['puerta_abierta']) == 1;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: colors.card,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text(
            'Simular ESP32 (${rack['codigo_rack']})',
            style: TextStyle(
                color: colors.text, fontSize: 17, fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Temperatura: ${temp.toStringAsFixed(1)} °C',
                  style: TextStyle(
                      color: colors.text, fontWeight: FontWeight.w700)),
              Slider(
                value: temp.clamp(15.0, 42.0),
                min: 15.0,
                max: 42.0,
                activeColor: colors.primaryBlue,
                onChanged: (v) => setModalState(() => temp = v),
              ),
              Text('Humedad: ${hum.toStringAsFixed(0)} %',
                  style: TextStyle(
                      color: colors.text, fontWeight: FontWeight.w700)),
              Slider(
                value: hum.clamp(20.0, 85.0),
                min: 20.0,
                max: 85.0,
                activeColor: const Color(0xFF0284C7),
                onChanged: (v) => setModalState(() => hum = v),
              ),
              Text('Consumo: ${kw.toStringAsFixed(2)} kW',
                  style: TextStyle(
                      color: colors.text, fontWeight: FontWeight.w700)),
              Slider(
                value: kw.clamp(0.3, 4.5),
                min: 0.3,
                max: 4.5,
                activeColor: const Color(0xFFD97706),
                onChanged: (v) => setModalState(() => kw = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Puerta física abierta',
                    style: TextStyle(color: colors.text, fontSize: 13.5)),
                value: puerta,
                activeColor: Colors.redAccent,
                onChanged: (v) => setModalState(() => puerta = v),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primaryBlue,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                HapticFeedback.mediumImpact();
                final res = await ApiService.simularTelemetria(
                  idRack: parseInt(rack['id_rack'], 1),
                  temperatura: double.parse(temp.toStringAsFixed(1)),
                  humedad: double.parse(hum.toStringAsFixed(1)),
                  consumoKw: double.parse(kw.toStringAsFixed(2)),
                  puertaAbierta: puerta ? 1 : 0,
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (res['ok'] == true) {
                  await onSimulated();
                  onSnack('Lectura ESP32 enviada y evaluada.');
                } else {
                  onSnack(
                    (res['error'] ?? 'No se pudo enviar la telemetría.')
                        .toString(),
                    isError: true,
                  );
                }
              },
              child: const Text('Enviar Lectura'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> openUpgradePlanModal({
    required BuildContext context,
    required AppColors colors,
    required String planActual,
    required Future<void> Function() onUpdated,
    required void Function(String msg, {bool isError}) onSnack,
  }) async {
    String selected = planActual;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: colors.card,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text(
            'Cambiar Plan B2B',
            style: TextStyle(
                color: colors.text, fontSize: 17, fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: ApiService.b2bPlans.entries.map((entry) {
              final key = entry.key;
              final plan = entry.value;
              final isSel = selected == key;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  setModalState(() => selected = key);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSel
                        ? colors.primaryBlue.withValues(alpha: 0.14)
                        : colors.softBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSel ? colors.primaryBlue : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            plan['nombre'].toString(),
                            style: TextStyle(
                              color: colors.text,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${plan['max_racks'] == 999 ? 'Racks ilimitados' : '${plan['max_racks']} Racks'} • ${plan['max_cuentas'] == 999 ? 'Cuentas ilimitadas' : '${plan['max_cuentas']} cuentas'}',
                            style:
                                TextStyle(color: colors.muted, fontSize: 11.5),
                          ),
                        ],
                      ),
                      Text(
                        '\$${(plan['precio'] as num).toStringAsFixed(0)}/m',
                        style: TextStyle(
                          color: colors.primaryBlue,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primaryBlue,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final res = await ApiService.cambiarPlanB2B(selected);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (res['ok'] == true) {
                  await onUpdated();
                  onSnack('Plan B2B actualizado a ${selected.toUpperCase()}.');
                } else {
                  onSnack(
                    (res['error'] ?? 'No se pudo cambiar el plan.').toString(),
                    isError: true,
                  );
                }
              },
              child: const Text('Aplicar Plan'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> openAddCompanyModal({
    required BuildContext context,
    required AppColors colors,
    required Future<void> Function() onCreated,
    required void Function(String msg, {bool isError}) onSnack,
  }) async {
    final nombreCtrl = TextEditingController();
    final rfcCtrl = TextEditingController();
    final slugCtrl = TextEditingController();
    final telCtrl = TextEditingController(text: '+52 999 000 0000');
    String plan = 'corporate';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: colors.card,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text(
            'Dar de Alta Empresa',
            style: TextStyle(
                color: colors.text, fontSize: 17, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(nombreCtrl, 'Razón Social / Empresa', colors),
                _field(rfcCtrl, 'RFC / ID Fiscal', colors),
                _field(slugCtrl, 'Subdominio (ej. miempresa)', colors),
                _field(telCtrl, 'Teléfono de contacto', colors),
                DropdownButtonFormField<String>(
                  value: plan,
                  dropdownColor: colors.card,
                  decoration: InputDecoration(
                    labelText: 'Plan B2B',
                    labelStyle: TextStyle(color: colors.muted),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'starter', child: Text('Starter (\$49/mes)')),
                    DropdownMenuItem(
                        value: 'corporate',
                        child: Text('Corporate (\$149/mes)')),
                    DropdownMenuItem(
                        value: 'enterprise',
                        child: Text('Enterprise (\$399/mes)')),
                  ],
                  onChanged: (v) => setModalState(() => plan = v ?? 'corporate'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primaryBlue,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (nombreCtrl.text.trim().isEmpty ||
                    rfcCtrl.text.trim().isEmpty ||
                    slugCtrl.text.trim().isEmpty) {
                  onSnack('Completa razón social, RFC y subdominio.',
                      isError: true);
                  return;
                }
                final res = await ApiService.registrarNuevaEmpresa(
                  nombreEmpresa: nombreCtrl.text.trim(),
                  rfcNit: rfcCtrl.text.trim(),
                  slugDominio: slugCtrl.text.trim(),
                  sector: 'Tecnología & DataCenter',
                  telefono: telCtrl.text.trim(),
                  plan: plan,
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (res['ok'] == true) {
                  await onCreated();
                  onSnack('Empresa creada y Jefe de TI aprovisionado.');
                } else {
                  onSnack(
                    (res['error'] ?? 'No se pudo registrar la empresa.')
                        .toString(),
                    isError: true,
                  );
                }
              },
              child: const Text('Registrar'),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> openRequestEmailModal({
    required BuildContext context,
    required AppColors colors,
    required String dominio,
    required Future<void> Function() onRequested,
    required void Function(String msg, {bool isError}) onSnack,
  }) async {
    final nombreCtrl = TextEditingController();
    final apellidosCtrl = TextEditingController();
    String rol = 'operador';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: colors.card,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text(
            'Solicitar Correo @$dominio',
            style: TextStyle(
                color: colors.text, fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(nombreCtrl, 'Nombre(s)', colors),
              _field(apellidosCtrl, 'Apellidos', colors),
              DropdownButtonFormField<String>(
                value: rol,
                dropdownColor: colors.card,
                decoration: InputDecoration(
                  labelText: 'Rol institucional',
                  labelStyle: TextStyle(color: colors.muted),
                ),
                items: const [
                  DropdownMenuItem(value: 'jefe_ti', child: Text('Jefe de TI')),
                  DropdownMenuItem(value: 'operador', child: Text('Operador')),
                ],
                onChanged: (v) => setModalState(() => rol = v ?? 'operador'),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primaryBlue,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (nombreCtrl.text.trim().isEmpty ||
                    apellidosCtrl.text.trim().isEmpty) {
                  onSnack('Ingresa nombre y apellidos.', isError: true);
                  return;
                }
                final res = await ApiService.solicitarCorreoInstitucional(
                  nombre: nombreCtrl.text.trim(),
                  apellidos: apellidosCtrl.text.trim(),
                  rolSolicitado: rol,
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (res['ok'] == true) {
                  await onRequested();
                  onSnack('Solicitud de correo institucional registrada.');
                } else {
                  onSnack(
                    (res['error'] ?? 'No se pudo enviar la solicitud.')
                        .toString(),
                    isError: true,
                  );
                }
              },
              child: const Text('Solicitar'),
            ),
          ],
        ),
      ),
    );
  }

  static void showEmailPreview({
    required BuildContext context,
    required AppColors colors,
    required Map<String, dynamic> mail,
  }) {
    final cuerpo = stripHtmlTags((mail['cuerpo_html'] ?? '').toString());
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          (mail['asunto'] ?? 'Correo SMTP').toString(),
          style: TextStyle(
              color: colors.text, fontSize: 16, fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Destinatario: ${mail['destinatario'] ?? '—'}',
                  style: TextStyle(
                      color: colors.primaryBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
              Text('Estado SMTP: ${mail['estado_smtp'] ?? 'enviado'}',
                  style: TextStyle(color: colors.muted, fontSize: 11.5)),
              const Divider(height: 20),
              Text(
                cuerpo.isEmpty ? 'Sin contenido adicional.' : cuerpo,
                style: TextStyle(color: colors.text, fontSize: 12.5),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cerrar')),
        ],
      ),
    );
  }

  static void showMfaDialog({
    required BuildContext context,
    required AppColors colors,
    required VoidCallback onOpenProfile,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            Icon(Icons.shield_rounded, color: colors.primaryBlue),
            const SizedBox(width: 8),
            Text(
              'Sesión Zero-Trust MFA',
              style: TextStyle(
                  color: colors.text,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800),
            ),
          ],
        ),
        content: Text(
          'Tu sesión está protegida con JWT firmado y verificación obligatoria de Google Authenticator (RFC 6238).\n\nPuedes ver tu QR y secreto Base32 en la pestaña de Perfil.',
          style: TextStyle(color: colors.muted, fontSize: 13),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cerrar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              onOpenProfile();
            },
            child: const Text('Ir a Mi Perfil'),
          ),
        ],
      ),
    );
  }

  /// Modal de Primer Acceso: recomienda cambiar la contraseña temporal inicial.
  /// Cuando el usuario la actualiza, `cambio_password_requerido` pasa a 0 en BD y no vuelve a mostrarse.
  static Future<void> openFirstAccessPasswordModal({
    required BuildContext context,
    required AppColors colors,
    required Map<String, dynamic> perfil,
    required Future<void> Function() onUpdated,
    required void Function(String msg, {bool isError}) onSnack,
  }) async {
    final pass1Ctrl = TextEditingController();
    final pass2Ctrl = TextEditingController();
    bool obscure1 = true;
    bool obscure2 = true;
    bool saving = false;
    String? errorMsg;

    final nombre = (perfil['nombre_usuario'] ??
            (ApiService.currentUser['nombre'] ?? 'Usuario')
                .toString()
                .split(' ')
                .first)
        .toString();
    final apellidos = (perfil['apellidos'] ??
            ((ApiService.currentUser['nombre'] ?? '')
                        .toString()
                        .split(' ')
                        .length >
                    1
                ? (ApiService.currentUser['nombre'] ?? '')
                    .toString()
                    .split(' ')
                    .sublist(1)
                    .join(' ')
                : 'Institucional'))
        .toString();

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: colors.card,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.key_rounded,
                    color: Colors.orange, size: 21),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Actualiza tu contraseña',
                  style: TextStyle(
                    color: colors.text,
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
                Text(
                  'Es tu primer acceso con contraseña temporal. Por seguridad Zero-Trust, te recomendamos crear una contraseña personal ahora. Al cambiarla, este aviso desaparecerá por completo.',
                  style: TextStyle(color: colors.muted, fontSize: 12.5),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: pass1Ctrl,
                  obscureText: obscure1,
                  style: TextStyle(color: colors.text, fontSize: 13.5),
                  decoration: InputDecoration(
                    labelText: 'Nueva contraseña (mín. 8 caracteres)',
                    labelStyle: TextStyle(color: colors.muted, fontSize: 12),
                    filled: true,
                    fillColor: colors.softBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscure1
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: colors.muted,
                        size: 19,
                      ),
                      onPressed: () =>
                          setModalState(() => obscure1 = !obscure1),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: pass2Ctrl,
                  obscureText: obscure2,
                  style: TextStyle(color: colors.text, fontSize: 13.5),
                  decoration: InputDecoration(
                    labelText: 'Confirmar nueva contraseña',
                    labelStyle: TextStyle(color: colors.muted, fontSize: 12),
                    filled: true,
                    fillColor: colors.softBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscure2
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: colors.muted,
                        size: 19,
                      ),
                      onPressed: () =>
                          setModalState(() => obscure2 = !obscure2),
                    ),
                  ),
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    errorMsg!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text('Más tarde'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: saving
                  ? null
                  : () async {
                      final p1 = pass1Ctrl.text.trim();
                      final p2 = pass2Ctrl.text.trim();
                      if (p1.length < 8) {
                        setModalState(() => errorMsg =
                            'La contraseña debe tener al menos 8 caracteres.');
                        return;
                      }
                      if (p1 != p2) {
                        setModalState(
                            () => errorMsg = 'Las contraseñas no coinciden.');
                        return;
                      }
                      setModalState(() {
                        saving = true;
                        errorMsg = null;
                      });
                      final res = await ApiService.actualizarPerfil(
                        nombre: nombre,
                        apellidos: apellidos,
                        nuevaContrasena: p1,
                      );
                      if (!ctx.mounted) return;
                      if (res['ok'] == true) {
                        Navigator.pop(ctx);
                        await onUpdated();
                        onSnack('Contraseña actualizada correctamente.');
                      } else {
                        setModalState(() {
                          saving = false;
                          errorMsg = (res['error'] ??
                                  'No se pudo actualizar la contraseña.')
                              .toString();
                        });
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Guardar contraseña'),
            ),
          ],
        ),
      ),
    );
  }

  /// SuperAdmin: Modal para aprobar una solicitud de correo institucional y emitir credenciales + SMTP.
  static Future<void> openApproveSolicitudModal({
    required BuildContext context,
    required AppColors colors,
    required Map<String, dynamic> solicitud,
    required Future<void> Function() onApproved,
    required void Function(String msg, {bool isError}) onSnack,
  }) async {
    final idSolicitud = parseInt(solicitud['id_solicitud']);
    final nombre = (solicitud['nombre'] ?? '').toString().trim();
    final apellidos = (solicitud['apellidos'] ?? '').toString().trim();
    final empresa = (solicitud['nombre_empresa'] ?? 'Empresa').toString();
    final dominio =
        (solicitud['slug_dominio'] ?? 'empresa.sysmonitor.com').toString();
    final rol = (solicitud['rol_solicitado'] ?? 'operador').toString();

    final slugUser =
        '${nombre.split(' ').first.toLowerCase()}.${apellidos.split(' ').first.toLowerCase()}'
            .replaceAll(RegExp(r'[^a-z0-9\.]'), '');
    final correoCtrl = TextEditingController(text: '$slugUser@$dominio');
    final passCtrl = TextEditingController();
    bool approving = false;
    String? errorMsg;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: colors.card,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text(
            'Aprobar Correo Institucional',
            style: TextStyle(
              color: colors.text,
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$nombre $apellidos • $empresa (${rol == 'jefe_ti' ? 'Jefe de TI' : 'Operador'})',
                  style: TextStyle(
                    color: colors.primaryBlue,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _field(correoCtrl, 'Correo institucional a asignar', colors,
                    keyboardType: TextInputType.emailAddress),
                _field(
                  passCtrl,
                  'Contraseña temporal (vacío = automática)',
                  colors,
                ),
                Text(
                  'Se enviará copia por SMTP al representante y se marcará cambio de contraseña en el primer acceso.',
                  style: TextStyle(color: colors.muted, fontSize: 11.5),
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorMsg!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: approving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
                foregroundColor: Colors.white,
              ),
              onPressed: approving
                  ? null
                  : () async {
                      setModalState(() {
                        approving = true;
                        errorMsg = null;
                      });
                      final res = await ApiService.aprobarSolicitudCorreo(
                        idSolicitud: idSolicitud,
                        correoPersonalizado: correoCtrl.text.trim(),
                        passwordTemporal: passCtrl.text.trim(),
                      );
                      if (!ctx.mounted) return;
                      if (res['ok'] == true) {
                        Navigator.pop(ctx);
                        await onApproved();
                        final creds =
                            (res['credenciales_institucionales'] is Map)
                                ? Map<String, dynamic>.from(
                                    res['credenciales_institucionales'] as Map)
                                : <String, dynamic>{};
                        onSnack(
                          'Emitido: ${creds['correo_institucional'] ?? correoCtrl.text.trim()} (Clave: ${creds['password_temporal'] ?? 'enviada'})',
                        );
                      } else {
                        setModalState(() {
                          approving = false;
                          errorMsg = (res['error'] ??
                                  'No se pudo aprobar la solicitud.')
                              .toString();
                        });
                      }
                    },
              child: approving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Aprobar y Emitir'),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _field(
    TextEditingController ctrl,
    String label,
    AppColors colors, {
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: ctrl,
        keyboardType: keyboardType,
        style: TextStyle(color: colors.text, fontSize: 13.5),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: colors.muted, fontSize: 12.5),
          filled: true,
          fillColor: colors.softBg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        ),
      ),
    );
  }
}
