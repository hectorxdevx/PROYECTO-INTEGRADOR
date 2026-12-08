import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_cards.dart';

class CompanyTab extends StatelessWidget {
  final AppColors colors;
  final Map<String, dynamic> resumenEmpresa;
  final bool isSuperAdmin;
  final Map<String, dynamic> adminEmpresasData;
  final VoidCallback onToggleTheme;
  final ValueChanged<String> onUpgradePlan;
  final VoidCallback onAddCompany;
  final ValueChanged<String> onRequestEmail;
  final ValueChanged<Map<String, dynamic>> onPreviewEmail;
  final ValueChanged<Map<String, dynamic>>? onInspectCompany;
  final ValueChanged<Map<String, dynamic>>? onApproveSolicitud;

  const CompanyTab({
    super.key,
    required this.colors,
    required this.resumenEmpresa,
    this.isSuperAdmin = false,
    this.adminEmpresasData = const {},
    required this.onToggleTheme,
    required this.onUpgradePlan,
    required this.onAddCompany,
    required this.onRequestEmail,
    required this.onPreviewEmail,
    this.onInspectCompany,
    this.onApproveSolicitud,
  });

  @override
  Widget build(BuildContext context) {
    if (isSuperAdmin) {
      return _buildSuperAdminView(context);
    }
    return _buildRepresentanteView(context);
  }

  Widget _buildSuperAdminView(BuildContext context) {
    final empresas = (adminEmpresasData['empresas'] is List)
        ? List<Map<String, dynamic>>.from(
            (adminEmpresasData['empresas'] as List)
                .map((e) => Map<String, dynamic>.from(e as Map)))
        : <Map<String, dynamic>>[];
    final solicitudes = (adminEmpresasData['solicitudes'] is List)
        ? List<Map<String, dynamic>>.from(
            (adminEmpresasData['solicitudes'] as List)
                .map((e) => Map<String, dynamic>.from(e as Map)))
        : <Map<String, dynamic>>[];
    final correos = (adminEmpresasData['correos_enviados'] is List)
        ? List<Map<String, dynamic>>.from(
            (adminEmpresasData['correos_enviados'] as List)
                .map((e) => Map<String, dynamic>.from(e as Map)))
        : <Map<String, dynamic>>[];

    final pendientes = solicitudes
        .where((s) => (s['estado'] ?? 'pendiente').toString() == 'pendiente')
        .toList();
    final totalRacks = empresas.fold<int>(
      0,
      (sum, e) => sum + parseInt(e['total_racks']),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Encabezado SuperAdmin
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Empresas & Solicitudes',
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Panel SuperAdmin • Toca una empresa para ver sus racks',
                    style: TextStyle(color: colors.muted, fontSize: 11.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onAddCompany,
              icon: Icon(Icons.add_business_rounded,
                  color: colors.primaryBlue, size: 22),
              tooltip: 'Alta Empresa',
            ),
            IconButton(
              onPressed: onToggleTheme,
              icon: Icon(
                colors.isDark
                    ? Icons.wb_sunny_rounded
                    : Icons.dark_mode_rounded,
                color: colors.primaryBlue,
                size: 20,
              ),
              tooltip: 'Cambiar tema',
            ),
          ],
        ),
        const SizedBox(height: 12),

        // KPIs Globales
        Row(
          children: [
            _adminKpi('${empresas.length}', 'Empresas', colors.primaryBlue),
            const SizedBox(width: 8),
            _adminKpi('$totalRacks', 'Racks IoT', const Color(0xFF059669)),
            const SizedBox(width: 8),
            _adminKpi(
              '${pendientes.length}',
              'Pendientes',
              pendientes.isNotEmpty ? Colors.orange : colors.muted,
            ),
          ],
        ),

        const SizedBox(height: 18),

