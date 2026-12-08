import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_cards.dart';
import '../../widgets/thermal_chart.dart';

class HomeTab extends StatelessWidget {
  final AppColors colors;
  final List<Map<String, dynamic>> racks;
  final List<Map<String, dynamic>> alertas;
  final Map<String, dynamic> resumenEmpresa;
  final Map<String, dynamic> auditData;
  final int selectedRackIndex;
  final String selectedRange;
  final bool loading;
  final bool puedeGestionarRacks;
  final VoidCallback onToggleTheme;
  final ValueChanged<int> onSelectRack;
  final ValueChanged<String> onSelectRange;
  final VoidCallback onRefresh;
  final VoidCallback onOpenProfile;
  final VoidCallback? onOpenCompany;
  final VoidCallback onOpenAlerts;
  final VoidCallback onOpenBitacoraMfa;
  final VoidCallback? onOpenAudit;
  final ValueChanged<Map<String, dynamic>> onEditRack;
  final void Function(String msg, {bool isError}) onSnack;

  const HomeTab({
    super.key,
    required this.colors,
    required this.racks,
    required this.alertas,
    required this.resumenEmpresa,
    this.auditData = const {},
    required this.selectedRackIndex,
    required this.selectedRange,
    required this.loading,
    required this.puedeGestionarRacks,
    required this.onToggleTheme,
    required this.onSelectRack,
    required this.onSelectRange,
    required this.onRefresh,
    required this.onOpenProfile,
    this.onOpenCompany,
    required this.onOpenAlerts,
    required this.onOpenBitacoraMfa,
    this.onOpenAudit,
    required this.onEditRack,
    required this.onSnack,
  });

