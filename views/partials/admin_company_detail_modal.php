<!-- Modal SuperAdmin: Inspección de Empresa -> Racks IoT en Vivo, Correos Activos y Bitácora -->
<div class="modal fade" id="modalDetalleEmpresa" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-xl modal-dialog-centered modal-dialog-scrollable">
        <div class="modal-content ac-bento-card border-0 p-2">
            <div class="modal-header border-0 pb-2">
                <div>
                    <div class="d-flex align-items-center gap-2 flex-wrap">
                        <h5 class="modal-title fw-bold mb-0" id="detEmpNombre">Empresa</h5>
                        <span class="ac-badge ac-badge-blue" id="detEmpPlan">PLAN</span>
                    </div>
                    <div class="small mt-1" style="color: var(--ac-text-muted);" id="detEmpMeta"></div>
                </div>
                <div class="d-flex align-items-center gap-2 ms-auto">
                    <a href="#" id="detEmpConsoleLink" class="btn btn-sm btn-primary rounded-pill px-3">
                        <i class="bi bi-hdd-rack me-1"></i> Abrir Consola IoT
                    </a>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                </div>
            </div>
            <div class="modal-body pt-1">
                <ul class="nav nav-pills gap-2 mb-3" role="tablist">
                    <li class="nav-item" role="presentation">
                        <button class="nav-link active rounded-pill px-3 fw-semibold" data-bs-toggle="pill" data-bs-target="#tabEmpRacks" type="button">
                            <i class="bi bi-hdd-rack me-1"></i> Racks IoT <span class="badge bg-light text-dark ms-1" id="detEmpRacksCount">0</span>
                        </button>
                    </li>
                    <li class="nav-item" role="presentation">
                        <button class="nav-link rounded-pill px-3 fw-semibold" data-bs-toggle="pill" data-bs-target="#tabEmpCorreos" type="button">
                            <i class="bi bi-envelope-at me-1"></i> Correos Activos <span class="badge bg-light text-dark ms-1" id="detEmpCuentasCount">0</span>
                        </button>
                    </li>
                    <li class="nav-item" role="presentation">
                        <button class="nav-link rounded-pill px-3 fw-semibold" data-bs-toggle="pill" data-bs-target="#tabEmpLogs" type="button">
                            <i class="bi bi-journal-check me-1"></i> Bitácora <span class="badge bg-light text-dark ms-1" id="detEmpLogsCount">0</span>
                        </button>
                    </li>
                </ul>

                <div class="tab-content">
                    <div class="tab-pane fade show active" id="tabEmpRacks">
                        <div class="row g-3" id="detEmpRacksBody"></div>
                    </div>
                    <div class="tab-pane fade" id="tabEmpCorreos">
                        <div class="table-responsive">
                            <table class="table align-middle mb-0">
                                <thead>
                                    <tr class="small text-uppercase" style="color: var(--ac-text-muted);">
                                        <th>Nombre</th>
                                        <th>Correo Institucional</th>
                                        <th>Rol</th>
                                        <th>MFA</th>
                                    </tr>
                                </thead>
                                <tbody id="detEmpCuentasBody"></tbody>
                            </table>
                        </div>
                    </div>
                    <div class="tab-pane fade" id="tabEmpLogs">
                        <div class="d-flex flex-column gap-2" id="detEmpLogsBody"></div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
