import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';

class AlertsTab extends StatelessWidget {
  final AppColors colors;
  final List<Map<String, dynamic>> alertas;
  final bool soloActivas;
  final ValueChanged<bool> onToggleSoloActivas;
  final ValueChanged<int> onResolveAlert;

  const AlertsTab({
    super.key,
    required this.colors,
    required this.alertas,
    required this.soloActivas,
    required this.onToggleSoloActivas,
    required this.onResolveAlert,
  });

  @override
  Widget build(BuildContext context) {
    final activeCount =
        alertas.where((a) => parseInt(a['resuelta']) == 0).length;
    final filtered = soloActivas
        ? alertas.where((a) => parseInt(a['resuelta']) == 0).toList()
        : alertas;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Alertas en Vivo',
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '$activeCount incidentes pendientes de atención',
                    style: TextStyle(color: colors.muted, fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: colors.softBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _chipFilter('Activas', soloActivas, () {
                    HapticFeedback.lightImpact();
                    onToggleSoloActivas(true);
                  }),
                  _chipFilter('Todas', !soloActivas, () {
                    HapticFeedback.lightImpact();
                    onToggleSoloActivas(false);
                  }),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Icon(Icons.verified_rounded,
                    size: 44, color: Color(0xFF059669)),
                const SizedBox(height: 10),
                Text(
                  soloActivas
                      ? 'Sin alertas activas en este momento'
                      : 'No hay alertas registradas',
                  style: TextStyle(
                    color: colors.text,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Los sensores de temperatura, humedad, PDU y puertas operan en rango normal.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.muted, fontSize: 12),
                ),
              ],
            ),
          )
        else
          ...filtered.map((alerta) {
            final idAlerta = parseInt(alerta['id_alerta']);
            final resuelta = parseInt(alerta['resuelta']) == 1;
            final nivel = (alerta['nivel'] ?? 'warning').toString();
            final tipo = (alerta['tipo_alerta'] ?? 'ALERTA').toString();
            final color = resuelta
                ? const Color(0xFF059669)
                : nivel == 'critical'
                    ? Colors.redAccent
                    : Colors.orange;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: color.withValues(alpha: 0.28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          tipo.contains('PUERTA')
                              ? Icons.sensor_door_outlined
                              : Icons.warning_amber_rounded,
                          color: color,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (alerta['mensaje'] ?? 'Alerta detectada')
                                  .toString(),
                              style: TextStyle(
                                color: colors.text,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${alerta['codigo_rack'] ?? 'RACK'} • ${alerta['fecha_alerta'] ?? 'Reciente'}',
                              style: TextStyle(
                                color: colors.muted,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          resuelta ? 'RESUELTA' : nivel.toUpperCase(),
                          style: TextStyle(
                            color: color,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (!resuelta)
                        ElevatedButton.icon(
                          onPressed: () {
                            HapticFeedback.mediumImpact();
                            onResolveAlert(idAlerta);
                          },
                          icon: const Icon(Icons.check_rounded, size: 16),
                          label: const Text('Resolver',
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w700)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF059669),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _chipFilter(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? colors.card : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? colors.primaryBlue : colors.muted,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