        // SECCIÓN 1: SOLICITUDES DE CORREOS INSTITUCIONALES
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Solicitudes de Correos',
              style: TextStyle(
                color: colors.text,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: (pendientes.isNotEmpty
                        ? Colors.orange
                        : const Color(0xFF059669))
                    .withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                pendientes.isNotEmpty
                    ? '${pendientes.length} por aprobar'
                    : 'Al día',
                style: TextStyle(
                  color: pendientes.isNotEmpty
                      ? Colors.orange
                      : const Color(0xFF059669),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (solicitudes.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'No hay solicitudes de correos institucionales registradas.',
              style: TextStyle(color: colors.muted, fontSize: 12.5),
            ),
          )
        else
          ...solicitudes.take(8).map((sol) {
            final estado = (sol['estado'] ?? 'pendiente').toString();
            final isPendiente = estado == 'pendiente';
            final rol = (sol['rol_solicitado'] ?? 'operador').toString();
            final empName =
                (sol['nombre_empresa'] ?? 'Empresa').toString();
            final nombreSol =
                '${sol['nombre'] ?? ''} ${sol['apellidos'] ?? ''}'.trim();

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isPendiente
                      ? Colors.orange.withValues(alpha: 0.35)
                      : colors.primaryBlue.withValues(alpha: 0.1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          nombreSol,
                          style: TextStyle(
                            color: colors.text,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: (isPendiente
                                  ? Colors.orange
                                  : const Color(0xFF059669))
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          isPendiente ? 'PENDIENTE' : 'APROBADA',
                          style: TextStyle(
                            color: isPendiente
                                ? Colors.orange
                                : const Color(0xFF059669),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$empName  •  ${rol == 'jefe_ti' ? 'Jefe de TI' : 'Operador'}',
                    style: TextStyle(
                      color: colors.primaryBlue,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (!isPendiente &&
                      (sol['correo_asignado'] ?? '').toString().isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      'Asignado: ${sol['correo_asignado']}',
                      style: TextStyle(color: colors.muted, fontSize: 11.5),
                    ),
                  ],
                  if (isPendiente && onApproveSolicitud != null) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          onApproveSolicitud!(sol);
                        },
                        icon: const Icon(Icons.check_circle_outline_rounded,
                            size: 17),
                        label: const Text(
                          'Aprobar y Emitir Correo',
                          style: TextStyle(
                              fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF059669),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),

        const SizedBox(height: 18),

        // SECCIÓN 2: EMPRESAS REGISTRADAS (CON ACCESO A SUS RACKS)
        Text(
          'Empresas Registradas (${empresas.length})',
          style: TextStyle(
            color: colors.text,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        if (empresas.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Aún no hay empresas registradas en el sistema.',
              style: TextStyle(color: colors.muted, fontSize: 12.5),
            ),
          )
        else
          ...empresas.map((emp) {
            final nombreEmp =
                (emp['nombre_empresa'] ?? 'Empresa').toString();
            final dominio = (emp['slug_dominio'] ?? '').toString();
            final plan = (emp['plan_suscripcion'] ?? 'corporate')
                .toString()
                .toUpperCase();
            final racksCount = parseInt(emp['total_racks']);
            final personalCount = parseInt(emp['total_personal']);

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: colors.card,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onInspectCompany?.call(emp);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: colors.primaryBlue.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colors.softBg,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(Icons.apartment_rounded,
                              color: colors.primaryBlue, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      nombreEmp,
                                      style: TextStyle(
                                        color: colors.text,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: colors.primaryBlue
                                          .withValues(alpha: 0.13),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      plan,
                                      style: TextStyle(
                                        color: colors.primaryBlue,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '@$dominio',
                                style: TextStyle(
                                  color: colors.primaryBlue,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '$racksCount Racks IoT  •  $personalCount Cuentas TI',
                                style: TextStyle(
                                    color: colors.muted, fontSize: 11.5),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(Icons.chevron_right_rounded,
                            color: colors.primaryBlue),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),

        const SizedBox(height: 18),

        // SECCIÓN 3: CORREOS SMTP AUDITABLES
        Text(
          'Correos SMTP Emitidos',
          style: TextStyle(
            color: colors.text,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        if (correos.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Sin correos emitidos en la bandeja global.',
              style: TextStyle(color: colors.muted, fontSize: 12.5),
            ),
          )
        else
          ...correos.take(5).map((mail) => _buildEmailTile(mail)),
      ],
    );
  }

  Widget _adminKpi(String value, String label, Color accent) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: accent,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: colors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailTile(Map<String, dynamic> mail) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            HapticFeedback.lightImpact();
            onPreviewEmail(mail);
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colors.softBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.mark_email_read_outlined,
                      color: colors.primaryBlue, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (mail['asunto'] ?? 'Notificación SMTP').toString(),
                        style: TextStyle(
                          color: colors.text,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Para: ${mail['destinatario'] ?? '—'}',
                        style: TextStyle(color: colors.muted, fontSize: 11.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: colors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRepresentanteView(BuildContext context) {
    final empresa = (resumenEmpresa['empresa'] is Map)
        ? Map<String, dynamic>.from(resumenEmpresa['empresa'] as Map)
        : <String, dynamic>{};
    final usoPlan = (resumenEmpresa['uso_plan'] is Map)
        ? Map<String, dynamic>.from(resumenEmpresa['uso_plan'] as Map)
        : <String, dynamic>{};
    final solicitudes = (resumenEmpresa['solicitudes'] is List)
        ? List<Map<String, dynamic>>.from(
            (resumenEmpresa['solicitudes'] as List)
                .map((e) => Map<String, dynamic>.from(e as Map)))
        : <Map<String, dynamic>>[];
    final correos = (resumenEmpresa['correos_enviados'] is List)
        ? List<Map<String, dynamic>>.from(
            (resumenEmpresa['correos_enviados'] as List)
                .map((e) => Map<String, dynamic>.from(e as Map)))
        : <Map<String, dynamic>>[];

    final nombreEmp =
        (empresa['nombre_empresa'] ?? 'Sin empresa asignada').toString();
    final dominio = (empresa['slug_dominio'] ?? 'empresa.sysmonitor.com')
        .toString();
    final rfc = (empresa['rfc_nit'] ?? '—').toString();
    final planSlug = (usoPlan['plan_suscripcion'] ?? 'corporate').toString();
    final planNombre = (usoPlan['nombre_plan'] ?? 'Corporate').toString();
    final costo = parseDouble(usoPlan['costo_mensual'], 149.0);
    final racksUsados = parseInt(usoPlan['racks_usados'], 1);
    final maxRacks = parseInt(usoPlan['max_racks'], 10);
    final cuentasUsadas = parseInt(usoPlan['cuentas_usadas'], 1);
    final maxCuentas = parseInt(usoPlan['max_cuentas'], 15);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Encabezado Empresa
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gestión B2B',
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    'Empresa, Plan SaaS y Correos Institucionales',
                    style: TextStyle(color: colors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onToggleTheme,
              icon: Icon(
                colors.isDark
                    ? Icons.wb_sunny_rounded
                    : Icons.dark_mode_rounded,
                color: colors.primaryBlue,
                size: 20,
              ),
              tooltip: 'Cambiar tema',
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Tarjeta Empresa + Plan B2B Activo
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: colors.primaryBlue.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nombreEmp,
                          style: TextStyle(
                            color: colors.text,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '@$dominio • RFC: $rfc',
                          style: TextStyle(
                            color: colors.primaryBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: colors.primaryBlue.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$planNombre \$${costo.toStringAsFixed(0)}/m',
                      style: TextStyle(
                        color: colors.primaryBlue,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              QuotaUsageBar(
                label: 'Racks IoT utilizados',
                used: racksUsados,
                max: maxRacks,
                colors: colors,
              ),
              const SizedBox(height: 12),
              QuotaUsageBar(
                label: 'Cuentas @$dominio',
                used: cuentasUsadas,
                max: maxCuentas,
                colors: colors,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        onUpgradePlan(planSlug);
                      },
                      icon: const Icon(Icons.upgrade_rounded, size: 17),
                      label: const Text('Cambiar Plan',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.primaryBlue,
                        side: BorderSide(
                          color: colors.primaryBlue.withValues(alpha: 0.45),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        onAddCompany();
                      },
                      icon: const Icon(Icons.add_business_rounded, size: 17),
                      label: const Text('Alta Empresa',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primaryBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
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

        const SizedBox(height: 18),

        // Sección Correos Institucionales
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Equipo Institucional',
              style: TextStyle(
                color: colors.text,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                onRequestEmail(dominio);
              },
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
              label: const Text(
                'Solicitar Correo',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (solicitudes.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Aún no has solicitado cuentas adicionales para Jefe de TI u Operadores.',
              style: TextStyle(color: colors.muted, fontSize: 12.5),
            ),
          )
        else
          ...solicitudes.take(6).map((sol) {
            final rol = (sol['rol_solicitado'] ?? 'operador').toString();
            final estado = (sol['estado'] ?? 'pendiente').toString();
            final correoAsig =
                (sol['correo_asignado'] ?? 'Por asignar...').toString();
            final passTemp = (sol['password_temporal'] ?? '').toString();
            final isAprobada = estado == 'aprobada';

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: colors.softBg,
                    child: Text(
                      initialsFromName(
                          '${sol['nombre'] ?? ''} ${sol['apellidos'] ?? ''}'),
                      style: TextStyle(
                        color: colors.primaryBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${sol['nombre'] ?? ''} ${sol['apellidos'] ?? ''}'
                              .trim(),
                          style: TextStyle(
                            color: colors.text,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          correoAsig,
                          style: TextStyle(
                            color: colors.primaryBlue,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (passTemp.isNotEmpty)
                          Text(
                            'Clave inicial: $passTemp',
                            style:
                                TextStyle(color: colors.muted, fontSize: 11),
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: (isAprobada
                                  ? const Color(0xFF059669)
                                  : Colors.orange)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          rol == 'jefe_ti' ? 'Jefe TI' : 'Operador',
                          style: TextStyle(
                            color: isAprobada
                                ? const Color(0xFF059669)
                                : Colors.orange,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),

        const SizedBox(height: 18),

        // Bandeja de Correos SMTP Emitidos
        Text(
          'Correos SMTP Emitidos',
          style: TextStyle(
            color: colors.text,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        if (correos.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Sin correos emitidos en la bandeja de auditoría.',
              style: TextStyle(color: colors.muted, fontSize: 12.5),
            ),
          )
        else
          ...correos.take(5).map((mail) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: colors.card,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onPreviewEmail(mail);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: colors.softBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.mark_email_read_outlined,
                              color: colors.primaryBlue, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (mail['asunto'] ?? 'Notificación SMTP')
                                    .toString(),
                                style: TextStyle(
                                  color: colors.text,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Para: ${mail['destinatario'] ?? '—'}',
                                style: TextStyle(
                                    color: colors.muted, fontSize: 11.5),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: colors.muted),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}