<script>
    (function () {
        const empresasData = <?php echo json_encode(array_values($empresas ?? []), JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_AMP | JSON_HEX_QUOT); ?>;
        const racksMap = <?php echo json_encode((object)($racksPorEmpresa ?? []), JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_AMP | JSON_HEX_QUOT); ?>;
        const cuentasMap = <?php echo json_encode((object)($cuentasPorEmpresa ?? []), JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_AMP | JSON_HEX_QUOT); ?>;
        const bitacoraMap = <?php echo json_encode((object)($bitacoraPorEmpresa ?? []), JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_AMP | JSON_HEX_QUOT); ?>;
        const baseUserConsole = "<?php echo BASE_URL; ?>/index.php?page=user&id_empresa=";

        function esc(str) {
            return String(str ?? '')
                .replace(/&/g, '&amp;')
                .replace(/</g, '&lt;')
                .replace(/>/g, '&gt;')
                .replace(/"/g, '&quot;')
                .replace(/'/g, '&#039;');
        }

        function rolLabel(idRol) {
            const r = Number(idRol);
            if (r === 2) return 'SuperAdmin';
            if (r === 3) return 'Representante';
            if (r === 4) return 'Jefe TI';
            return 'Operador';
        }

        function eventBadgeClass(tipo) {
            const t = String(tipo || '').toUpperCase();
            if (t.includes('FAIL') || t.includes('LOCKOUT') || t.includes('ERROR')) return 'ac-badge-danger';
            if (t.includes('MFA') || t.includes('PASSWORD') || t.includes('APROBAR') || t.includes('PROVISION')) return 'ac-badge-success';
            if (t.includes('RACK') || t.includes('UMBRAL')) return 'ac-badge-warning';
            return 'ac-badge-blue';
        }

        window.openCompanyDetailModal = function (idEmpresa) {
            const emp = empresasData.find(e => Number(e.id_empresa) === Number(idEmpresa)) || {};
            const racks = racksMap[String(idEmpresa)] || [];
            const cuentas = cuentasMap[String(idEmpresa)] || [];
            const logs = bitacoraMap[String(idEmpresa)] || [];

            document.getElementById('detEmpNombre').textContent = emp.nombre_empresa || ('Empresa #' + idEmpresa);
            document.getElementById('detEmpPlan').textContent = String(emp.plan_suscripcion || 'corporate').toUpperCase();
            document.getElementById('detEmpMeta').textContent = '@' + (emp.slug_dominio || '') + '  •  RFC: ' + (emp.rfc_nit || '—');
            document.getElementById('detEmpConsoleLink').href = baseUserConsole + encodeURIComponent(idEmpresa);
            document.getElementById('detEmpRacksCount').textContent = racks.length;
            document.getElementById('detEmpCuentasCount').textContent = cuentas.length;
            document.getElementById('detEmpLogsCount').textContent = logs.length;

            const racksBody = document.getElementById('detEmpRacksBody');
            if (!racks.length) {
                racksBody.innerHTML = '<div class="col-12"><div class="p-4 text-center small text-muted">Esta empresa aún no tiene racks IoT registrados.</div></div>';
            } else {
                racksBody.innerHTML = racks.map(r => {
                    const lec = r.lectura || {};
                    const abierta = Number(lec.puerta_abierta || 0) === 1;
                    const estado = abierta ? 'critical' : String(r.estado || 'online');
                    const badgeCls = estado === 'critical' ? 'ac-badge-danger' : (estado === 'warning' ? 'ac-badge-warning' : 'ac-badge-success');
                    return `
                        <div class="col-md-6">
                            <div class="p-3 rounded-4 h-100" style="background: var(--ac-bg-secondary); border: 1px solid var(--ac-border);">
                                <div class="d-flex justify-content-between align-items-start mb-2">
                                    <div>
                                        <span class="ac-badge ac-badge-blue me-1">${esc(r.codigo_rack)}</span>
                                        <strong class="small">${esc(r.nombre_rack)}</strong>
                                        <div class="small text-muted mt-1"><i class="bi bi-geo-alt"></i> ${esc(r.ubicacion || 'Site Principal')}</div>
                                    </div>
                                    <span class="ac-badge ${badgeCls}">${esc(estado.toUpperCase())}</span>
                                </div>
                                <div class="row g-2 text-center mt-1">
                                    <div class="col-3">
                                        <div class="p-2 rounded-3" style="background: var(--ac-surface-solid);">
                                            <div class="fw-bold small">${esc(Number(lec.temperatura ?? 22).toFixed(1))} °C</div>
                                            <div class="text-muted" style="font-size:0.68rem;">Temp</div>
                                        </div>
                                    </div>
                                    <div class="col-3">
                                        <div class="p-2 rounded-3" style="background: var(--ac-surface-solid);">
                                            <div class="fw-bold small">${esc(Number(lec.humedad ?? 45).toFixed(0))}%</div>
                                            <div class="text-muted" style="font-size:0.68rem;">Hum</div>
                                        </div>
                                    </div>
                                    <div class="col-3">
                                        <div class="p-2 rounded-3" style="background: var(--ac-surface-solid);">
                                            <div class="fw-bold small">${esc(Number(lec.consumo_kw ?? 1.1).toFixed(2))} kW</div>
                                            <div class="text-muted" style="font-size:0.68rem;">Energía</div>
                                        </div>
                                    </div>
                                    <div class="col-3">
                                        <div class="p-2 rounded-3" style="background: var(--ac-surface-solid);">
                                            <div class="fw-bold small ${abierta ? 'text-danger' : 'text-success'}">${abierta ? 'Abierta' : 'Cerrada'}</div>
                                            <div class="text-muted" style="font-size:0.68rem;">Puerta</div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>`;
                }).join('');
            }

            const cuentasBody = document.getElementById('detEmpCuentasBody');
            if (!cuentas.length) {
                cuentasBody.innerHTML = '<tr><td colspan="4" class="text-center py-4 small text-muted">Sin cuentas activas en esta empresa.</td></tr>';
            } else {
                cuentasBody.innerHTML = cuentas.map(c => {
                    const mfaOn = Number(c.mfa_enabled || 0) === 1;
                    return `
                        <tr>
                            <td class="fw-semibold">${esc((c.nombre_usuario || '') + ' ' + (c.apellidos || ''))}</td>
                            <td><code class="text-primary fw-bold">${esc(c.correo_electronico)}</code></td>
                            <td><span class="ac-badge ac-badge-blue">${esc(rolLabel(c.id_rol))}</span></td>
                            <td><span class="ac-badge ${mfaOn ? 'ac-badge-success' : 'ac-badge-warning'}">${mfaOn ? 'MFA Activo' : 'Pendiente'}</span></td>
                        </tr>`;
                }).join('');
            }

            const logsBody = document.getElementById('detEmpLogsBody');
            if (!logs.length) {
                logsBody.innerHTML = '<div class="p-4 text-center small text-muted">Sin eventos registrados para esta empresa.</div>';
            } else {
                logsBody.innerHTML = logs.map(l => `
                    <div class="p-3 rounded-3" style="background: var(--ac-bg-secondary); border: 1px solid var(--ac-border);">
                        <div class="d-flex justify-content-between align-items-center mb-1">
                            <span class="ac-badge ${eventBadgeClass(l.tipo_evento)}">${esc(l.tipo_evento)}</span>
                            <span class="small text-muted">${esc(l.fecha_evento)}</span>
                        </div>
                        <div class="small fw-semibold">${esc(l.descripcion)}</div>
                        <div class="small text-muted mt-1">${esc(l.correo_electronico || 'Sistema')} • IP: ${esc(l.ip_origen || '—')}</div>
                    </div>`).join('');
            }

            new bootstrap.Modal(document.getElementById('modalDetalleEmpresa')).show();
        };
    })();
</script>
