import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_cards.dart';

class RacksTab extends StatelessWidget {
  final AppColors colors;
  final List<Map<String, dynamic>> racks;
  final bool puedeGestionarRacks;
  final VoidCallback onCreateRack;
  final ValueChanged<Map<String, dynamic>> onEditRack;
  final ValueChanged<Map<String, dynamic>> onSimulateEsp32;

  const RacksTab({
    super.key,
    required this.colors,
    required this.racks,
    required this.puedeGestionarRacks,
    required this.onCreateRack,
    required this.onEditRack,
    required this.onSimulateEsp32,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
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
                    'Racks IoT',
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    '${racks.length} nodos monitoreados en tu institución',
                    style: TextStyle(color: colors.muted, fontSize: 12.5),
                  ),
                ],
              ),
            ),
            if (puedeGestionarRacks)
              ElevatedButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onCreateRack();
                },
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'Nuevo Rack',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (racks.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(Icons.dns_outlined, size: 42, color: colors.muted),
                const SizedBox(height: 10),
                Text(
                  'No hay racks registrados todavía',
                  style: TextStyle(
                    color: colors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          )
        else
          ...racks.map((rack) {
            final lectura = (rack['lectura'] is Map)
                ? Map<String, dynamic>.from(rack['lectura'] as Map)
                : <String, dynamic>{};
            final temp = parseDouble(lectura['temperatura'], 22.0);
            final hum = parseDouble(lectura['humedad'], 45.0);
            final kw = parseDouble(lectura['consumo_kw'], 1.1);
            final puerta = parseInt(lectura['puerta_abierta']) == 1;
            final estado = (rack['estado'] ?? 'online').toString();
            final statusColor = estado == 'critical' || puerta
                ? Colors.redAccent
                : estado == 'warning'
                    ? Colors.orange
                    : const Color(0xFF059669);

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: statusColor.withValues(alpha: 0.25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black
                        .withValues(alpha: colors.isDark ? 0.18 : 0.03),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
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
                              '${rack['codigo_rack']} • ${rack['nombre_rack']}',
                              style: TextStyle(
                                color: colors.text,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              (rack['ubicacion'] ?? 'Site Principal')
                                  .toString(),
                              style:
                                  TextStyle(color: colors.muted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          estado.toUpperCase(),
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      SensorMiniChip(
                        icon: Icons.thermostat_rounded,
                        label: '${temp.toStringAsFixed(1)} °C',
                        color: temp > parseDouble(rack['temp_max'], 27.0)
                            ? Colors.orange
                            : colors.primaryBlue,
                        softBg: colors.softBg,
                      ),
                      SensorMiniChip(
                        icon: Icons.water_drop_outlined,
                        label: '${hum.toStringAsFixed(0)}%',
                        color: const Color(0xFF0284C7),
                        softBg: colors.softBg,
                      ),
                      SensorMiniChip(
                        icon: Icons.bolt_rounded,
                        label: '${kw.toStringAsFixed(2)} kW',
                        color: const Color(0xFFD97706),
                        softBg: colors.softBg,
                      ),
                      SensorMiniChip(
                        icon: puerta
                            ? Icons.sensor_door_outlined
                            : Icons.lock_outline_rounded,
                        label: puerta ? 'Abierta' : 'Cerrada',
                        color: puerta
                            ? Colors.redAccent
                            : const Color(0xFF059669),
                        softBg: colors.softBg,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (puedeGestionarRacks)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              onEditRack(rack);
                            },
                            icon: const Icon(Icons.tune_rounded, size: 16),
                            label: const Text('Umbrales',
                                style: TextStyle(fontSize: 12.5)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.primaryBlue,
                              side: BorderSide(
                                color:
                                    colors.primaryBlue.withValues(alpha: 0.4),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      if (puedeGestionarRacks) const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            onSimulateEsp32(rack);
                          },
                          icon: const Icon(Icons.memory_rounded, size: 16),
                          label: const Text('Simular ESP32',
                              style: TextStyle(fontSize: 12.5)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.softBg,
                            foregroundColor: colors.text,
                            elevation: 0,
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
            );
          }),
      ],
    );
  }
}