  @override
  Widget build(BuildContext context) {
    final safeIdx =
        racks.isNotEmpty ? selectedRackIndex.clamp(0, racks.length - 1) : 0;
    final rackActual = racks.isNotEmpty
        ? racks[safeIdx]
        : {
            'id_rack': 1,
            'codigo_rack': 'RACK-01',
            'nombre_rack': 'Rack 01 - Servidores Principales',
            'ubicacion': 'Site 1 - Pasillo Frío A',
            'estado': 'online',
            'temp_max': 27.0,
            'hum_max': 55.0,
            'kw_max': 2.5,
            'lectura': {
              'temperatura': 22.4,
              'humedad': 45.0,
              'consumo_kw': 1.20,
              'puerta_abierta': 0,
            }
          };

    final lectura = (rackActual['lectura'] is Map)
        ? Map<String, dynamic>.from(rackActual['lectura'] as Map)
        : <String, dynamic>{};
    final temp = parseDouble(lectura['temperatura'], 22.4);
    final hum = parseDouble(lectura['humedad'], 45.0);
    final kw = parseDouble(lectura['consumo_kw'], 1.20);
    final tempMax = parseDouble(rackActual['temp_max'], 27.0);
    final puertaAbierta = parseInt(lectura['puerta_abierta']) == 1;

    final usoPlan = (resumenEmpresa['uso_plan'] is Map)
        ? Map<String, dynamic>.from(resumenEmpresa['uso_plan'] as Map)
        : <String, dynamic>{};
    final planNombre = (usoPlan['nombre_plan'] ?? 'Corporate').toString();
    final empresaNombre = (ApiService.currentUser['empresa'] ??
            (resumenEmpresa['empresa'] is Map
                ? (resumenEmpresa['empresa'] as Map)['nombre_empresa']
                : null) ??
            'InfraOps')
        .toString();
    final fullName = (ApiService.currentUser['nombre'] ?? 'Usuario').toString();
    final firstName = fullName.trim().split(RegExp(r'\s+')).first;
    final idRol = parseInt(ApiService.currentUser['id_rol'], 4);
    final activeAlerts =
        alertas.where((a) => parseInt(a['resuelta']) == 0).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. HEADER SUPERIOR con Iniciales Dinámicas + Selector de Rack + Tema
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  onOpenProfile();
                },
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: colors.isDark
                          ? const Color(0xFF1E3A8A)
                          : const Color(0xFFE0E7FF),
                      child: Text(
                        initialsFromName(fullName),
                        style: TextStyle(
                          color: colors.isDark
                              ? const Color(0xFF93C5FD)
                              : colors.primaryBlue,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hola, $firstName',
                            style: TextStyle(
                              color: colors.text,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${roleLabelFromId(idRol)} • $empresaNombre',
                            style:
                                TextStyle(color: colors.muted, fontSize: 11.5),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                if (racks.isNotEmpty)
                  PopupMenuButton<int>(
                    onSelected: (index) {
                      HapticFeedback.lightImpact();
                      onSelectRack(index);
                    },
                    itemBuilder: (ctx) => List.generate(
                      racks.length,
                      (i) => PopupMenuItem(
                        value: i,
                        child: Text(
                          '${racks[i]['codigo_rack']} - ${racks[i]['nombre_rack']}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(
                        color: colors.softBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: puertaAbierta
                                  ? Colors.redAccent
                                  : colors.primaryBlue,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            rackActual['codigo_rack'].toString(),
                            style: TextStyle(
                              color: colors.text,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Icon(Icons.keyboard_arrow_down_rounded,
                              size: 16, color: colors.muted),
                        ],
                      ),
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
          ],
        ),

        const SizedBox(height: 14),

        // 2. PÍLDORA DE SINCRONIZACIÓN IOT + PLAN B2B
        Material(
          color: colors.softBg,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onOpenCompany == null
                ? null
                : () {
                    HapticFeedback.lightImpact();
                    onOpenCompany!();
                  },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.verified_user_rounded,
                            color: colors.primaryBlue, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${racks.length} Racks IoT • Plan $planNombre',
                            style: TextStyle(
                              color: colors.text,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: colors.primaryBlue.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      loading ? 'Sincronizando...' : 'En vivo',
                      style: TextStyle(
                        color: colors.primaryBlue,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // 3. BENTO GRID 2x2 DE SENSORES
        Row(
          children: [
            Expanded(
              child: BentoMetricCard(
                title: 'TEMPERATURA RACK',
                value: '${temp.toStringAsFixed(1)} °C',
                subtitle: 'Límite máx: ${tempMax.toStringAsFixed(1)} °C',
                icon: Icons.thermostat_rounded,
                accentColor:
                    temp > tempMax ? Colors.orange : colors.primaryBlue,
                colors: colors,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: BentoMetricCard(
                title: 'HUMEDAD RELATIVA',
                value: '${hum.toStringAsFixed(0)} %',
                subtitle: 'Óptimo ASHRAE (40-55%)',
                icon: Icons.water_drop_outlined,
                accentColor: const Color(0xFF0284C7),
                colors: colors,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: BentoMetricCard(
                title: 'CONSUMO ELÉCTRICO',
                value: '${kw.toStringAsFixed(2)} kW',
                subtitle: 'PDU 120.0 V • Estable',
                icon: Icons.bolt_rounded,
                accentColor: const Color(0xFFD97706),
                colors: colors,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: BentoMetricCard(
                title: 'PUERTA FÍSICA',
                value: puertaAbierta ? 'Abierta' : 'Cerrada',
                subtitle: puertaAbierta
                    ? '¡Alerta de intrusión!'
                    : '100% asegurada',
                icon: puertaAbierta
                    ? Icons.sensor_door_outlined
                    : Icons.lock_outline_rounded,
                accentColor: puertaAbierta
                    ? Colors.redAccent
                    : const Color(0xFF059669),
                colors: colors,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // 4. CURVA TÉRMICA
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color:
                    Colors.black.withValues(alpha: colors.isDark ? 0.18 : 0.03),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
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
                          'Curva Térmica (${rackActual['codigo_rack']})',
                          style: TextStyle(
                            color: colors.text,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Telemetría DHT22 / DS18B20',
                          style: TextStyle(color: colors.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: colors.softBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: ['1h', '24h', '7d'].map((r) {
                        final active = selectedRange == r;
                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            onSelectRange(r);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: active ? colors.card : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              r,
                              style: TextStyle(
                                color: active
                                    ? colors.primaryBlue
                                    : colors.muted,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 110,
                width: double.infinity,
                child: CustomPaint(
                  painter: ThermalChartPainter(color: colors.primaryBlue),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('08:00',
                      style: TextStyle(color: colors.muted, fontSize: 11)),
                  Text('12:00',
                      style: TextStyle(color: colors.muted, fontSize: 11)),
                  Text(
                    'Actual: ${temp.toStringAsFixed(1)} °C',
                    style: TextStyle(
                      color: colors.primaryBlue,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text('Ahora',
                      style: TextStyle(color: colors.muted, fontSize: 11)),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // 5. ACCIONES ESENCIALES
        Text(
          'ACCIONES ESENCIALES',
          style: TextStyle(
            color: colors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: QuickActionButton(
                icon: Icons.sync_rounded,
                label: 'Sondear IoT',
                colors: colors,
                onTap: () {
                  onRefresh();
                  onSnack('Telemetría sincronizada con la API REST.');
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: QuickActionButton(
                icon: Icons.tune_rounded,
                label: puedeGestionarRacks ? 'Umbrales TI' : 'Ver Límites',
                colors: colors,
                onTap: () {
                  if (puedeGestionarRacks) {
                    onEditRack(rackActual);
                  } else {
                    onSnack(
                      'Umbrales actuales: ${tempMax.toStringAsFixed(1)} °C / ${parseDouble(rackActual['hum_max'], 60).toStringAsFixed(0)}% / ${parseDouble(rackActual['kw_max'], 2.5).toStringAsFixed(1)} kW',
                    );
                  }
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: QuickActionButton(
                icon: puedeGestionarRacks && onOpenAudit != null
                    ? Icons.history_edu_rounded
                    : ApiService.kDemoSinMfa
                        ? Icons.notifications_active_outlined
                        : Icons.shield_outlined,
                label: puedeGestionarRacks && onOpenAudit != null
                    ? 'Bitácora'
                    : ApiService.kDemoSinMfa
                        ? 'Ver Alertas'
                        : 'Seguridad MFA',
                colors: colors,
                onTap: puedeGestionarRacks && onOpenAudit != null
                    ? onOpenAudit!
                    : ApiService.kDemoSinMfa
                        ? onOpenAlerts
                        : onOpenBitacoraMfa,
              ),
            ),
          ],
        ),

        if (puedeGestionarRacks && onOpenAudit != null) ...[
          const SizedBox(height: 18),
          _buildAuditPreviewCard(colors),
        ],

        const SizedBox(height: 20),

        // 6. ALERTAS RECIENTES
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Alertas Físicas Recientes',
              style: TextStyle(
                color: colors.text,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                onOpenAlerts();
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (activeAlerts.isNotEmpty
                          ? Colors.redAccent
                          : colors.primaryBlue)
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${activeAlerts.length} activas',
                  style: TextStyle(
                    color: activeAlerts.isNotEmpty
                        ? Colors.redAccent
                        : colors.primaryBlue,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (activeAlerts.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: Color(0xFF059669)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Todos los racks operan dentro de parámetros seguros.',
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ...activeAlerts.take(3).map((alerta) {
            final isCrit = (alerta['nivel'] ?? '') == 'critical';
            final tipo = (alerta['tipo_alerta'] ?? 'ALERTA').toString();
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: EventAlertTile(
                icon: tipo.contains('PUERTA')
                    ? Icons.sensor_door_outlined
                    : Icons.thermostat_rounded,
                title: (alerta['mensaje'] ?? 'Alerta física').toString(),
                subtitle:
                    '${alerta['codigo_rack'] ?? 'RACK'} • ${alerta['fecha_alerta'] ?? 'Reciente'}',
                accentColor: isCrit ? Colors.redAccent : Colors.orange,
                colors: colors,
                onTap: onOpenAlerts,
              ),
            );
          }),
      ],
    );
  }

  Widget _buildAuditPreviewCard(AppColors colors) {
    final logs = (auditData['bitacora'] is List)
        ? List<Map<String, dynamic>>.from(
            (auditData['bitacora'] as List)
                .map((e) => Map<String, dynamic>.from(e as Map)))
        : <Map<String, dynamic>>[];
    final cuentas = (auditData['cuentas_activas'] is List)
        ? List<Map<String, dynamic>>.from(
            (auditData['cuentas_activas'] as List)
                .map((e) => Map<String, dynamic>.from(e as Map)))
        : <Map<String, dynamic>>[];

    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          HapticFeedback.lightImpact();
          onOpenAudit?.call();
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: colors.primaryBlue.withValues(alpha: 0.16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: colors.softBg,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(Icons.fact_check_outlined,
                        color: colors.primaryBlue, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bitácora y Correos Institucionales',
                          style: TextStyle(
                            color: colors.text,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${logs.length} logs recientes • ${cuentas.length} correos activos',
                          style: TextStyle(color: colors.muted, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: colors.primaryBlue),
                ],
              ),
              if (logs.isNotEmpty) ...[
                const SizedBox(height: 12),
                ...logs.take(2).map((log) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: colors.primaryBlue.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              (log['tipo_evento'] ?? 'LOG').toString(),
                              style: TextStyle(
                                color: colors.primaryBlue,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              (log['descripcion'] ?? '').toString(),
                              style: TextStyle(
                                color: colors.text,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
