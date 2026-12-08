import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/audit_team_sheet.dart';
import '../widgets/dashboard_modals.dart';
import '../widgets/superadmin_company_sheet.dart';
import 'tabs/alerts_tab.dart';
import 'tabs/company_tab.dart';
import 'tabs/home_tab.dart';
import 'tabs/profile_tab.dart';
import 'tabs/racks_tab.dart';

enum _DashboardTabType { inicio, racks, empresa, alertas, perfil }

/// PANTALLA 4: Dashboard Modular Adaptativo por Rol B2B + Perfil MFA + Alertas Críticas en Vivo
class DashboardScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const DashboardScreen({super.key, required this.onToggleTheme});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Map<String, dynamic>> _racks = [];
  List<Map<String, dynamic>> _alertas = [];
  Map<String, dynamic> _resumenEmpresa = {};
  Map<String, dynamic> _adminEmpresasData = {};
  Map<String, dynamic> _auditData = {};
  Map<String, dynamic> _perfil = {};

  int _selectedRackIndex = 0;
  int _bottomNavIndex = 0;
  bool _slideForward = true;
  String _selectedRange = '24h';
  bool _loading = true;
  bool _soloAlertasActivas = true;
  bool _firstAccessPromptShown = false;

  // Monitor de alertas críticas en tiempo real
  Timer? _alertTimer;
  final Set<int> _notifiedCriticalIds = <int>{};
  Map<String, dynamic>? _liveCriticalBanner;

  int get _idRol => parseInt(ApiService.currentUser['id_rol'], 4);

  /// Navegación estricta según el modelo de negocio B2B:
  /// - Representante (3): Empresa y Perfil (sin sensores).
  /// - Operador (1): Inicio, Alertas y Perfil.
  /// - Jefe de TI (4): Inicio, Racks, Alertas y Perfil.
  /// - SuperAdmin (2): Inicio, Racks, Empresa, Alertas y Perfil.
  List<_DashboardTabType> get _visibleTabs {
    switch (_idRol) {
      case 3:
        return const [_DashboardTabType.empresa, _DashboardTabType.perfil];
      case 1:
        return const [
          _DashboardTabType.inicio,
          _DashboardTabType.alertas,
          _DashboardTabType.perfil,
        ];
      case 2:
        return const [
          _DashboardTabType.inicio,
          _DashboardTabType.racks,
          _DashboardTabType.empresa,
          _DashboardTabType.alertas,
          _DashboardTabType.perfil,
        ];
      default: // Jefe de TI (4)
        return const [
          _DashboardTabType.inicio,
          _DashboardTabType.racks,
          _DashboardTabType.alertas,
          _DashboardTabType.perfil,
        ];
    }
  }

  bool get _puedeGestionarRacks => _idRol == 2 || _idRol == 4;
  bool get _puedeVerSensores => _idRol != 3;

  @override
  void initState() {
    super.initState();
    _cargarTodo(initial: true);
    if (_puedeVerSensores) {
      _alertTimer = Timer.periodic(
        const Duration(seconds: 15),
        (_) => _verificarAlertasEnVivo(),
      );
    }
  }

  @override
  void dispose() {
    _alertTimer?.cancel();
    super.dispose();
  }

  Future<void> _cargarTodo({bool initial = false}) async {
    if (mounted) setState(() => _loading = true);
    final results = await Future.wait([
      _puedeVerSensores
          ? ApiService.obtenerRacks()
          : Future.value(<Map<String, dynamic>>[]),
      _puedeVerSensores
          ? ApiService.obtenerAlertas()
          : Future.value(<Map<String, dynamic>>[]),
      ApiService.obtenerResumenEmpresa(),
      ApiService.obtenerPerfil(),
      _puedeGestionarRacks
          ? ApiService.obtenerAuditoriaYPersonal()
          : Future.value(<String, dynamic>{}),
      _idRol == 2
          ? ApiService.obtenerEmpresasAdmin()
          : Future.value(<String, dynamic>{}),
    ]);
    if (!mounted) return;

    final racks = results[0] as List<Map<String, dynamic>>;
    final alertas = results[1] as List<Map<String, dynamic>>;
    final resumen = results[2] as Map<String, dynamic>;
    final perfilRes = results[3] as Map<String, dynamic>;
    final auditRes = results[4] as Map<String, dynamic>;
    final adminEmpRes = results[5] as Map<String, dynamic>;
    final perfil = (perfilRes['perfil'] is Map)
        ? Map<String, dynamic>.from(perfilRes['perfil'] as Map)
        : <String, dynamic>{};

    _detectarAlertaCritica(alertas, announceFirstCritical: initial);

    setState(() {
      _racks = racks;
      _alertas = alertas;
      _resumenEmpresa = resumen;
      _perfil = perfil;
      _auditData = auditRes;
      _adminEmpresasData = adminEmpRes;
      if (_selectedRackIndex >= _racks.length) {
        _selectedRackIndex = 0;
      }
      if (_bottomNavIndex >= _visibleTabs.length) {
        _bottomNavIndex = 0;
      }
      _loading = false;
    });

    final requiereCambio = perfil['cambio_password_requerido'] == true ||
        ApiService.currentUser['cambio_password_requerido'] == true;
    if (requiereCambio && !_firstAccessPromptShown && mounted) {
      _firstAccessPromptShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        DashboardModals.openFirstAccessPasswordModal(
          context: context,
          colors: AppColors.of(context),
          perfil: _perfil,
          onUpdated: () => _cargarTodo(),
          onSnack: _snack,
        );
      });
    }
  }

  Future<void> _verificarAlertasEnVivo() async {
    if (!_puedeVerSensores || !mounted) return;
    final alertas = await ApiService.obtenerAlertas();
    if (!mounted) return;
    _detectarAlertaCritica(alertas, announceFirstCritical: true);
    setState(() => _alertas = alertas);
  }

  void _detectarAlertaCritica(
    List<Map<String, dynamic>> alertas, {
    required bool announceFirstCritical,
  }) {
    final activasCriticas = alertas
        .where((a) =>
            parseInt(a['resuelta']) == 0 &&
            (a['nivel'] ?? '').toString() == 'critical')
        .toList();

    for (final alerta in activasCriticas) {
      final id = parseInt(alerta['id_alerta']);
      if (id > 0 && !_notifiedCriticalIds.contains(id)) {
        _notifiedCriticalIds.add(id);
        if (announceFirstCritical) {
          HapticFeedback.heavyImpact();
          SystemSound.play(SystemSoundType.alert);
          _liveCriticalBanner = alerta;
          break;
        }
      }
    }
  }

  void _goToTab(_DashboardTabType target) {
    final idx = _visibleTabs.indexOf(target);
    if (idx >= 0 && idx != _bottomNavIndex) {
      HapticFeedback.lightImpact();
      setState(() {
        _slideForward = idx >= _bottomNavIndex;
        _bottomNavIndex = idx;
      });
    }
  }

  void _cerrarSesion() {
    HapticFeedback.mediumImpact();
    _alertTimer?.cancel();
    ApiService.logout();
    final nav = Navigator.of(context);
    nav.pushNamedAndRemoveUntil('/', (_) => false);
    nav.pushNamed('/login');
  }

  void _snack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.redAccent : null,
      ),
    );
  }

  Future<void> _resolverAlerta(int idAlerta) async {
    final res = await ApiService.resolverAlerta(idAlerta);
    if (!mounted) return;
    if (res['ok'] == true) {
      if (_liveCriticalBanner != null &&
          parseInt(_liveCriticalBanner!['id_alerta']) == idAlerta) {
        _liveCriticalBanner = null;
      }
      await _cargarTodo();
      _snack('Alerta marcada como resuelta.');
    } else {
      _snack((res['error'] ?? 'No se pudo resolver la alerta.').toString(),
          isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final tabs = _visibleTabs;
    final safeNavIdx = _bottomNavIndex.clamp(0, tabs.length - 1);
    final currentTab = tabs[safeNavIdx];
    final activeAlertsCount =
        _alertas.where((a) => parseInt(a['resuelta']) == 0).length;

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Banner emergente en tiempo real para alertas críticas
            if (_liveCriticalBanner != null && _puedeVerSensores)
              _buildCriticalAlertBanner(colors, _liveCriticalBanner!),
            Expanded(
              child: ClipRect(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  layoutBuilder: (currentChild, previousChildren) => Stack(
                    fit: StackFit.expand,
                    alignment: Alignment.topCenter,
                    children: [
                      ...previousChildren,
                      if (currentChild != null) currentChild,
                    ],
                  ),
                  transitionBuilder: (child, anim) {
                    final isIncoming = child.key == ValueKey(currentTab);
                    final beginOffset = isIncoming
                        ? Offset(_slideForward ? 1.0 : -1.0, 0.0)
                        : Offset(_slideForward ? -0.30 : 0.30, 0.0);
                    final curved = CurvedAnimation(
                      parent: anim,
                      curve: Curves.easeOutCubic,
                      reverseCurve: Curves.easeInCubic,
                    );
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: beginOffset,
                        end: Offset.zero,
                      ).animate(curved),
                      child: FadeTransition(
                        opacity: isIncoming
                            ? Tween<double>(begin: 0.45, end: 1.0)
                                .animate(curved)
                            : curved,
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey(currentTab),
                    child: ColoredBox(
                      color: colors.bg,
                      child: RefreshIndicator(
                        onRefresh: () => _cargarTodo(),
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20.0, vertical: 14.0),
                          child: _buildTabBody(currentTab, colors),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: safeNavIdx,
        onTap: (i) {
          if (i == _bottomNavIndex) return;
          HapticFeedback.lightImpact();
          setState(() {
            _slideForward = i > _bottomNavIndex;
            _bottomNavIndex = i;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: colors.card,
        selectedItemColor: colors.primaryBlue,
        unselectedItemColor: colors.muted,
        selectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5),
        unselectedLabelStyle: const TextStyle(fontSize: 11.5),
        items: tabs
            .map((t) => _buildNavItem(t, activeAlertsCount))
            .toList(growable: false),
      ),
    );
  }

  Widget _buildCriticalAlertBanner(
    AppColors colors,
    Map<String, dynamic> alerta,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 2),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.redAccent,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.redAccent.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.notifications_active_rounded,
              color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _liveCriticalBanner = null);
                _goToTab(_DashboardTabType.alertas);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ALERTA CRÍTICA EN VIVO',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                    ),
                  ),
                  Text(
                    (alerta['mensaje'] ?? 'Incidente crítico detectado')
                        .toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _liveCriticalBanner = null),
            icon: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(
    _DashboardTabType tab,
    int activeAlertsCount,
  ) {
    switch (tab) {
      case _DashboardTabType.inicio:
        return const BottomNavigationBarItem(
          icon: Icon(Icons.grid_view_rounded),
          label: 'Inicio',
        );
      case _DashboardTabType.racks:
        return const BottomNavigationBarItem(
          icon: Icon(Icons.dns_outlined),
          label: 'Racks',
        );
      case _DashboardTabType.empresa:
        return BottomNavigationBarItem(
          icon: const Icon(Icons.business_rounded),
          label: _idRol == 2 ? 'Empresas' : 'Empresa',
        );
      case _DashboardTabType.alertas:
        return BottomNavigationBarItem(
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_none_rounded),
              if (activeAlertsCount > 0)
                Positioned(
                  right: -6,
                  top: -4,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$activeAlertsCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          label: 'Alertas',
        );
      case _DashboardTabType.perfil:
        return const BottomNavigationBarItem(
          icon: Icon(Icons.person_outline_rounded),
          label: 'Perfil',
        );
    }
  }

  Widget _buildTabBody(_DashboardTabType tab, AppColors colors) {
    switch (tab) {
      case _DashboardTabType.inicio:
        return HomeTab(
          colors: colors,
          racks: _racks,
          alertas: _alertas,
          resumenEmpresa: _resumenEmpresa,
          auditData: _auditData,
          selectedRackIndex: _selectedRackIndex,
          selectedRange: _selectedRange,
          loading: _loading,
          puedeGestionarRacks: _puedeGestionarRacks,
          onToggleTheme: widget.onToggleTheme,
          onSelectRack: (i) => setState(() => _selectedRackIndex = i),
          onSelectRange: (r) => setState(() => _selectedRange = r),
          onRefresh: () => _cargarTodo(),
          onOpenProfile: () => _goToTab(_DashboardTabType.perfil),
          onOpenCompany: _visibleTabs.contains(_DashboardTabType.empresa)
              ? () => _goToTab(_DashboardTabType.empresa)
              : null,
          onOpenAlerts: () => _goToTab(_DashboardTabType.alertas),
          onOpenBitacoraMfa: () => DashboardModals.showMfaDialog(
            context: context,
            colors: colors,
            onOpenProfile: () => _goToTab(_DashboardTabType.perfil),
          ),
          onOpenAudit: _puedeGestionarRacks
              ? () => AuditTeamSheet.show(
                    context: context,
                    colors: colors,
                    initialData: _auditData,
                    titulo: _idRol == 2
                        ? 'Bitácora Global & Correos'
                        : 'Bitácora & Correos Activos',
                  )
              : null,
          onEditRack: (rack) => DashboardModals.openRackModal(
            context: context,
            colors: colors,
            rackEditar: rack,
            onSaved: () => _cargarTodo(),
            onSnack: _snack,
          ),
          onSnack: _snack,
        );
      case _DashboardTabType.racks:
        return RacksTab(
          colors: colors,
          racks: _racks,
          puedeGestionarRacks: _puedeGestionarRacks,
          onCreateRack: () => DashboardModals.openRackModal(
            context: context,
            colors: colors,
            onSaved: () => _cargarTodo(),
            onSnack: _snack,
          ),
          onEditRack: (rack) => DashboardModals.openRackModal(
            context: context,
            colors: colors,
            rackEditar: rack,
            onSaved: () => _cargarTodo(),
            onSnack: _snack,
          ),
          onSimulateEsp32: (rack) => DashboardModals.openSimulateEsp32Modal(
            context: context,
            colors: colors,
            rack: rack,
            onSimulated: () => _cargarTodo(initial: true),
            onSnack: _snack,
          ),
        );
      case _DashboardTabType.empresa:
        return CompanyTab(
          colors: colors,
          resumenEmpresa: _resumenEmpresa,
          isSuperAdmin: _idRol == 2,
          adminEmpresasData: _adminEmpresasData,
          onToggleTheme: widget.onToggleTheme,
          onUpgradePlan: (plan) => DashboardModals.openUpgradePlanModal(
            context: context,
            colors: colors,
            planActual: plan,
            onUpdated: () => _cargarTodo(),
            onSnack: _snack,
          ),
          onAddCompany: () => DashboardModals.openAddCompanyModal(
            context: context,
            colors: colors,
            onCreated: () => _cargarTodo(),
            onSnack: _snack,
          ),
          onRequestEmail: (dominio) => DashboardModals.openRequestEmailModal(
            context: context,
            colors: colors,
            dominio: dominio,
            onRequested: () => _cargarTodo(),
            onSnack: _snack,
          ),
          onPreviewEmail: (mail) => DashboardModals.showEmailPreview(
            context: context,
            colors: colors,
            mail: mail,
          ),
          onInspectCompany: _idRol == 2
              ? (emp) => SuperAdminCompanySheet.show(
                    context: context,
                    colors: colors,
                    empresa: emp,
                  )
              : null,
          onApproveSolicitud: _idRol == 2
              ? (sol) => DashboardModals.openApproveSolicitudModal(
                    context: context,
                    colors: colors,
                    solicitud: sol,
                    onApproved: () => _cargarTodo(),
                    onSnack: _snack,
                  )
              : null,
        );
      case _DashboardTabType.alertas:
        return AlertsTab(
          colors: colors,
          alertas: _alertas,
          soloActivas: _soloAlertasActivas,
          onToggleSoloActivas: (v) => setState(() => _soloAlertasActivas = v),
          onResolveAlert: _resolverAlerta,
        );
      case _DashboardTabType.perfil:
        return ProfileTab(
          colors: colors,
          perfil: _perfil,
          onToggleTheme: widget.onToggleTheme,
          onLogout: _cerrarSesion,
          onProfileUpdated: () => _cargarTodo(),
          onSnack: _snack,
        );
    }
  }
}
