import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';

/// Vista de inspección por empresa para SuperAdmin (rol 2):
/// al hacer tap en cualquier empresa muestra sus Racks IoT en vivo, Correos Activos y Bitácora.
class SuperAdminCompanySheet extends StatefulWidget {
  final AppColors colors;
  final Map<String, dynamic> empresa;

  const SuperAdminCompanySheet({
    super.key,
    required this.colors,
    required this.empresa,
  });

  static Future<void> show({
    required BuildContext context,
    required AppColors colors,
    required Map<String, dynamic> empresa,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SuperAdminCompanySheet(
        colors: colors,
        empresa: empresa,
      ),
    );
  }

  @override
  State<SuperAdminCompanySheet> createState() => _SuperAdminCompanySheetState();
}

class _SuperAdminCompanySheetState extends State<SuperAdminCompanySheet> {
  int _tabIndex = 0; // 0 = Racks IoT, 1 = Correos, 2 = Logs
  bool _loading = true;
  List<Map<String, dynamic>> _racks = [];
  List<Map<String, dynamic>> _cuentas = [];
  List<Map<String, dynamic>> _logs = [];

  int get _idEmpresa => parseInt(widget.empresa['id_empresa']);

  @override
  void initState() {
    super.initState();
    _cargarDetalles();
  }

