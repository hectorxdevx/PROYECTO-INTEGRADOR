import 'package:flutter_test/flutter_test.dart';
import 'package:sysmonitor_mobile/main.dart';
import 'package:sysmonitor_mobile/services/api_service.dart';
import 'package:sysmonitor_mobile/services/demo_offline_store.dart';

void main() {
  testWidgets('SysMonitorApp renders welcome screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SysMonitorApp());
    expect(find.text('SysMonitor'), findsOneWidget);
    expect(find.text('Comencemos'), findsOneWidget);
  });

  test('ApiService automatically resolves HTTPS for ngrok static domains', () {
    final prev = ApiService.baseUrl;
    ApiService.setServerHost('sysmonitor-demo.ngrok-free.app');
    expect(ApiService.serverHost, 'sysmonitor-demo.ngrok-free.app');
    expect(
      ApiService.baseUrl,
      'https://sysmonitor-demo.ngrok-free.app/PROYECTO-INTEGRADOR/api/v1/index.php',
    );
    ApiService.setServerHost(prev);
  });

  test('DemoOfflineStore covers SuperAdmin, Audit, Racks, Approval & Password flag',
      () {
    // 1. Elena (operador) inicia con cambio_password_requerido = true y se limpia al actualizar
    final loginElena = DemoOfflineStore.loginInstitucional(
        'elena.torres@infraops.sysmonitor.com', 'InfraOps2026!');
    expect(loginElena['ok'], true);
    expect((loginElena['usuario'] as Map)['cambio_password_requerido'], true);

    final upd = DemoOfflineStore.actualizarPerfil(
      nombre: 'Elena',
      apellidos: 'Torres',
      nuevaContrasena: 'NuevaPassword2026!',
    );
    expect(upd['ok'], true);
    expect((upd['perfil'] as Map)['cambio_password_requerido'], false);

    // 2. SuperAdmin ve empresas, racks por empresa, bitácora y aprueba solicitudes
    final loginAdmin =
        DemoOfflineStore.loginInstitucional('admin@sysmonitor.com', 'Admin123!');
    expect(loginAdmin['ok'], true);
    expect((loginAdmin['usuario'] as Map)['id_rol'], 2);

    final empresasRes = DemoOfflineStore.obtenerEmpresasAdmin();
    expect(empresasRes['ok'], true);
    expect((empresasRes['empresas'] as List).length, greaterThanOrEqualTo(3));
    expect((empresasRes['solicitudes'] as List).length, greaterThanOrEqualTo(2));

    final racksEmp2 = DemoOfflineStore.obtenerRacks(idEmpresa: 2);
    expect(racksEmp2.length, greaterThanOrEqualTo(2));

    final auditRes = DemoOfflineStore.obtenerAuditoriaYPersonal();
    expect(auditRes['ok'], true);
    expect((auditRes['bitacora'] as List).isNotEmpty, true);
    expect((auditRes['cuentas_activas'] as List).isNotEmpty, true);

    final aprobar = DemoOfflineStore.aprobarSolicitudCorreo(idSolicitud: 101);
    expect(aprobar['ok'], true);
  });
}
