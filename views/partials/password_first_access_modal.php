<?php if (!empty($cambioPasswordRequerido)): ?>
<!-- Modal de Primer Acceso: Recomendación de cambio de contraseña temporal -->
<div class="modal fade" id="modalPrimerAccesoPassword" tabindex="-1" aria-labelledby="modalPrimerAccesoLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content ac-bento-card border-0 shadow-lg">
            <div class="modal-header border-0 pb-1">
                <div class="d-flex align-items-center gap-2">
                    <span class="ac-badge ac-badge-warning"><i class="bi bi-key-fill me-1"></i> Primer Acceso</span>
                    <h5 class="modal-title fw-bold mb-0" id="modalPrimerAccesoLabel">Actualiza tu contraseña</h5>
                </div>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
            </div>
            <form action="<?php echo BASE_URL; ?>/index.php?page=perfil_actualizar" method="POST" id="formPrimerAccesoPass">
                <input type="hidden" name="redirect_to" value="<?php echo htmlspecialchars($redirectAfterPasswordChange ?? 'user'); ?>">
                <input type="hidden" name="nombre_usuario" value="<?php echo htmlspecialchars($_SESSION['nombre_usuario'] ?? ''); ?>">
                <input type="hidden" name="apellidos_usuario" value="<?php echo htmlspecialchars($_SESSION['apellidos'] ?? ''); ?>">
                <div class="modal-body pt-2">
                    <p class="small mb-3" style="color: var(--ac-text-muted);">
                        Ingresaste con una contraseña temporal emitida por tu institución. Por seguridad Zero-Trust, te recomendamos establecer una contraseña personal ahora. Una vez actualizada, este aviso no volverá a aparecer.
                    </p>
                    <div class="mb-3">
                        <label class="ac-label">Nueva contraseña (mínimo 8 caracteres)</label>
                        <input type="password" name="password" id="primerAccesoPass1" class="form-control rounded-3" minlength="8" placeholder="Mínimo 8 caracteres" required>
                    </div>
                    <div class="mb-2">
                        <label class="ac-label">Confirmar nueva contraseña</label>
                        <input type="password" name="confirm_password" id="primerAccesoPass2" class="form-control rounded-3" minlength="8" placeholder="Repite tu contraseña" required>
                    </div>
                    <div id="primerAccesoPassError" class="small text-danger d-none mt-1">
                        Las contraseñas no coinciden.
                    </div>
                </div>
                <div class="modal-footer border-0 pt-0">
                    <button type="button" class="btn btn-light rounded-3" data-bs-dismiss="modal">Más tarde</button>
                    <button type="submit" class="ac-btn-primary py-2 px-4">
                        <i class="bi bi-shield-check me-1"></i> Guardar contraseña
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>
<script>
    document.addEventListener('DOMContentLoaded', function() {
        var elModal = document.getElementById('modalPrimerAccesoPassword');
        if (elModal && typeof bootstrap !== 'undefined') {
            new bootstrap.Modal(elModal).show();
        }
        var form = document.getElementById('formPrimerAccesoPass');
        if (form) {
            form.addEventListener('submit', function(e) {
                var p1 = document.getElementById('primerAccesoPass1').value;
                var p2 = document.getElementById('primerAccesoPass2').value;
                var err = document.getElementById('primerAccesoPassError');
                if (p1.length < 8) {
                    e.preventDefault();
                    err.textContent = 'La contraseña debe tener al menos 8 caracteres.';
                    err.classList.remove('d-none');
                    return;
                }
                if (p1 !== p2) {
                    e.preventDefault();
                    err.textContent = 'Las contraseñas no coinciden.';
                    err.classList.remove('d-none');
                } else {
                    err.classList.add('d-none');
                }
            });
        }
    });
</script>
<?php endif; ?>
