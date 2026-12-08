import 'api_service.dart';

/// Almacén interactivo en memoria para compilaciones de prueba (`--dart-define=DEMO_SIN_MFA=true`).
/// Permite probar todos los roles, racks IoT, alertas, bitácora, empresas y cambio de contraseña
/// sin depender de Google Authenticator ni de conexión al servidor XAMPP/MariaDB.
class DemoOfflineStore {
  static String _nowStr() {
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${now.year}-${two(now.month)}-${two(now.day)} ${two(now.hour)}:${two(now.minute)}:${two(now.second)}';
  }

  static final List<Map<String, dynamic>> _empresas = [
    {
      'id_empresa': 1,
      'id_representante': 8,
      'nombre_empresa': 'InfraOps Cloud & DataCenter',
      'rfc_nit': 'IOC2601159A1',
      'slug_dominio': 'infraops.sysmonitor.com',
      'sector': 'DataCenter & Cloud',
      'telefono_contacto': '+52 999 123 4567',
      'plan_suscripcion': 'corporate',
      'max_racks': 10,
      'max_cuentas': 15,
      'costo_mensual': 149.0,
      'estado': 'aprobada',
    },
    {
      'id_empresa': 2,
      'id_representante': 20,
      'nombre_empresa': 'FinTech Core MX',
      'rfc_nit': 'FCM240812K91',
      'slug_dominio': 'fintechcore.sysmonitor.com',
      'sector': 'Finanzas y Banca',
      'telefono_contacto': '+52 55 8100 2200',
      'plan_suscripcion': 'enterprise',
      'max_racks': 999,
      'max_cuentas': 999,
      'costo_mensual': 399.0,
      'estado': 'aprobada',
    },
    {
      'id_empresa': 3,
      'id_representante': 22,
      'nombre_empresa': 'Hospital Ángeles IoT',
      'rfc_nit': 'HAI250304B12',
      'slug_dominio': 'angelesiot.sysmonitor.com',
      'sector': 'Salud y Hospitales',
      'telefono_contacto': '+52 33 4000 9010',
      'plan_suscripcion': 'starter',
      'max_racks': 2,
      'max_cuentas': 3,
      'costo_mensual': 49.0,
      'estado': 'aprobada',
    },
  ];

  static final List<Map<String, dynamic>> _users = [
    {
      'id_usuario': 7,
      'id_empresa': null,
      'nombre_usuario': 'Super',
      'apellidos': 'Administrador',
      'correo_electronico': 'admin@sysmonitor.com',
      'password_demo': 'Admin123!',
      'id_rol': 2,
      'nombre_rol': 'admin',
      'oauth_provider': 'institucional',
      'mfa_enabled': true,
      'cambio_password_requerido': false,
      'fecha_creacion': '2026-11-10 09:00:00',
    },
    {
      'id_usuario': 9,
      'id_empresa': 1,
      'nombre_usuario': 'Alex',
      'apellidos': 'Vargas',
      'correo_electronico': 'alex.vargas@infraops.sysmonitor.com',
      'password_demo': 'InfraOps2026!',
      'id_rol': 4,
      'nombre_rol': 'jefe_ti',
      'oauth_provider': 'institucional',
      'mfa_enabled': true,
      'cambio_password_requerido': false,
      'fecha_creacion': '2026-11-14 10:00:00',
    },
    {
      'id_usuario': 10,
      'id_empresa': 1,
      'nombre_usuario': 'Elena',
      'apellidos': 'Torres',
      'correo_electronico': 'elena.torres@infraops.sysmonitor.com',
      'password_demo': 'InfraOps2026!',
      'id_rol': 1,
      'nombre_rol': 'operador',
      'oauth_provider': 'institucional',
      'mfa_enabled': true,
      'cambio_password_requerido': true,
      'fecha_creacion': '2026-11-14 10:05:00',
    },
    {
      'id_usuario': 8,
      'id_empresa': 1,
      'nombre_usuario': 'Carlos',
      'apellidos': 'Mendoza',
      'correo_electronico': 'carlos.mendoza@gmail.com',
      'password_demo': 'Rep12345!',
      'id_rol': 3,
      'nombre_rol': 'representante',
      'oauth_provider': 'google',
      'mfa_enabled': true,
      'cambio_password_requerido': false,
      'fecha_creacion': '2026-11-14 09:50:00',
    },
    {
      'id_usuario': 21,
      'id_empresa': 2,
      'nombre_usuario': 'Sofía',
      'apellidos': 'Ramírez',
      'correo_electronico': 'sofia.ramirez@fintechcore.sysmonitor.com',
      'password_demo': 'FinTech2026!',
      'id_rol': 4,
      'nombre_rol': 'jefe_ti',
      'oauth_provider': 'institucional',
      'mfa_enabled': true,
      'cambio_password_requerido': false,
      'fecha_creacion': '2026-11-15 11:20:00',
    },
    {
      'id_usuario': 23,
      'id_empresa': 3,
      'nombre_usuario': 'Miguel',
      'apellidos': 'Castro',
      'correo_electronico': 'miguel.castro@angelesiot.sysmonitor.com',
      'password_demo': 'Angeles2026!',
      'id_rol': 4,
      'nombre_rol': 'jefe_ti',
      'oauth_provider': 'institucional',
      'mfa_enabled': true,
      'cambio_password_requerido': false,
      'fecha_creacion': '2026-11-16 08:40:00',
    },
  ];

