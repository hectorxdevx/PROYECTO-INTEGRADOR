<?php
require_once __DIR__ . '/../models/Sensor.php';
require_once __DIR__ . '/../models/Usuario.php';
require_once __DIR__ . '/../models/Empresa.php';
require_once __DIR__ . '/../models/TOTP.php';

class UserController {

    private function verificarAutenticado(): int {
        if (!isset($_SESSION['usuario_id']) || empty($_SESSION['mfa_verified'])) {
            header("Location: " . BASE_URL . "/index.php?page=login");
            exit();
        }
        return (int)$_SESSION['usuario_id'];
    }

    public function dashboard() {
        $idUsuario = $this->verificarAutenticado();
        $rolUsuario = (int)($_SESSION['rol'] ?? 1); // 4 = Jefe de TI, 1 = Operador, 2 = SuperAdmin
        if ($rolUsuario === 3) {
            header("Location: " . BASE_URL . "/index.php?page=representante");
            exit();
        }

        $sensorModel = new Sensor();
        $usuarioModel = new Usuario();
        $empresaModel = new Empresa();

        $esSuperAdmin = ($rolUsuario === 2);
        $esJefeTi = ($rolUsuario === 4 || $esSuperAdmin);
        $todasEmpresas = $esSuperAdmin ? $empresaModel->obtenerTodas() : [];

        if ($esSuperAdmin && !empty($_GET['id_empresa'])) {
            $idEmpresa = (int)$_GET['id_empresa'];
        } else {
            $idEmpresa = $_SESSION['id_empresa'] ?? null;
        }

        if (!$idEmpresa && !empty($todasEmpresas)) {
            $idEmpresa = (int)$todasEmpresas[0]['id_empresa'];
        } elseif (!$idEmpresa && !$esSuperAdmin) {
            $todasEmp = $empresaModel->obtenerTodas();
            if (!empty($todasEmp)) {
                $idEmpresa = (int)$todasEmp[0]['id_empresa'];
            }
        }

        $empresaActual = $idEmpresa ? $empresaModel->obtenerPorId((int)$idEmpresa) : null;
        $racks = $sensorModel->obtenerRacksConUltimaLectura($idEmpresa ? (int)$idEmpresa : null);
        $alertas = $sensorModel->obtenerAlertas($idEmpresa ? (int)$idEmpresa : null, false, 20);
        $historial24h = $sensorModel->obtenerHistorialLecturas($idEmpresa ? (int)$idEmpresa : null, null, 12);
        $equipoEmpresa = ($esJefeTi && $idEmpresa) ? $usuarioModel->obtenerPorEmpresa((int)$idEmpresa) : [];
        $bitacoraEmpresa = ($esJefeTi && $idEmpresa) ? $sensorModel->obtenerBitacora((int)$idEmpresa, 30) : [];

        $usuarioSesion = $usuarioModel->obtenerPorId($idUsuario);
        $cambioPasswordRequerido = !empty($usuarioSesion['cambio_password_requerido']);
        $_SESSION['cambio_password_requerido'] = $cambioPasswordRequerido ? 1 : 0;

        require_once 'views/user/dashboard.php';
    }

