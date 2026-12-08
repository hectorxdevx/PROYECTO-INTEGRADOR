<?php
require_once __DIR__ . '/../models/Usuario.php';
require_once __DIR__ . '/../models/Empresa.php';
require_once __DIR__ . '/../models/Sensor.php';
require_once __DIR__ . '/../models/Contacto.php';
require_once __DIR__ . '/../models/MailerService.php';

class AdminController {

    private function verificarSuperAdmin(): int {
        if (
            !isset($_SESSION['usuario_id']) ||
            empty($_SESSION['mfa_verified']) ||
            (int)($_SESSION['rol'] ?? 0) !== 2
        ) {
            header("Location: " . BASE_URL . "/index.php?page=login");
            exit();
        }
        return (int)$_SESSION['usuario_id'];
    }

    public function dashboard() {
        $idAdmin = $this->verificarSuperAdmin();
        $sensorModel = new Sensor();
        $empresaModel = new Empresa();
        $contactoModel = new Contacto();
        $usuarioModel = new Usuario();

        $stats = $sensorModel->obtenerEstadisticasGlobales();
        $empresas = $empresaModel->obtenerTodas();
        $solicitudesPendientes = $empresaModel->obtenerSolicitudesPendientes();
        $alertasRecientes = $sensorModel->obtenerAlertas(null, false, 12);
        $bitacora = $sensorModel->obtenerBitacora(null, 25);
        $cuentasActivas = $usuarioModel->obtenerTodos();
        $mensajesNoLeidos = $contactoModel->obtenerMensajesNoLeidos();
        $totalNoLeidos = $contactoModel->contarNoLeidos();

        $racksPorEmpresa = [];
        foreach ($sensorModel->obtenerRacksConUltimaLectura(null) as $rk) {
            $eid = (int)($rk['id_empresa'] ?? 0);
            $racksPorEmpresa[$eid][] = $rk;
        }
        $cuentasPorEmpresa = [];
        foreach ($cuentasActivas as $cta) {
            if (!empty($cta['id_empresa'])) {
                $cuentasPorEmpresa[(int)$cta['id_empresa']][] = $cta;
            }
        }
        $bitacoraPorEmpresa = [];
        foreach ($sensorModel->obtenerBitacora(null, 80) as $ev) {
            if (!empty($ev['id_empresa'])) {
                $bitacoraPorEmpresa[(int)$ev['id_empresa']][] = $ev;
            }
        }

        $adminActual = $usuarioModel->obtenerPorId($idAdmin);
        $cambioPasswordRequerido = !empty($adminActual['cambio_password_requerido']);
        $_SESSION['cambio_password_requerido'] = $cambioPasswordRequerido ? 1 : 0;

        require_once 'views/admin/dashboard.php';
    }

    public function empresas() {
        $idAdmin = $this->verificarSuperAdmin();
        $empresaModel = new Empresa();
        $mailerService = new MailerService();
        $sensorModel = new Sensor();
        $usuarioModel = new Usuario();

        $empresas = $empresaModel->obtenerTodas();
        $solicitudes = $empresaModel->obtenerSolicitudesPendientes();
        $correosAuditoria = $mailerService->obtenerCorreos(null, 30);

        $racksPorEmpresa = [];
        foreach ($sensorModel->obtenerRacksConUltimaLectura(null) as $rk) {
            $eid = (int)($rk['id_empresa'] ?? 0);
            $racksPorEmpresa[$eid][] = $rk;
        }
        $cuentasPorEmpresa = [];
        foreach ($usuarioModel->obtenerTodos() as $cta) {
            if (!empty($cta['id_empresa'])) {
                $cuentasPorEmpresa[(int)$cta['id_empresa']][] = $cta;
            }
        }
        $bitacoraPorEmpresa = [];
        foreach ($sensorModel->obtenerBitacora(null, 80) as $ev) {
            if (!empty($ev['id_empresa'])) {
                $bitacoraPorEmpresa[(int)$ev['id_empresa']][] = $ev;
            }
        }

        $adminActual = $usuarioModel->obtenerPorId($idAdmin);
        $cambioPasswordRequerido = !empty($adminActual['cambio_password_requerido']);
        $_SESSION['cambio_password_requerido'] = $cambioPasswordRequerido ? 1 : 0;

        require_once 'views/admin/empresas.php';
    }