  static final List<Map<String, dynamic>> _racks = [
    {
      'id_rack': 1,
      'id_empresa': 1,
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
      },
    },
    {
      'id_rack': 2,
      'id_empresa': 1,
      'codigo_rack': 'RACK-02',
      'nombre_rack': 'Rack 02 - Almacenamiento SAN',
      'ubicacion': 'Site 1 - Pasillo Frío A',
      'estado': 'online',
      'temp_max': 26.5,
      'hum_max': 55.0,
      'kw_max': 2.2,
      'lectura': {
        'temperatura': 23.8,
        'humedad': 42.0,
        'consumo_kw': 0.95,
        'puerta_abierta': 0,
      },
    },
    {
      'id_rack': 3,
      'id_empresa': 1,
      'codigo_rack': 'RACK-03',
      'nombre_rack': 'Rack 03 - Core Switches & Firewall',
      'ubicacion': 'Site 1 - Telecomunicaciones',
      'estado': 'warning',
      'temp_max': 27.0,
      'hum_max': 60.0,
      'kw_max': 1.8,
      'lectura': {
        'temperatura': 28.4,
        'humedad': 48.0,
        'consumo_kw': 0.65,
        'puerta_abierta': 0,
      },
    },
    {
      'id_rack': 4,
      'id_empresa': 1,
      'codigo_rack': 'RACK-04',
      'nombre_rack': 'Rack 04 - Respaldo Crítico',
      'ubicacion': 'Site 2 - Bóveda Secundaria',
      'estado': 'critical',
      'temp_max': 26.0,
      'hum_max': 50.0,
      'kw_max': 2.0,
      'lectura': {
        'temperatura': 21.5,
        'humedad': 40.0,
        'consumo_kw': 1.10,
        'puerta_abierta': 1,
      },
    },
    {
      'id_rack': 5,
      'id_empresa': 2,
      'codigo_rack': 'FT-CORE-01',
      'nombre_rack': 'Core Bancario SPEI',
      'ubicacion': 'CDMX - Tier IV Sala A',
      'estado': 'online',
      'temp_max': 25.0,
      'hum_max': 52.0,
      'kw_max': 3.0,
      'lectura': {
        'temperatura': 21.8,
        'humedad': 42.0,
        'consumo_kw': 1.85,
        'puerta_abierta': 0,
      },
    },
    {
      'id_rack': 6,
      'id_empresa': 2,
      'codigo_rack': 'FT-BOVEDA-02',
      'nombre_rack': 'Bóveda HSM Criptográfica',
      'ubicacion': 'CDMX - Sala Seguridad 2',
      'estado': 'online',
      'temp_max': 24.5,
      'hum_max': 50.0,
      'kw_max': 2.4,
      'lectura': {
        'temperatura': 22.3,
        'humedad': 44.0,
        'consumo_kw': 1.40,
        'puerta_abierta': 0,
      },
    },
    {
      'id_rack': 7,
      'id_empresa': 3,
      'codigo_rack': 'MED-NOD-01',
      'nombre_rack': 'Nodo PACS Radiología',
      'ubicacion': 'Site Quirúrgico Piso 3',
      'estado': 'online',
      'temp_max': 26.0,
      'hum_max': 55.0,
      'kw_max': 2.2,
      'lectura': {
        'temperatura': 20.9,
        'humedad': 46.0,
        'consumo_kw': 0.95,
        'puerta_abierta': 0,
      },
    },
  ];

  static final List<Map<String, dynamic>> _alertas = [
    {
      'id_alerta': 1,
      'id_empresa': 1,
      'id_rack': 4,
      'codigo_rack': 'RACK-04',
      'nombre_rack': 'Rack 04 - Respaldo Crítico',
      'tipo_alerta': 'Apertura Física de Puerta',
      'mensaje': 'Puerta de Rack 04 abierta fuera de ventana de mantenimiento',
      'nivel': 'critical',
      'resuelta': 0,
      'fecha_alerta': 'Hace 5m',
    },
    {
      'id_alerta': 2,
      'id_empresa': 1,
      'id_rack': 3,
      'codigo_rack': 'RACK-03',
      'nombre_rack': 'Rack 03 - Core Switches & Firewall',
      'tipo_alerta': 'Temperatura Elevada',
      'mensaje': 'Rack 03 superó el umbral de 27.0 °C (Actual: 28.4 °C)',
      'nivel': 'warning',
      'resuelta': 0,
      'fecha_alerta': 'Hace 18m',
    },
  ];

  static final List<Map<String, dynamic>> _solicitudes = [
    {
      'id_solicitud': 101,
      'id_empresa': 1,
      'nombre_empresa': 'InfraOps Cloud & DataCenter',
      'slug_dominio': 'infraops.sysmonitor.com',
      'nombre': 'Laura',
      'apellidos': 'Gómez',
      'rol_solicitado': 'operador',
      'correo_asignado': null,
      'estado': 'pendiente',
      'fecha_solicitud': '2026-11-22 14:15:00',
    },
    {
      'id_solicitud': 102,
      'id_empresa': 2,
      'nombre_empresa': 'FinTech Core MX',
      'slug_dominio': 'fintechcore.sysmonitor.com',
      'nombre': 'Roberto',
      'apellidos': 'Díaz',
      'rol_solicitado': 'jefe_ti',
      'correo_asignado': null,
      'estado': 'pendiente',
      'fecha_solicitud': '2026-11-22 15:40:00',
    },
    {
      'id_solicitud': 1,
      'id_empresa': 1,
      'nombre_empresa': 'InfraOps Cloud & DataCenter',
      'slug_dominio': 'infraops.sysmonitor.com',
      'nombre': 'Alex',
      'apellidos': 'Vargas',
      'rol_solicitado': 'jefe_ti',
      'correo_asignado': 'alex.vargas@infraops.sysmonitor.com',
      'estado': 'aprobada',
      'fecha_solicitud': '2026-11-14 10:00:00',
    },
    {
      'id_solicitud': 2,
      'id_empresa': 1,
      'nombre_empresa': 'InfraOps Cloud & DataCenter',
      'slug_dominio': 'infraops.sysmonitor.com',
      'nombre': 'Elena',
      'apellidos': 'Torres',
      'rol_solicitado': 'operador',
      'correo_asignado': 'elena.torres@infraops.sysmonitor.com',
      'estado': 'aprobada',
      'fecha_solicitud': '2026-11-14 10:05:00',
    },
  ];

  static final List<Map<String, dynamic>> _correos = [
    {
      'id_correo': 1,
      'id_empresa': 1,
      'destinatario': 'carlos.mendoza@gmail.com',
      'asunto': 'Credenciales Jefe de TI - InfraOps Cloud & DataCenter',
      'tipo_correo': 'credenciales_ti',
      'estado_smtp': 'enviado',
      'cuerpo_html':
          '<p>Cuenta institucional aprovisionada: <b>alex.vargas@infraops.sysmonitor.com</b> | Rol: Jefe de TI | Plan: Corporate</p>',
      'fecha_envio': '2026-11-14 10:01:00',
    },
    {
      'id_correo': 2,
      'id_empresa': 2,
      'destinatario': 'contacto@fintechcore.mx',
      'asunto': 'Activación Enterprise + RACK FT-CORE-01',
      'tipo_correo': 'credenciales_ti',
      'estado_smtp': 'enviado',
      'cuerpo_html':
          '<p>Empresa <b>FinTech Core MX</b> activada con Jefe de TI: <b>sofia.ramirez@fintechcore.sysmonitor.com</b></p>',
      'fecha_envio': '2026-11-15 11:22:00',
    },
  ];

  static final List<Map<String, dynamic>> _bitacora = [
    {
      'id_evento': 1,
      'id_empresa': 1,
      'id_usuario': 9,
      'correo_electronico': 'alex.vargas@infraops.sysmonitor.com',
      'tipo_evento': 'UMBRALES_RACK',
      'descripcion': 'Jefe de TI calibró umbral térmico de RACK-03 a 27.0 °C',
      'ip_origen': '192.168.1.74',
      'fecha_evento': '2026-11-22 15:10:00',
    },
    {
      'id_evento': 2,
      'id_empresa': 1,
      'id_usuario': 10,
      'correo_electronico': 'elena.torres@infraops.sysmonitor.com',
      'tipo_evento': 'LOGIN',
      'descripcion': 'Inicio de sesión de Operador desde app móvil',
      'ip_origen': '192.168.1.88',
      'fecha_evento': '2026-11-22 15:32:00',
    },
    {
      'id_evento': 3,
      'id_empresa': 2,
      'id_usuario': 21,
      'correo_electronico': 'sofia.ramirez@fintechcore.sysmonitor.com',
      'tipo_evento': 'CREAR_RACK',
      'descripcion': 'Alta de rack FT-BOVEDA-02 en Sala Seguridad 2',
      'ip_origen': '10.12.0.5',
      'fecha_evento': '2026-11-22 16:05:00',
    },
    {
      'id_evento': 4,
      'id_empresa': null,
      'id_usuario': 7,
      'correo_electronico': 'admin@sysmonitor.com',
      'tipo_evento': 'AUDITORIA_GLOBAL',
      'descripcion': 'Revisión general de empresas B2B y racks IoT activos',
      'ip_origen': '127.0.0.1',
      'fecha_evento': '2026-11-22 16:40:00',
    },
  ];

  static Map<String, dynamic>? _findEmpresa(int? idEmpresa) {
    if (idEmpresa == null) return null;
    for (final e in _empresas) {
      if ((e['id_empresa'] as int?) == idEmpresa) return e;
    }
    return null;
  }

  static int _empresaActualId() {
    final id = ApiService.currentUser['id_empresa'];
    if (id is int && id > 0) return id;
    if ((ApiService.currentUser['id_rol'] as int?) == 3) return 1;
    return 1;
  }

  static void _log(int? idEmpresa, String tipo, String desc) {
    _bitacora.insert(0, {
      'id_evento': _bitacora.length + 10,
      'id_empresa': idEmpresa,
      'id_usuario': ApiService.currentUser['id_usuario'],
      'correo_electronico': ApiService.currentUser['correo'] ?? 'demo@sysmonitor.com',
      'tipo_evento': tipo,
      'descripcion': desc,
      'ip_origen': 'demo-local',
      'fecha_evento': _nowStr(),
    });
  }

  static Map<String, dynamic> _toCurrentUserMap(Map<String, dynamic> u) {
    final idEmp = u['id_empresa'] as int?;
    final emp = _findEmpresa(idEmp);
    final nombre =
        '${u['nombre_usuario'] ?? ''} ${u['apellidos'] ?? ''}'.trim();
    return {
      'id_usuario': u['id_usuario'],
      'id_empresa': idEmp,
      'nombre': nombre,
      'correo': u['correo_electronico'],
      'rol': u['nombre_rol'] ?? 'operador',
      'id_rol': u['id_rol'] ?? 1,
      'empresa': emp?['nombre_empresa'] ?? 'SysMonitor Global',
      'slug_dominio': emp?['slug_dominio'],
      'cambio_password_requerido': u['cambio_password_requerido'] == true,
      if (emp != null) 'empresa_info': Map<String, dynamic>.from(emp),
    };
  }

  static Map<String, dynamic> loginInstitucional(
      String correo, String contrasena) {
    final lower = correo.trim().toLowerCase();
    Map<String, dynamic>? found;
    for (final u in _users) {
      if ((u['correo_electronico'] ?? '').toString().toLowerCase() == lower) {
        found = u;
        break;
      }
    }

    if (found == null) {
      final int rolId;
      final String rolName;
      if (lower.contains('admin')) {
        rolId = 2;
        rolName = 'admin';
      } else if (lower.contains('carlos') || lower.contains('rep')) {
        rolId = 3;
        rolName = 'representante';
      } else if (lower.contains('elena') || lower.contains('oper')) {
        rolId = 1;
        rolName = 'operador';
      } else {
        rolId = 4;
        rolName = 'jefe_ti';
      }
      found = {
        'id_usuario': _users.length + 50,
        'id_empresa': rolId == 2 ? null : 1,
        'nombre_usuario': lower.split('@').first,
        'apellidos': 'Demo',
        'correo_electronico': lower,
        'password_demo': contrasena,
        'id_rol': rolId,
        'nombre_rol': rolName,
        'oauth_provider': 'institucional',
        'mfa_enabled': true,
        'cambio_password_requerido': false,
        'fecha_creacion': _nowStr(),
      };
      _users.add(found);
    }

    ApiService.jwtToken = 'demo_sin_mfa_jwt_${found['id_usuario']}';
    ApiService.tempMfaToken = null;
    ApiService.currentUser = _toCurrentUserMap(found);
    _log(found['id_empresa'] as int?, 'LOGIN',
        'Acceso en modo prueba sin MFA (${found['correo_electronico']})');

    return {
      'ok': true,
      'status': 'AUTHENTICATED',
      'token': ApiService.jwtToken,
      'usuario': Map<String, dynamic>.from(ApiService.currentUser),
    };
  }

  static Map<String, dynamic> loginOAuth({
    required String provider,
    required String correo,
    required String nombre,
    required String apellidos,
  }) {
    final lower = correo.trim().toLowerCase();
    Map<String, dynamic>? found;
    for (final u in _users) {
      if ((u['correo_electronico'] ?? '').toString().toLowerCase() == lower) {
        found = u;
        break;
      }
    }
    found ??= () {
      final created = <String, dynamic>{
        'id_usuario': _users.length + 60,
        'id_empresa': 1,
        'nombre_usuario': nombre.isEmpty ? 'Representante' : nombre,
        'apellidos': apellidos.isEmpty ? 'Corporativo' : apellidos,
        'correo_electronico': lower,
        'id_rol': 3,
        'nombre_rol': 'representante',
        'oauth_provider': provider,
        'mfa_enabled': true,
        'cambio_password_requerido': false,
        'fecha_creacion': _nowStr(),
      };
      _users.add(created);
      return created;
    }();

    ApiService.jwtToken = 'demo_oauth_jwt_${found['id_usuario']}';
    ApiService.tempMfaToken = null;
    ApiService.currentUser = _toCurrentUserMap(found);
    _log(found['id_empresa'] as int?, 'OAUTH_LOGIN',
        'Acceso OAuth $provider sin MFA ($lower)');

    return {
      'ok': true,
      'status': 'AUTHENTICATED',
      'token': ApiService.jwtToken,
      'usuario': Map<String, dynamic>.from(ApiService.currentUser),
    };
  }

  static Map<String, dynamic> registerCompanyAndRep({
    required String nombre,
    required String apellidos,
    required String correo,
    required String nombreEmpresa,
    required String rfcNit,
    required String slugDominio,
    required String telefono,
    required String sector,
    required String plan,
  }) {
    final cleanSlug = slugDominio
        .toLowerCase()
        .replaceAll('.sysmonitor.com', '')
        .replaceAll(RegExp(r'[^a-z0-9\-]'), '');
    final slugFinal = cleanSlug.isEmpty ? 'empresa${_empresas.length + 1}' : cleanSlug;
    final dominio = '$slugFinal.sysmonitor.com';
    final planCfg = ApiService.b2bPlans[plan] ?? ApiService.b2bPlans['corporate']!;
    final newIdEmp = _empresas.length + 1;
    final newRepId = _users.length + 100;
    final jefeId = newRepId + 1;
    final jefeCorreo = 'jefe.ti@$dominio';
    const tempPass = 'SysJef2026!';

    final emp = <String, dynamic>{
      'id_empresa': newIdEmp,
      'id_representante': newRepId,
      'nombre_empresa': nombreEmpresa,
      'rfc_nit': rfcNit.toUpperCase(),
      'slug_dominio': dominio,
      'sector': sector,
      'telefono_contacto': telefono,
      'plan_suscripcion': plan,
      'max_racks': planCfg['max_racks'],
      'max_cuentas': planCfg['max_cuentas'],
      'costo_mensual': planCfg['precio'],
      'estado': 'aprobada',
    };
    _empresas.insert(0, emp);

    final repUser = <String, dynamic>{
      'id_usuario': newRepId,
      'id_empresa': newIdEmp,
      'nombre_usuario': nombre,
      'apellidos': apellidos,
      'correo_electronico': correo.toLowerCase(),
      'id_rol': 3,
      'nombre_rol': 'representante',
      'oauth_provider': 'institucional',
      'mfa_enabled': true,
      'cambio_password_requerido': false,
      'fecha_creacion': _nowStr(),
    };
    _users.add(repUser);
    _users.add({
      'id_usuario': jefeId,
      'id_empresa': newIdEmp,
      'nombre_usuario': 'Jefe',
      'apellidos': 'TI',
      'correo_electronico': jefeCorreo,
      'password_demo': tempPass,
      'id_rol': 4,
      'nombre_rol': 'jefe_ti',
      'oauth_provider': 'institucional',
      'mfa_enabled': true,
      'cambio_password_requerido': true,
      'fecha_creacion': _nowStr(),
    });

    _racks.add({
      'id_rack': _racks.length + 1,
      'id_empresa': newIdEmp,
      'codigo_rack': 'RACK-01',
      'nombre_rack': 'Rack 01 - Nodo Principal',
      'ubicacion': 'Site Principal',
      'estado': 'online',
      'temp_max': 27.0,
      'hum_max': 60.0,
      'kw_max': 2.5,
      'lectura': {
        'temperatura': 22.0,
        'humedad': 45.0,
        'consumo_kw': 1.15,
        'puerta_abierta': 0,
      },
    });

    _solicitudes.insert(0, {
      'id_solicitud': _solicitudes.length + 10,
      'id_empresa': newIdEmp,
      'nombre_empresa': nombreEmpresa,
      'slug_dominio': dominio,
      'nombre': 'Jefe',
      'apellidos': 'TI',
      'rol_solicitado': 'jefe_ti',
      'correo_asignado': jefeCorreo,
      'password_temporal': tempPass,
      'estado': 'aprobada',
      'fecha_solicitud': _nowStr(),
    });

    _correos.insert(0, {
      'id_correo': _correos.length + 1,
      'id_empresa': newIdEmp,
      'destinatario': correo,
      'asunto': 'Credenciales Jefe de TI - $nombreEmpresa',
      'tipo_correo': 'credenciales_ti',
      'estado_smtp': 'enviado',
      'cuerpo_html':
          '<p>Empresa <b>$nombreEmpresa</b> activada (Plan ${planCfg['nombre']}).<br>Jefe de TI: <b>$jefeCorreo</b><br>Password temporal: <b>$tempPass</b></p>',
      'fecha_envio': _nowStr(),
    });

    ApiService.jwtToken = 'demo_rep_jwt_$newRepId';
    ApiService.tempMfaToken = null;
    ApiService.currentUser = _toCurrentUserMap(repUser);
    _log(newIdEmp, 'REGISTRO_EMPRESA',
        'Registro B2B de $nombreEmpresa (Plan $plan)');

    return {
      'ok': true,
      'status': 'AUTHENTICATED',
      'token': ApiService.jwtToken,
      'empresa': {
        'id_empresa': newIdEmp,
        'nombre_empresa': nombreEmpresa,
        'dominio_institucional': dominio,
        'plan': plan,
        'correo_enviado_a': correo,
      },
      'jefe_ti_credenciales': {
        'id_usuario': jefeId,
        'correo_institucional': jefeCorreo,
        'password_temporal': tempPass,
        'rol': 'jefe_ti',
      },
      'usuario': Map<String, dynamic>.from(ApiService.currentUser),
    };
  }

  static Map<String, dynamic> registrarNuevaEmpresa({
    required String nombreEmpresa,
    required String rfcNit,
    required String slugDominio,
    required String sector,
    required String telefono,
    required String plan,
  }) {
    final cleanSlug = slugDominio
        .toLowerCase()
        .replaceAll('.sysmonitor.com', '')
        .replaceAll(RegExp(r'[^a-z0-9\-]'), '');
    final slugFinal = cleanSlug.isEmpty ? 'emp${_empresas.length + 1}' : cleanSlug;
    final dominio = '$slugFinal.sysmonitor.com';
    final planCfg = ApiService.b2bPlans[plan] ?? ApiService.b2bPlans['corporate']!;
    final newIdEmp = _empresas.length + 1;
    final jefeCorreo = 'jefe.ti@$dominio';
    const tempPass = 'SysJef7392!';

    final emp = <String, dynamic>{
      'id_empresa': newIdEmp,
      'id_representante': ApiService.currentUser['id_usuario'] ?? 8,
      'nombre_empresa': nombreEmpresa,
      'rfc_nit': rfcNit.toUpperCase(),
      'slug_dominio': dominio,
      'sector': sector,
      'telefono_contacto': telefono,
      'plan_suscripcion': plan,
      'max_racks': planCfg['max_racks'],
      'max_cuentas': planCfg['max_cuentas'],
      'costo_mensual': planCfg['precio'],
      'estado': 'aprobada',
    };
    _empresas.insert(0, emp);
    _racks.add({
      'id_rack': _racks.length + 1,
      'id_empresa': newIdEmp,
      'codigo_rack': 'RACK-01',
      'nombre_rack': 'Rack 01 - Nodo Principal',
      'ubicacion': 'Site Principal',
      'estado': 'online',
      'temp_max': 27.0,
      'hum_max': 60.0,
      'kw_max': 2.5,
      'lectura': {
        'temperatura': 22.0,
        'humedad': 45.0,
        'consumo_kw': 1.15,
        'puerta_abierta': 0,
      },
    });
    _users.add({
      'id_usuario': _users.length + 100,
      'id_empresa': newIdEmp,
      'nombre_usuario': 'Jefe',
      'apellidos': 'TI',
      'correo_electronico': jefeCorreo,
      'password_demo': tempPass,
      'id_rol': 4,
      'nombre_rol': 'jefe_ti',
      'oauth_provider': 'institucional',
      'mfa_enabled': true,
      'cambio_password_requerido': true,
      'fecha_creacion': _nowStr(),
    });
    _correos.insert(0, {
      'id_correo': _correos.length + 1,
      'id_empresa': newIdEmp,
      'destinatario': ApiService.currentUser['correo'] ?? 'rep@empresa.com',
      'asunto': 'Credenciales Jefe de TI - $nombreEmpresa',
      'tipo_correo': 'credenciales_ti',
      'estado_smtp': 'enviado',
      'cuerpo_html':
          '<p>Alta B2B completada: <b>$jefeCorreo</b> / Password: <b>$tempPass</b></p>',
      'fecha_envio': _nowStr(),
    });
    _log(newIdEmp, 'ALTA_EMPRESA', 'Alta de empresa $nombreEmpresa ($plan)');

    if ((ApiService.currentUser['id_rol'] as int?) == 3) {
      ApiService.currentUser['id_empresa'] = newIdEmp;
      ApiService.currentUser['empresa'] = nombreEmpresa;
      ApiService.currentUser['empresa_info'] = Map<String, dynamic>.from(emp);
    }

    return {
      'ok': true,
      'message': 'Empresa registrada y activada.',
      'id_empresa': newIdEmp,
      'nombre_empresa': nombreEmpresa,
      'dominio_institucional': dominio,
      'plan': plan,
      'jefe_ti_credenciales': {
        'correo_institucional': jefeCorreo,
        'password_temporal': tempPass,
        'rol': 'jefe_ti',
      },
      'uso_plan': _usoPlanFor(newIdEmp),
    };
  }

  static Map<String, dynamic> _usoPlanFor(int idEmpresa) {
    final emp = _findEmpresa(idEmpresa) ?? _empresas.first;
    final planKey = (emp['plan_suscripcion'] ?? 'corporate').toString();
    final plan = ApiService.b2bPlans[planKey] ?? ApiService.b2bPlans['corporate']!;
    final racksUsed =
        _racks.where((r) => (r['id_empresa'] as int?) == idEmpresa).length;
    final solsUsed =
        _solicitudes.where((s) => (s['id_empresa'] as int?) == idEmpresa).length;
    return {
      'plan_suscripcion': planKey,
      'nombre_plan': plan['nombre'],
      'costo_mensual': plan['precio'],
      'racks_usados': racksUsed,
      'max_racks': plan['max_racks'],
      'cuentas_usadas': solsUsed,
      'max_cuentas': plan['max_cuentas'],
      'estado': emp['estado'] ?? 'aprobada',
    };
  }

  static Map<String, dynamic> obtenerResumenEmpresa() {
    final idEmp = _empresaActualId();
    final emp = _findEmpresa(idEmp) ?? _empresas.first;
    return {
      'ok': true,
      'empresa': Map<String, dynamic>.from(emp),
      'uso_plan': _usoPlanFor(idEmp),
      'solicitudes': _solicitudes
          .where((s) => (s['id_empresa'] as int?) == idEmp)
          .map((s) => Map<String, dynamic>.from(s))
          .toList(),
      'correos_enviados': _correos
          .where((c) => (c['id_empresa'] as int?) == idEmp)
          .map((c) => Map<String, dynamic>.from(c))
          .toList(),
      'planes_disponibles': ApiService.b2bPlans,
    };
  }

  static Map<String, dynamic> cambiarPlanB2B(String nuevoPlan) {
    final cfg = ApiService.b2bPlans[nuevoPlan];
    if (cfg == null) return {'ok': false, 'error': 'Plan B2B no válido.'};
    final idEmp = _empresaActualId();
    final emp = _findEmpresa(idEmp);
    if (emp != null) {
      emp['plan_suscripcion'] = nuevoPlan;
      emp['max_racks'] = cfg['max_racks'];
      emp['max_cuentas'] = cfg['max_cuentas'];
      emp['costo_mensual'] = cfg['precio'];
    }
    _log(idEmp, 'CAMBIO_PLAN_B2B', 'Plan B2B actualizado a $nuevoPlan');
    return {
      'ok': true,
      'message': 'Plan B2B actualizado a ${cfg['nombre']}.',
      'plan_suscripcion': nuevoPlan,
      'uso_plan': _usoPlanFor(idEmp),
    };
  }

  static Map<String, dynamic> solicitarCorreoInstitucional({
    required String nombre,
    required String apellidos,
    required String rolSolicitado,
  }) {
    final idEmp = _empresaActualId();
    final emp = _findEmpresa(idEmp) ?? _empresas.first;
    final uso = _usoPlanFor(idEmp);
    final usadas = (uso['cuentas_usadas'] as int?) ?? 0;
    final maxCuentas = (uso['max_cuentas'] as int?) ?? 15;
    if (usadas >= maxCuentas) {
      return {
        'ok': false,
        'error':
            'Límite de cuentas ($maxCuentas) alcanzado para tu plan actual.',
      };
    }

    _solicitudes.insert(0, {
      'id_solicitud': _solicitudes.length + 100,
      'id_empresa': idEmp,
      'nombre_empresa': emp['nombre_empresa'],
      'slug_dominio': emp['slug_dominio'],
      'nombre': nombre,
      'apellidos': apellidos,
      'rol_solicitado': rolSolicitado,
      'correo_asignado': null,
      'estado': 'pendiente',
      'fecha_solicitud': _nowStr(),
    });
    _log(idEmp, 'SOLICITUD_CORREO',
        'Solicitud enviada para $nombre $apellidos ($rolSolicitado)');

    return {
      'ok': true,
      'message': 'Solicitud de correo institucional registrada.',
      ...obtenerResumenEmpresa(),
    };
  }

  static List<Map<String, dynamic>> obtenerRacks({int? idEmpresa}) {
    final isAdmin = (ApiService.currentUser['id_rol'] as int?) == 2;
    final targetId = idEmpresa ?? (isAdmin ? null : _empresaActualId());
    final list = targetId == null
        ? _racks
        : _racks.where((r) => (r['id_empresa'] as int?) == targetId);
    return list
        .map((r) => {
              ...r,
              'lectura': Map<String, dynamic>.from(
                  (r['lectura'] as Map<String, dynamic>?) ?? {}),
            })
        .toList();
  }

  static Map<String, dynamic> crearOActualizarRack({
    int? idRack,
    String? codigoRack,
    required String nombreRack,
    required String ubicacion,
    required double tempMax,
    required double humMax,
    required double kwMax,
  }) {
    final idEmp = _empresaActualId();
    if (idRack != null) {
      final idx = _racks.indexWhere((r) => r['id_rack'] == idRack);
      if (idx >= 0) {
        _racks[idx]['nombre_rack'] = nombreRack;
        _racks[idx]['ubicacion'] = ubicacion;
        _racks[idx]['temp_max'] = tempMax;
        _racks[idx]['hum_max'] = humMax;
        _racks[idx]['kw_max'] = kwMax;
        _log(_racks[idx]['id_empresa'] as int?, 'UMBRALES_RACK',
            'Umbrales actualizados para ${_racks[idx]['codigo_rack']}');
        return {
          'ok': true,
          'message': 'Umbrales del rack actualizados correctamente.',
        };
      }
    }

    final uso = _usoPlanFor(idEmp);
    final maxRacks = (uso['max_racks'] as int?) ?? 10;
    final actuales =
        _racks.where((r) => (r['id_empresa'] as int?) == idEmp).length;
    if (actuales >= maxRacks) {
      return {
        'ok': false,
        'error': 'Límite de racks ($maxRacks) alcanzado para tu plan actual.',
      };
    }

    final newId = _racks.isEmpty
        ? 1
        : _racks
                .map((r) => (r['id_rack'] as int?) ?? 0)
                .reduce((a, b) => a > b ? a : b) +
            1;
    final code = (codigoRack != null && codigoRack.trim().isNotEmpty)
        ? codigoRack.trim().toUpperCase()
        : 'RACK-0$newId';

    _racks.add({
      'id_rack': newId,
      'id_empresa': idEmp,
      'codigo_rack': code,
      'nombre_rack': nombreRack,
      'ubicacion': ubicacion,
      'estado': 'online',
      'temp_max': tempMax,
      'hum_max': humMax,
      'kw_max': kwMax,
      'lectura': {
        'temperatura': 22.0,
        'humedad': 44.0,
        'consumo_kw': 1.05,
        'puerta_abierta': 0,
      },
    });
    _log(idEmp, 'CREAR_RACK', 'Nuevo rack agregado: $code ($nombreRack)');
    return {
      'ok': true,
      'id_rack': newId,
      'message': 'Nuevo Rack IoT registrado.',
    };
  }

  static Map<String, dynamic> simularTelemetria({
    required int idRack,
    required double temperatura,
    required double humedad,
    required double consumoKw,
    required int puertaAbierta,
  }) {
    final idx = _racks.indexWhere((r) => r['id_rack'] == idRack);
    if (idx < 0) return {'ok': false, 'error': 'El Rack indicado no existe.'};

    final rack = _racks[idx];
    rack['lectura'] = {
      'temperatura': temperatura,
      'humedad': humedad,
      'consumo_kw': consumoKw,
      'puerta_abierta': puertaAbierta,
    };

    String estado = 'online';
    final disparadas = <String>[];
    final tMax = (rack['temp_max'] as num?)?.toDouble() ?? 27.0;
    final hMax = (rack['hum_max'] as num?)?.toDouble() ?? 60.0;
    final kMax = (rack['kw_max'] as num?)?.toDouble() ?? 2.5;
    final idEmp = rack['id_empresa'] as int?;

    void addAlert(String tipo, String msg, String nivel) {
      disparadas.add(msg);
      _alertas.insert(0, {
        'id_alerta': _alertas.length + 20,
        'id_empresa': idEmp,
        'id_rack': idRack,
        'codigo_rack': rack['codigo_rack'],
        'nombre_rack': rack['nombre_rack'],
        'tipo_alerta': tipo,
        'mensaje': msg,
        'nivel': nivel,
        'resuelta': 0,
        'fecha_alerta': 'Justo ahora',
      });
    }

    if (puertaAbierta == 1) {
      estado = 'critical';
      addAlert('Apertura Física de Rack',
          'Puerta física ABIERTA en ${rack['nombre_rack']}', 'critical');
    }
    if (temperatura > tMax) {
      final crit = temperatura > tMax + 3;
      if (estado != 'critical') estado = crit ? 'critical' : 'warning';
      addAlert(
          'Sobrecalentamiento Térmico',
          'Temperatura elevada en ${rack['nombre_rack']}: $temperatura °C (Máx: $tMax °C)',
          crit ? 'critical' : 'warning');
    }
    if (humedad > hMax) {
      if (estado == 'online') estado = 'warning';
      addAlert('Humedad Crítica',
          'Humedad elevada en ${rack['nombre_rack']}: $humedad% (Máx: $hMax%)', 'warning');
    }
    if (consumoKw > kMax) {
      if (estado == 'online') estado = 'warning';
      addAlert(
          'Exceso de Consumo Eléctrico',
          'Sobrecarga en ${rack['nombre_rack']}: $consumoKw kW (Máx: $kMax kW)',
          'warning');
    }
    rack['estado'] = estado;

    return {
      'ok': true,
      'message': 'Lectura de telemetría IoT almacenada y evaluada.',
      'resultado': {
        'id_rack': idRack,
        'estado_rack': estado,
        'alertas_disparadas': disparadas,
      },
    };
  }

  static List<Map<String, dynamic>> obtenerAlertas() {
    final isAdmin = (ApiService.currentUser['id_rol'] as int?) == 2;
    final idEmp = _empresaActualId();
    final list = isAdmin
        ? _alertas
        : _alertas.where((a) => (a['id_empresa'] as int?) == idEmp);
    return list.map((a) => Map<String, dynamic>.from(a)).toList();
  }

  static Map<String, dynamic> resolverAlerta(int idAlerta) {
    final idx = _alertas.indexWhere((a) => a['id_alerta'] == idAlerta);
    if (idx >= 0) {
      _alertas[idx]['resuelta'] = 1;
      _log(_alertas[idx]['id_empresa'] as int?, 'ALERTA_RESUELTA',
          'Alerta #$idAlerta marcada como atendida');
    }
    return {'ok': true, 'message': 'Alerta marcada como resuelta.'};
  }

  static Map<String, dynamic> obtenerPerfil() {
    final idUsr = ApiService.currentUser['id_usuario'];
    Map<String, dynamic>? found;
    for (final u in _users) {
      if (u['id_usuario'] == idUsr) {
        found = u;
        break;
      }
    }
    if (found != null) {
      return {
        'ok': true,
        'perfil': {
          'id_usuario': found['id_usuario'],
          'nombre_usuario': found['nombre_usuario'],
          'apellidos': found['apellidos'],
          'nombre_completo':
              '${found['nombre_usuario']} ${found['apellidos']}'.trim(),
          'correo_electronico': found['correo_electronico'],
          'id_rol': found['id_rol'],
          'nombre_rol': found['nombre_rol'],
          'nombre_empresa':
              ApiService.currentUser['empresa'] ?? 'SysMonitor Global',
          'cambio_password_requerido':
              found['cambio_password_requerido'] == true,
          'mfa_enabled': true,
        },
      };
    }

    final fullName = (ApiService.currentUser['nombre'] ?? 'Usuario').toString();
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return {
      'ok': true,
      'perfil': {
        'id_usuario': idUsr ?? 1,
        'nombre_usuario': parts.isNotEmpty ? parts.first : 'Usuario',
        'apellidos': parts.length > 1 ? parts.sublist(1).join(' ') : 'Demo',
        'nombre_completo': fullName,
        'correo_electronico': ApiService.currentUser['correo'] ?? '',
        'id_rol': ApiService.currentUser['id_rol'] ?? 4,
        'nombre_rol': ApiService.currentUser['rol'] ?? 'jefe_ti',
        'nombre_empresa':
            ApiService.currentUser['empresa'] ?? 'SysMonitor Global',
        'cambio_password_requerido':
            ApiService.currentUser['cambio_password_requerido'] == true,
        'mfa_enabled': true,
      },
    };
  }

  static Map<String, dynamic> actualizarPerfil({
    required String nombre,
    required String apellidos,
    String? nuevaContrasena,
  }) {
    final fullName = '${nombre.trim()} ${apellidos.trim()}'.trim();
    final idUsr = ApiService.currentUser['id_usuario'];
    final changedPass = nuevaContrasena != null && nuevaContrasena.isNotEmpty;

    for (final u in _users) {
      if (u['id_usuario'] == idUsr) {
        u['nombre_usuario'] = nombre.trim();
        u['apellidos'] = apellidos.trim();
        if (changedPass) {
          u['password_demo'] = nuevaContrasena;
          u['cambio_password_requerido'] = false;
        }
        break;
      }
    }

    ApiService.currentUser['nombre'] = fullName;
    if (changedPass) {
      ApiService.currentUser['cambio_password_requerido'] = false;
    }

    _log(
      ApiService.currentUser['id_empresa'] as int?,
      changedPass ? 'PASSWORD_ACTUALIZADA' : 'PERFIL_ACTUALIZADO',
      changedPass
          ? 'Contraseña inicial actualizada desde la app móvil'
          : 'Datos de perfil actualizados ($fullName)',
    );

    return {
      'ok': true,
      'message': changedPass
          ? 'Contraseña y perfil actualizados correctamente.'
          : 'Perfil actualizado correctamente.',
      'perfil': obtenerPerfil()['perfil'],
    };
  }

  static Map<String, dynamic> obtenerAuditoriaYPersonal({int? idEmpresa}) {
    final isAdmin = (ApiService.currentUser['id_rol'] as int?) == 2;
    final filtroEmp =
        isAdmin ? idEmpresa : _empresaActualId();

    final logs = filtroEmp == null
        ? _bitacora
        : _bitacora.where((l) => (l['id_empresa'] as int?) == filtroEmp);
    final users = filtroEmp == null
        ? _users
        : _users.where((u) => (u['id_empresa'] as int?) == filtroEmp);

    final cuentas = users.map((u) {
      final emp = _findEmpresa(u['id_empresa'] as int?);
      return {
        'id_usuario': u['id_usuario'],
        'id_empresa': u['id_empresa'],
        'nombre_usuario': u['nombre_usuario'],
        'apellidos': u['apellidos'],
        'nombre_completo':
            '${u['nombre_usuario'] ?? ''} ${u['apellidos'] ?? ''}'.trim(),
        'correo_electronico': u['correo_electronico'],
        'id_rol': u['id_rol'],
        'nombre_rol': u['nombre_rol'],
        'nombre_empresa': emp?['nombre_empresa'],
        'mfa_enabled': true,
        'fecha_creacion': u['fecha_creacion'] ?? _nowStr(),
      };
    }).toList();

    return {
      'ok': true,
      'id_empresa': filtroEmp,
      'total_logs': logs.length,
      'total_cuentas': cuentas.length,
      'bitacora': logs.map((e) => Map<String, dynamic>.from(e)).toList(),
      'cuentas_activas': cuentas,
    };
  }

  static Map<String, dynamic> obtenerEmpresasAdmin() {
    final enriched = _empresas.map((emp) {
      final idEmp = emp['id_empresa'] as int;
      final racksCount =
          _racks.where((r) => (r['id_empresa'] as int?) == idEmp).length;
      final personalCount = _users
          .where((u) =>
              (u['id_empresa'] as int?) == idEmp &&
              ((u['id_rol'] as int?) == 1 || (u['id_rol'] as int?) == 4))
          .length;
      return {
        ...emp,
        'total_racks': racksCount,
        'total_personal': personalCount,
      };
    }).toList();

    return {
      'ok': true,
      'total': enriched.length,
      'empresas': enriched,
      'solicitudes': _solicitudes.map((s) => Map<String, dynamic>.from(s)).toList(),
      'correos_enviados': _correos.map((c) => Map<String, dynamic>.from(c)).toList(),
    };
  }

  static Map<String, dynamic> aprobarSolicitudCorreo({
    required int idSolicitud,
    String? correoPersonalizado,
    String? passwordTemporal,
  }) {
    final idx = _solicitudes.indexWhere((s) => s['id_solicitud'] == idSolicitud);
    if (idx < 0) {
      return {'ok': false, 'error': 'Solicitud no encontrada.'};
    }
    final sol = _solicitudes[idx];
    final idEmp = sol['id_empresa'] as int;
    final dominio = (sol['slug_dominio'] ?? 'empresa.sysmonitor.com').toString();
    final nombre = (sol['nombre'] ?? 'Usuario').toString();
    final apellidos = (sol['apellidos'] ?? 'TI').toString();
    final correoFinal = (correoPersonalizado != null && correoPersonalizado.isNotEmpty)
        ? correoPersonalizado.toLowerCase()
        : '${nombre.split(' ').first.toLowerCase()}.${apellidos.split(' ').first.toLowerCase()}@$dominio';
    final passFinal = (passwordTemporal != null && passwordTemporal.isNotEmpty)
        ? passwordTemporal
        : 'Sys2026!';
    final rolStr = (sol['rol_solicitado'] ?? 'operador').toString();
    final idRol = rolStr == 'jefe_ti' ? 4 : 1;
    final newUserId = _users.length + 200;

    _users.add({
      'id_usuario': newUserId,
      'id_empresa': idEmp,
      'nombre_usuario': nombre,
      'apellidos': apellidos,
      'correo_electronico': correoFinal,
      'password_demo': passFinal,
      'id_rol': idRol,
      'nombre_rol': rolStr,
      'oauth_provider': 'institucional',
      'mfa_enabled': true,
      'cambio_password_requerido': true,
      'fecha_creacion': _nowStr(),
    });

    sol['estado'] = 'aprobada';
    sol['correo_asignado'] = correoFinal;
    sol['password_temporal'] = passFinal;

    _correos.insert(0, {
      'id_correo': _correos.length + 1,
      'id_empresa': idEmp,
      'destinatario': 'representante@$dominio',
      'asunto': 'Nueva cuenta aprobada - $correoFinal',
      'tipo_correo': 'credenciales_ti',
      'estado_smtp': 'enviado',
      'cuerpo_html':
          '<p>Correo aprobado: <b>$correoFinal</b><br>Clave temporal: <b>$passFinal</b></p>',
      'fecha_envio': _nowStr(),
    });

    _log(idEmp, 'APROBAR_SOLICITUD_CORREO',
        'SuperAdmin emitió $correoFinal ($rolStr)');

    return {
      'ok': true,
      'message': 'Correo institucional creado.',
      'credenciales_institucionales': {
        'id_usuario': newUserId,
        'correo_institucional': correoFinal,
        'password_temporal': passFinal,
        'rol': rolStr,
      },
    };
  }
}
