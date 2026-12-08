import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';

/// Sheet interactivo para Jefe de TI (rol 4) y SuperAdmin (rol 2):
/// muestra la Bitácora de Logs en tiempo real y los Correos Institucionales Activos.
class AuditTeamSheet extends StatefulWidget {
  final AppColors colors;
  final int? idEmpresa;
  final String titulo;
  final Map<String, dynamic>? initialData;

  const AuditTeamSheet({
    super.key,
    required this.colors,
    this.idEmpresa,
    this.titulo = 'Bitácora y Correos Activos',
    this.initialData,
  });

  static Future<void> show({
    required BuildContext context,
    required AppColors colors,
    int? idEmpresa,
    String titulo = 'Bitácora y Correos Activos',
    Map<String, dynamic>? initialData,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AuditTeamSheet(
        colors: colors,
        idEmpresa: idEmpresa,
        titulo: titulo,
        initialData: initialData,
      ),
    );
  }

  @override
  State<AuditTeamSheet> createState() => _AuditTeamSheetState();
}

class _AuditTeamSheetState extends State<AuditTeamSheet> {
  int _selectedSubTab = 0; // 0 = Bitácora, 1 = Correos Activos
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _logs = [];
  List<Map<String, dynamic>> _cuentas = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null && widget.initialData!['ok'] == true) {
      _applyData(widget.initialData!);
      _loading = false;
    }
    _refresh();
  }

  void _applyData(Map<String, dynamic> data) {
    _logs = (data['bitacora'] is List)
        ? List<Map<String, dynamic>>.from(
            (data['bitacora'] as List)
                .map((e) => Map<String, dynamic>.from(e as Map)))
        : <Map<String, dynamic>>[];
    _cuentas = (data['cuentas_activas'] is List)
        ? List<Map<String, dynamic>>.from(
            (data['cuentas_activas'] as List)
                .map((e) => Map<String, dynamic>.from(e as Map)))
        : <Map<String, dynamic>>[];
  }

  Future<void> _refresh() async {
    final data =
        await ApiService.obtenerAuditoriaYPersonal(idEmpresa: widget.idEmpresa);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (data['ok'] == true) {
        _error = null;
        _applyData(data);
      } else {
        _error = data['error']?.toString();
      }
    });
  }

  Color _eventColor(String tipo) {
    final t = tipo.toUpperCase();
    if (t.contains('FAIL') || t.contains('LOCKOUT') || t.contains('ERROR')) {
      return Colors.redAccent;
    }
    if (t.contains('MFA') || t.contains('PASSWORD') || t.contains('APROBAR')) {
      return const Color(0xFF059669);
    }
    if (t.contains('RACK') || t.contains('UMBRAL')) {
      return Colors.orange;
    }
    return widget.colors.primaryBlue;
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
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
                        Text(
                          widget.titulo,
                          style: TextStyle(
                            color: colors.text,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '${_logs.length} eventos registrados • ${_cuentas.length} cuentas activas',
                          style: TextStyle(color: colors.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _refresh,
                    icon: Icon(Icons.refresh_rounded, color: colors.primaryBlue),
                    tooltip: 'Actualizar',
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
                    _tabChip('Bitácora de Logs (${_logs.length})', 0, colors),
                    _tabChip('Correos Activos (${_cuentas.length})', 1, colors),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null && _logs.isEmpty && _cuentas.isEmpty)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  children: _selectedSubTab == 0
                      ? _buildLogsList(colors)
                      : _buildCuentasList(colors),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _tabChip(String label, int idx, AppColors colors) {
    final active = _selectedSubTab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedSubTab = idx),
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

  List<Widget> _buildLogsList(AppColors colors) {
    if (_logs.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            'Aún no hay eventos registrados en la bitácora.',
            style: TextStyle(color: colors.muted, fontSize: 13),
          ),
        ),
      ];
    }

    return _logs.map((log) {
      final tipo = (log['tipo_evento'] ?? 'EVENTO').toString();
      final desc = (log['descripcion'] ?? '').toString();
      final correo = (log['correo_electronico'] ?? 'Sistema').toString();
      final ip = (log['ip_origen'] ?? '—').toString();
      final fecha = (log['fecha_evento'] ?? '').toString();
      final accent = _eventColor(tipo);

      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withValues(alpha: 0.2)),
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
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    tipo,
                    style: TextStyle(
                      color: accent,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  fecha,
                  style: TextStyle(color: colors.muted, fontSize: 10.5),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              desc,
              style: TextStyle(
                color: colors.text,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '$correo  •  IP: $ip',
              style: TextStyle(color: colors.muted, fontSize: 11.5),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildCuentasList(AppColors colors) {
    if (_cuentas.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            'No hay correos institucionales registrados.',
            style: TextStyle(color: colors.muted, fontSize: 13),
          ),
        ),
      ];
    }

    return _cuentas.map((acc) {
      final nombre = (acc['nombre_completo'] ??
              '${acc['nombre_usuario'] ?? ''} ${acc['apellidos'] ?? ''}')
          .toString()
          .trim();
      final correo = (acc['correo_electronico'] ?? '').toString();
      final idRol = parseInt(acc['id_rol'], 1);
      final mfaOn = acc['mfa_enabled'] == true || parseInt(acc['mfa_enabled']) == 1;
      final empresa = (acc['nombre_empresa'] ?? '').toString();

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
              radius: 20,
              backgroundColor: colors.softBg,
              child: Text(
                initialsFromName(nombre.isEmpty ? correo : nombre),
                style: TextStyle(
                  color: colors.primaryBlue,
                  fontSize: 12.5,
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
                  if (empresa.isNotEmpty)
                    Text(
                      empresa,
                      style: TextStyle(color: colors.muted, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: colors.primaryBlue.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    roleLabelFromId(idRol),
                    style: TextStyle(
                      color: colors.primaryBlue,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      mfaOn
                          ? Icons.verified_user_rounded
                          : Icons.shield_outlined,
                      size: 13,
                      color: mfaOn ? const Color(0xFF059669) : Colors.orange,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      mfaOn ? 'MFA' : 'Pend.',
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
          ],
        ),
      );
    }).toList();
  }
}