  Future<void> _cargarDetalles() async {
    setState(() => _loading = true);
    final results = await Future.wait([
      ApiService.obtenerRacksDeEmpresa(_idEmpresa),
      ApiService.obtenerAuditoriaYPersonal(idEmpresa: _idEmpresa),
    ]);
    if (!mounted) return;

    final racksRes = results[0];
    final auditRes = results[1];

    setState(() {
      _racks = (racksRes['racks'] is List)
          ? List<Map<String, dynamic>>.from(
              (racksRes['racks'] as List)
                  .map((e) => Map<String, dynamic>.from(e as Map)))
          : <Map<String, dynamic>>[];
      _cuentas = (auditRes['cuentas_activas'] is List)
          ? List<Map<String, dynamic>>.from(
              (auditRes['cuentas_activas'] as List)
                  .map((e) => Map<String, dynamic>.from(e as Map)))
          : <Map<String, dynamic>>[];
      _logs = (auditRes['bitacora'] is List)
          ? List<Map<String, dynamic>>.from(
              (auditRes['bitacora'] as List)
                  .map((e) => Map<String, dynamic>.from(e as Map)))
          : <Map<String, dynamic>>[];
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final nombre =
        (widget.empresa['nombre_empresa'] ?? 'Empresa').toString();
    final dominio = (widget.empresa['slug_dominio'] ?? '').toString();
    final plan =
        (widget.empresa['plan_suscripcion'] ?? 'corporate').toString().toUpperCase();
    final rfc = (widget.empresa['rfc_nit'] ?? '—').toString();

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.55,
      maxChildSize: 0.96,
      builder: (_, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: colors.muted.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 14, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                nombre,
                                style: TextStyle(
                                  color: colors.text,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: colors.primaryBlue.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                plan,
                                style: TextStyle(
                                  color: colors.primaryBlue,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '@$dominio  •  RFC: $rfc',
                          style: TextStyle(color: colors.muted, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _cargarDetalles,
                    icon: Icon(Icons.refresh_rounded, color: colors.primaryBlue),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, color: colors.muted),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colors.softBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    _tabChip('Racks (${_racks.length})', 0, colors),
                    _tabChip('Correos (${_cuentas.length})', 1, colors),
                    _tabChip('Logs (${_logs.length})', 2, colors),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              )
            else
              Expanded(
                child: ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  children: _tabIndex == 0
                      ? _buildRacks(colors)
                      : _tabIndex == 1
                          ? _buildCuentas(colors)
                          : _buildLogs(colors),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _tabChip(String label, int idx, AppColors colors) {
    final active = _tabIndex == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabIndex = idx),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? colors.card : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: active ? colors.primaryBlue : colors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildRacks(AppColors colors) {
    if (_racks.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            'Esta empresa aún no tiene racks IoT registrados.',
            style: TextStyle(color: colors.muted, fontSize: 13),
          ),
        ),
      ];
    }

    return _racks.map((rack) {
      final lec = (rack['lectura'] is Map)
          ? Map<String, dynamic>.from(rack['lectura'] as Map)
          : <String, dynamic>{};
      final temp = parseDouble(lec['temperatura'], 22.0);
      final hum = parseDouble(lec['humedad'], 45.0);
      final kw = parseDouble(lec['consumo_kw'], 1.1);
      final abierta = parseInt(lec['puerta_abierta']) == 1;
      final estado = (rack['estado'] ?? 'online').toString();
      final statusColor = (abierta || estado == 'critical')
          ? Colors.redAccent
          : estado == 'warning'
              ? Colors.orange
              : const Color(0xFF059669);

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: statusColor.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: colors.primaryBlue.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    (rack['codigo_rack'] ?? 'RACK').toString(),
                    style: TextStyle(
                      color: colors.primaryBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    (rack['nombre_rack'] ?? '').toString(),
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    abierta
                        ? 'CRÍTICO'
                        : estado.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              (rack['ubicacion'] ?? 'Site Principal').toString(),
              style: TextStyle(color: colors.muted, fontSize: 11.5),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _metricPill('${temp.toStringAsFixed(1)} °C', 'Temp', colors),
                const SizedBox(width: 8),
                _metricPill('${hum.toStringAsFixed(0)} %', 'Hum', colors),
                const SizedBox(width: 8),
                _metricPill('${kw.toStringAsFixed(2)} kW', 'Energía', colors),
                const SizedBox(width: 8),
                _metricPill(
                  abierta ? 'Abierta' : 'Cerrada',
                  'Puerta',
                  colors,
                  alert: abierta,
                ),
              ],
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _metricPill(String val, String label, AppColors colors,
      {bool alert = false}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: alert
              ? Colors.redAccent.withValues(alpha: 0.12)
              : colors.softBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              val,
              style: TextStyle(
                color: alert ? Colors.redAccent : colors.text,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              label,
              style: TextStyle(color: colors.muted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildCuentas(AppColors colors) {
    if (_cuentas.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            'Sin cuentas registradas en esta empresa.',
            style: TextStyle(color: colors.muted, fontSize: 13),
          ),
        ),
      ];
    }

    return _cuentas.map((acc) {
      final nombre = (acc['nombre_completo'] ?? '').toString().trim();
      final correo = (acc['correo_electronico'] ?? '').toString();
      final idRol = parseInt(acc['id_rol'], 1);
      final mfaOn = acc['mfa_enabled'] == true || parseInt(acc['mfa_enabled']) == 1;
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
                initialsFromName(nombre.isEmpty ? correo : nombre),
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
                    nombre.isEmpty ? 'Usuario' : nombre,
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    correo,
                    style: TextStyle(
                      color: colors.primaryBlue,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  roleLabelFromId(idRol),
                  style: TextStyle(
                    color: colors.primaryBlue,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  mfaOn ? 'MFA activo' : 'MFA pend.',
                  style: TextStyle(
                    color: mfaOn ? const Color(0xFF059669) : Colors.orange,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildLogs(AppColors colors) {
    if (_logs.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            'Sin eventos recientes para esta empresa.',
            style: TextStyle(color: colors.muted, fontSize: 13),
          ),
        ),
      ];
    }

    return _logs.map((log) {
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  (log['tipo_evento'] ?? 'LOG').toString(),
                  style: TextStyle(
                    color: colors.primaryBlue,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  (log['fecha_evento'] ?? '').toString(),
                  style: TextStyle(color: colors.muted, fontSize: 10.5),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              (log['descripcion'] ?? '').toString(),
              style: TextStyle(
                color: colors.text,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${log['correo_electronico'] ?? 'Sistema'} • IP ${log['ip_origen'] ?? '—'}',
              style: TextStyle(color: colors.muted, fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      );
    }).toList();
  }
}