    public function crearEmpresaDirecta() {
        $this->verificarSuperAdmin();
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            header("Location: " . BASE_URL . "/index.php?page=admin_empresas");
            exit();
        }

        $usuarioModel = new Usuario();
        $empresaModel = new Empresa();

        $nombreEmpresa = htmlspecialchars(trim($_POST['nombre_empresa'] ?? ''));
        $rfcNit = strtoupper(htmlspecialchars(trim($_POST['rfc_nit'] ?? '')));
        $slugDominio = strtolower(preg_replace('/[^a-zA-Z0-9\-]/', '', trim($_POST['slug_dominio'] ?? '')));
        $sector = htmlspecialchars(trim($_POST['sector'] ?? 'DataCenter & Cloud'));
        $telefono = htmlspecialchars(trim($_POST['telefono'] ?? ''));
        $plan = trim($_POST['plan_suscripcion'] ?? 'corporate');

        $planesValidos = defined('B2B_PLANS') ? array_keys(B2B_PLANS) : ['starter', 'corporate', 'enterprise'];
        if (!in_array($plan, $planesValidos, true)) {
            $plan = 'corporate';
        }

        $repNombre = htmlspecialchars(trim($_POST['rep_nombre'] ?? 'Representante'));
        $repApellidos = htmlspecialchars(trim($_POST['rep_apellidos'] ?? 'Legal'));
        $repCorreo = strtolower(filter_var(trim($_POST['rep_correo'] ?? ''), FILTER_SANITIZE_EMAIL));
        $repPassword = trim($_POST['rep_password'] ?? '');

        if ($nombreEmpresa === '' || $rfcNit === '' || $slugDominio === '' || !filter_var($repCorreo, FILTER_VALIDATE_EMAIL)) {
            header("Location: " . BASE_URL . "/index.php?page=admin_empresas&error=datos_invalidos");
            exit();
        }

        $rep = $usuarioModel->obtenerPorCorreo($repCorreo);
        if (!$rep) {
            if ($repPassword === '') {
                $repPassword = 'Rep' . random_int(10000, 99999) . '!';
            }
            $hash = password_hash($repPassword, PASSWORD_BCRYPT);
            $usuarioModel->guardar($repNombre, $repApellidos, $repCorreo, $hash, 3, null, 'institucional');
            $rep = $usuarioModel->obtenerPorCorreo($repCorreo);
        }

        if (!$rep) {
            header("Location: " . BASE_URL . "/index.php?page=admin_empresas&error=rep_fallido");
            exit();
        }

        $res = $empresaModel->registrarEmpresa(
            (int)$rep['id_usuario'],
            $nombreEmpresa,
            $rfcNit,
            $slugDominio,
            $sector !== '' ? $sector : 'DataCenter & Cloud',
            $telefono,
            $plan,
            $repCorreo
        );

        if (is_array($res) && !empty($res['id_empresa'])) {
            if (!empty($res['jefe_ti_credenciales'])) {
                $_SESSION['admin_ultima_empresa_creada'] = [
                    'nombre_empresa' => $res['nombre_empresa'] ?? $nombreEmpresa,
                    'dominio_institucional' => $res['dominio_institucional'] ?? ($slugDominio . '.' . INSTITUTIONAL_BASE_DOMAIN),
                    'plan' => $res['plan'] ?? $plan,
                    'correo_enviado_a' => $res['correo_enviado_a'] ?? $repCorreo,
                    'jefe_ti' => $res['jefe_ti_credenciales'],
                ];
            }
            $usuarioModel->registrarBitacora(
                (int)$res['id_empresa'],
                $_SESSION['usuario_id'] ?? null,
                'ADMIN_CREAR_EMPRESA',
                "SuperAdmin dio de alta empresa directa: $nombreEmpresa (Plan: $plan)"
            );
            header("Location: " . BASE_URL . "/index.php?page=admin_empresas&msg=empresa_creada");
            exit();
        }

