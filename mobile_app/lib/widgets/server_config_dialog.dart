import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';

/// Diálogo interactivo para cambiar la IP del servidor XAMPP/Apache en vivo
/// (útil al cambiar de red Wi-Fi en la escuela, casa o emulador sin recompilar el APK).
class ServerConfigDialog {
  static Future<bool> show(BuildContext context) async {
    final colors = AppColors.of(context);
    final ctrl = TextEditingController(text: ApiService.serverHost);
    bool testing = false;
    String? testMsg;
    bool testOk = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          Widget presetChip(String label, String host) {
            return ActionChip(
              label: Text(
                label,
                style: TextStyle(
                  color: colors.primaryBlue,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              backgroundColor: colors.softBg,
              side: BorderSide(
                color: colors.primaryBlue.withValues(alpha: 0.25),
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                ctrl.text = host;
                setModalState(() => testMsg = null);
              },
            );
          }

          return AlertDialog(
            backgroundColor: colors.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            title: Row(
              children: [
                Icon(Icons.wifi_tethering_rounded, color: colors.primaryBlue),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Servidor API (XAMPP)',
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 17,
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
                    'Ingresa la IPv4 Wi-Fi de tu laptop (ejecuta ipconfig en Windows) para conectar con Apache y MariaDB:',
                    style: TextStyle(color: colors.muted, fontSize: 12.5),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ctrl,
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      labelText: 'IP o Host (ej. 192.168.1.74)',
                      labelStyle: TextStyle(color: colors.muted, fontSize: 12.5),
                      prefixIcon: Icon(Icons.dns_outlined,
                          color: colors.primaryBlue, size: 19),
                      filled: true,
                      fillColor: colors.softBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'ATAJOS RÁPIDOS',
                    style: TextStyle(
                      color: colors.muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      presetChip('Wi-Fi (192.168.1.74)', '192.168.1.74'),
                      presetChip('Emulador (10.0.2.2)', '10.0.2.2'),
                      presetChip('VirtualBox (10.0.3.2)', '10.0.3.2'),
                      presetChip('Localhost', 'localhost'),
                    ],
                  ),
                  if (testMsg != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (testOk
                                ? const Color(0xFF059669)
                                : Colors.redAccent)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            testOk
                                ? Icons.check_circle_rounded
                                : Icons.error_outline_rounded,
                            color: testOk
                                ? const Color(0xFF059669)
                                : Colors.redAccent,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              testMsg!,
                              style: TextStyle(
                                color: testOk
                                    ? const Color(0xFF059669)
                                    : Colors.redAccent,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: testing
                    ? null
                    : () async {
                        HapticFeedback.lightImpact();
                        ApiService.setServerHost(ctrl.text);
                        setModalState(() {
                          testing = true;
                          testMsg = null;
                        });
                        final res = await ApiService.probarConexion();
                        if (!ctx.mounted) return;
                        setModalState(() {
                          testing = false;
                          testOk = res['ok'] == true;
                          testMsg = testOk
                              ? '¡Conectado a ${ApiService.serverHost}!'
                              : (res['error'] ?? 'Sin conexión').toString();
                        });
                      },
                child: Text(testing ? 'Probando...' : 'Probar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  ApiService.setServerHost(ctrl.text);
                  Navigator.pop(ctx, true);
                },
                child: const Text('Guardar'),
              ),
            ],
          );
        },
      ),
    );
    return saved == true;
  }
}