    /**
     * Exclusivo para Jefe de TI (rol 4) o SuperAdmin (rol 2): Dar de alta un nuevo Rack IoT en su empresa.
     */
    public function crearRack() {
        $idUsuario = $this->verificarAutenticado();
        $rolUsuario = (int)($_SESSION['rol'] ?? 1);
        $redirectSuffix = ($rolUsuario === 2 && !empty($_POST['id_empresa'])) ? '&id_empresa=' . (int)$_POST['id_empresa'] : '';

        if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($rolUsuario === 4 || $rolUsuario === 2)) {
            $idEmpresa = ($rolUsuario === 2 && !empty($_POST['id_empresa']))
                ? (int)$_POST['id_empresa']
                : (int)($_SESSION['id_empresa'] ?? 1);

            $empresaModel = new Empresa();
            if (method_exists($empresaModel, 'puedeCrearRack') && !$empresaModel->puedeCrearRack($idEmpresa)) {
                header("Location: " . BASE_URL . "/index.php?page=user" . $redirectSuffix . "&error=limite_racks");
                exit();
            }

            $codigoRack = strtoupper(htmlspecialchars(trim($_POST['codigo_rack'] ?? 'RACK-NEW')));
            $nombreRack = htmlspecialchars(trim($_POST['nombre_rack'] ?? 'Nuevo Rack'));
            $ubicacion = htmlspecialchars(trim($_POST['ubicacion'] ?? 'Site Principal'));
            $tempMax = (float)($_POST['temp_max'] ?? 27.0);
            $humMax = (float)($_POST['hum_max'] ?? 60.0);
            $kwMax = (float)($_POST['kw_max'] ?? 2.5);

            $sensorModel = new Sensor();
            $sensorModel->crearRack($idEmpresa, $codigoRack, $nombreRack, $ubicacion, $tempMax, $humMax, $kwMax);
            (new Usuario())->registrarBitacora($idEmpresa, $idUsuario, 'CREAR_RACK', "Agregó el rack $codigoRack ($nombreRack)");
        }
        header("Location: " . BASE_URL . "/index.php?page=user" . $redirectSuffix . "&msg=rack_creado");
        exit();
    }

    /**
     * Exclusivo para Jefe de TI (rol 4) o SuperAdmin (rol 2): Configurar umbrales de alerta de un Rack.
     */
    public function actualizarRack() {
        $idUsuario = $this->verificarAutenticado();
        $rolUsuario = (int)($_SESSION['rol'] ?? 1);
        $redirectSuffix = ($rolUsuario === 2 && !empty($_POST['id_empresa'])) ? '&id_empresa=' . (int)$_POST['id_empresa'] : '';

        if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($rolUsuario === 4 || $rolUsuario === 2)) {
            $idRack = (int)($_POST['id_rack'] ?? 0);
            $idEmpresa = ($rolUsuario === 2 && !empty($_POST['id_empresa']))
                ? (int)$_POST['id_empresa']
                : (int)($_SESSION['id_empresa'] ?? 1);
            $nombreRack = htmlspecialchars(trim($_POST['nombre_rack'] ?? ''));
            $ubicacion = htmlspecialchars(trim($_POST['ubicacion'] ?? ''));
            $tempMax = (float)($_POST['temp_max'] ?? 27.0);
            $humMax = (float)($_POST['hum_max'] ?? 60.0);
            $kwMax = (float)($_POST['kw_max'] ?? 2.5);

            if ($idRack > 0) {
                $sensorModel = new Sensor();
                $sensorModel->actualizarUmbralesRack($idRack, $idEmpresa, $nombreRack, $ubicacion, $tempMax, $humMax, $kwMax);
                (new Usuario())->registrarBitacora($idEmpresa, $idUsuario, 'UMBRALES_RACK', "Actualizó umbrales de Rack #$idRack (Temp máx: {$tempMax}°C)");
            }
        }
        header("Location: " . BASE_URL . "/index.php?page=user" . $redirectSuffix . "&msg=umbrales_actualizados");
        exit();
    }

    public function resolverAlerta() {
        $idUsuario = $this->verificarAutenticado();
        $rolUsuario = (int)($_SESSION['rol'] ?? 1);
        $redirectSuffix = ($rolUsuario === 2 && !empty($_GET['id_empresa'])) ? '&id_empresa=' . (int)$_GET['id_empresa'] : '';

        if (isset($_GET['id'])) {
            $idEmpresa = ($rolUsuario === 2 && !empty($_GET['id_empresa']))
                ? (int)$_GET['id_empresa']
                : (isset($_SESSION['id_empresa']) ? (int)$_SESSION['id_empresa'] : null);
            $ok = (new Sensor())->resolverAlerta((int)$_GET['id'], $idEmpresa);
            if ($ok) {
                (new Usuario())->registrarBitacora($idEmpresa, $idUsuario, 'ALERTA_RESUELTA', "Alerta #" . (int)$_GET['id'] . " marcada como atendida");
            }
        }
        header("Location: " . BASE_URL . "/index.php?page=user" . $redirectSuffix . "&msg=alerta_resuelta");
        exit();
    }

    public function simularLectura() {
        $this->verificarAutenticado();
        $rolUsuario = (int)($_SESSION['rol'] ?? 1);
        $redirectSuffix = ($rolUsuario === 2 && !empty($_POST['id_empresa'])) ? '&id_empresa=' . (int)$_POST['id_empresa'] : '';

        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $idRack = (int)($_POST['id_rack'] ?? 1);
            $temp = (float)($_POST['temperatura'] ?? 23.0);
            $hum = (float)($_POST['humedad'] ?? 45.0);
            $kw = (float)($_POST['consumo_kw'] ?? 1.2);
            $puerta = isset($_POST['puerta_abierta']) ? (int)$_POST['puerta_abierta'] : 0;

            (new Sensor())->registrarLectura($idRack, $temp, $hum, $kw, $puerta);
        }
        header("Location: " . BASE_URL . "/index.php?page=user" . $redirectSuffix . "&msg=telemetria_registrada");
        exit();
    }

    public function perfil() {
        $idUsuario = $this->verificarAutenticado();
        $usuarioModel = new Usuario();
        $usuario = $usuarioModel->obtenerPorId($idUsuario);
        if ($usuario && empty($usuario['mfa_secret'])) {
            $secreto = TOTP::generarSecreto();
            $usuarioModel->guardarSecretoMfa($idUsuario, $secreto, 1);
            $usuario['mfa_secret'] = $secreto;
        }
        $qrMfaUrl = $usuario ? TOTP::obtenerQrImageUrl($usuario['correo_electronico'], $usuario['mfa_secret'], MFA_ISSUER) : '';
        require_once 'views/user/perfil.php';
    }

    public function actualizarPerfil() {
        $idUsuario = $this->verificarAutenticado();
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $usuarioModel = new Usuario();
            $actual = $usuarioModel->obtenerPorId($idUsuario);
            $nombre = htmlspecialchars(trim($_POST['nombre_usuario'] ?? ($actual['nombre_usuario'] ?? '')));
            $apellidos = htmlspecialchars(trim($_POST['apellidos_usuario'] ?? ($actual['apellidos'] ?? '')));
            $password = trim($_POST['password'] ?? '');
            $confirm = trim($_POST['confirm_password'] ?? '');
            $redirectTo = trim($_POST['redirect_to'] ?? 'perfil');
            $allowedRedirects = ['perfil', 'user', 'admin', 'representante'];
            if (!in_array($redirectTo, $allowedRedirects, true)) {
                $redirectTo = 'perfil';
            }

            if ($password !== '') {
                if (strlen($password) < 8) {
                    header("Location: " . BASE_URL . "/index.php?page=" . $redirectTo . "&error=password_corta");
                    exit();
                }
                if ($confirm !== '' && $password !== $confirm) {
                    header("Location: " . BASE_URL . "/index.php?page=" . $redirectTo . "&error=password_no_coincide");
                    exit();
                }
            }

            $hash = $password !== '' ? password_hash($password, PASSWORD_BCRYPT) : null;

            $usuarioModel->actualizarPerfil($idUsuario, $nombre, $apellidos, $hash);
            $_SESSION['nombre_usuario'] = $nombre;
            $_SESSION['apellidos'] = $apellidos;
            if ($hash !== null) {
                $_SESSION['cambio_password_requerido'] = 0;
                $usuarioModel->registrarBitacora(
                    $_SESSION['id_empresa'] ?? null,
                    $idUsuario,
                    'PASSWORD_ACTUALIZADA',
                    'El usuario actualizó su contraseña de acceso de forma segura'
                );
            }
            $msg = $hash !== null ? 'password_actualizada' : 'perfil_actualizado';
            header("Location: " . BASE_URL . "/index.php?page=" . $redirectTo . "&msg=" . $msg);
            exit();
        }
        header("Location: " . BASE_URL . "/index.php?page=perfil");
        exit();
    }

    public function subirFoto() {
        $idUsuario = $this->verificarAutenticado();
        if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_FILES['foto'])) {
            $file = $_FILES['foto'];
            if ($file['error'] === UPLOAD_ERR_OK) {
                $ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
                if (in_array($ext, ['jpg', 'jpeg', 'png', 'webp'])) {
                    $nuevoNombre = 'avatar_' . $idUsuario . '_' . time() . '.' . $ext;
                    $destino = __DIR__ . '/../assets/uploads/' . $nuevoNombre;
                    if (move_uploaded_file($file['tmp_name'], $destino)) {
                        (new Usuario())->actualizarFoto($idUsuario, $nuevoNombre);
                        $_SESSION['foto_perfil'] = $nuevoNombre;
                    }
                }
            }
        }
        header("Location: " . BASE_URL . "/index.php?page=perfil&msg=foto_actualizada");
        exit();
    }
}