        header("Location: " . BASE_URL . "/index.php?page=admin_empresas&error=error_crear_empresa");
        exit();
    }

    public function cambiarPlanEmpresa() {
        $this->verificarSuperAdmin();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $idEmpresa = (int)($_POST['id_empresa'] ?? 0);
            $nuevoPlan = trim($_POST['plan_suscripcion'] ?? '');
            $planesValidos = defined('B2B_PLANS') ? array_keys(B2B_PLANS) : ['starter', 'corporate', 'enterprise'];

            if ($idEmpresa > 0 && in_array($nuevoPlan, $planesValidos, true)) {
                $empresaModel = new Empresa();
                if ($empresaModel->cambiarPlanEmpresa($idEmpresa, $nuevoPlan)) {
                    (new Usuario())->registrarBitacora(
                        $idEmpresa,
                        $_SESSION['usuario_id'] ?? null,
                        'ADMIN_CAMBIAR_PLAN',
                        "SuperAdmin actualizó plan de empresa #$idEmpresa a $nuevoPlan"
                    );
                    header("Location: " . BASE_URL . "/index.php?page=admin_empresas&msg=plan_actualizado");
                    exit();
                }
            }
            header("Location: " . BASE_URL . "/index.php?page=admin_empresas&error=plan_invalido");
            exit();
        }
        header("Location: " . BASE_URL . "/index.php?page=admin_empresas");
        exit();
    }

    public function aprobarEmpresa() {
        $this->verificarSuperAdmin();
        $idEmpresa = (int)($_POST['id_empresa'] ?? $_GET['id'] ?? 0);
        $estado = $_POST['estado'] ?? $_GET['estado'] ?? 'aprobada';
        if ($idEmpresa > 0 && in_array($estado, ['aprobada', 'suspendida', 'pendiente'])) {
            $empresaModel = new Empresa();
            $empresaModel->cambiarEstadoEmpresa($idEmpresa, $estado);
            (new Usuario())->registrarBitacora($idEmpresa, $_SESSION['usuario_id'] ?? null, 'ADMIN_EMPRESA', "SuperAdmin cambió estado de empresa #$idEmpresa a $estado");
        }
        $redirect = $_GET['from'] ?? 'admin_empresas';
        header("Location: " . BASE_URL . "/index.php?page=" . $redirect . "&msg=empresa_actualizada");
        exit();
    }

    public function aprobarSolicitudCuenta() {
        $this->verificarSuperAdmin();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $idSolicitud = (int)($_POST['id_solicitud'] ?? 0);
            $correoPersonalizado = trim($_POST['correo_asignado'] ?? '');
            $passwordInicial = trim($_POST['password_temporal'] ?? '');

            if ($idSolicitud > 0) {
                $empresaModel = new Empresa();
                $creado = $empresaModel->aprobarYGenerarCorreoInstitucional(
                    $idSolicitud,
                    $correoPersonalizado !== '' ? $correoPersonalizado : null,
                    $passwordInicial !== '' ? $passwordInicial : null
                );

                if ($creado) {
                    (new Usuario())->registrarBitacora(
                        null,
                        $_SESSION['usuario_id'] ?? null,
                        'PROVISION_CORREO',
                        "Correo institucional generado: {$creado['correo_institucional']} ({$creado['rol']})"
                    );
                }
            }
        }
        $redirect = $_POST['redirect_to'] ?? 'admin_empresas';
        header("Location: " . BASE_URL . "/index.php?page=" . $redirect . "&msg=correo_generado");
        exit();
    }

    public function marcarMensajeLeido() {
        $this->verificarSuperAdmin();
        if (isset($_GET['id'])) {
            $contactoModel = new Contacto();
            $contactoModel->marcarComoLeido((int)$_GET['id']);
        }
        header("Location: " . BASE_URL . "/index.php?page=admin");
        exit();
    }

    public function usuarios() {
        $this->verificarSuperAdmin();
        $usuarioModel = new Usuario();
        $empresaModel = new Empresa();
        $usuarios = $usuarioModel->obtenerTodos();
        $empresas = $empresaModel->obtenerTodas();
        require_once 'views/admin/usuarios.php';
    }

    public function crearUsuario() {
        $this->verificarSuperAdmin();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $usuarioModel = new Usuario();

            $nombre = htmlspecialchars(trim($_POST['nombre'] ?? ''));
            $apellidos = htmlspecialchars(trim($_POST['apellidos'] ?? ''));
            $correo = strtolower(filter_var(trim($_POST['correo'] ?? ''), FILTER_SANITIZE_EMAIL));
            $password = $_POST['password'] ?? 'SysMonitor2026!';
            $rol = (int)($_POST['rol'] ?? 1);
            $idEmpresa = !empty($_POST['id_empresa']) ? (int)$_POST['id_empresa'] : null;

            if ($correo && !$usuarioModel->existeCorreo($correo)) {
                $hash = password_hash($password, PASSWORD_BCRYPT);
                $usuarioModel->guardar($nombre, $apellidos, $correo, $hash, $rol, $idEmpresa, 'institucional');
            }

            header("Location: " . BASE_URL . "/index.php?page=admin_users&msg=creado");
            exit();
        }
    }

    public function actualizarUsuario() {
        $this->verificarSuperAdmin();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $usuarioModel = new Usuario();

            $id = (int)($_POST['id_usuario'] ?? 0);
            $nombre = htmlspecialchars(trim($_POST['nombre'] ?? ''));
            $apellidos = htmlspecialchars(trim($_POST['apellidos'] ?? ''));
            $correo = strtolower(filter_var(trim($_POST['correo'] ?? ''), FILTER_SANITIZE_EMAIL));
            $rol = (int)($_POST['rol'] ?? 1);
            $idEmpresa = !empty($_POST['id_empresa']) ? (int)$_POST['id_empresa'] : null;

            if ($id > 0) {
                $usuarioModel->actualizar($id, $nombre, $apellidos, $correo, $rol, $idEmpresa);
            }

            header("Location: " . BASE_URL . "/index.php?page=admin_users&msg=actualizado");
            exit();
        }
    }

    public function eliminarUsuario() {
        $this->verificarSuperAdmin();
        if (isset($_GET['id'])) {
            $usuarioModel = new Usuario();
            $usuarioModel->eliminar((int)$_GET['id']);
        }
        header("Location: " . BASE_URL . "/index.php?page=admin_users");
        exit();
    }

    public function reiniciarMfaUsuario() {
        $idAdmin = $this->verificarSuperAdmin();
        $idUsuario = (int)($_GET['id'] ?? 0);
        if ($idUsuario > 0) {
            require_once __DIR__ . '/../models/TOTP.php';
            $usuarioModel = new Usuario();
            $nuevoSecreto = TOTP::generarSecreto();
            $usuarioModel->guardarSecretoMfa($idUsuario, $nuevoSecreto, 0);
            $usuarioModel->registrarBitacora(
                null,
                $idAdmin,
                'MFA_REINICIADO',
                "SuperAdmin reinició vinculación Google Authenticator del usuario #$idUsuario"
            );
        }
        header("Location: " . BASE_URL . "/index.php?page=admin_users&msg=mfa_reiniciado");
        exit();
    }
}

