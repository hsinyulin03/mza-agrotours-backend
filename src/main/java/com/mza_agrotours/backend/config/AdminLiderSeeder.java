package com.mza_agrotours.backend.config;

import com.mza_agrotours.backend.entities.AdministradorSistemas;
import com.mza_agrotours.backend.entities.Usuario;
import com.mza_agrotours.backend.entities.roles_permisos.Rol;
import com.mza_agrotours.backend.enums.RolProtegido;
import com.mza_agrotours.backend.repositories.AdministradorSistemasRepository;
import com.mza_agrotours.backend.repositories.RolRepository;
import com.mza_agrotours.backend.repositories.UsuarioRepository;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.Optional;

/**
 * Promueve a Administrador Lider a un usuario ya registrado, identificado por su UID de Firebase
 * porque, a diferencia del email, no se puede reclamar registrando una cuenta sin verificar.
 * Solo actua si todavia no hay un lider vigente. Ver "Administrador líder" en deploy/README.md.
 */
@Slf4j
@Component
@Order(9)
public class AdminLiderSeeder implements CommandLineRunner {

    private final String firebaseUid;
    private final RolRepository rolRepository;
    private final UsuarioRepository usuarioRepository;
    private final AdministradorSistemasRepository administradorSistemasRepository;

    public AdminLiderSeeder(@Value("${app.admin-lider.firebase-uid}") String firebaseUid,
                            RolRepository rolRepository,
                            UsuarioRepository usuarioRepository,
                            AdministradorSistemasRepository administradorSistemasRepository) {
        this.firebaseUid = firebaseUid;
        this.rolRepository = rolRepository;
        this.usuarioRepository = usuarioRepository;
        this.administradorSistemasRepository = administradorSistemasRepository;
    }

    @Override
    public void run(String... args) {
        if (this.firebaseUid.isBlank()) {
            return;
        }

        String nombreRol = RolProtegido.ADMIN_LIDER.getNombre();
        Rol rolLider = this.rolRepository.findByNombre(nombreRol)
                .orElseThrow(() -> new IllegalStateException("Rol no encontrado: " + nombreRol));

        if (this.administradorSistemasRepository.countByRolAndFechaHoraBajaIsNull(rolLider) > 0) {
            return;
        }

        Optional<Usuario> usuario = this.usuarioRepository.findByFirebaseUIDAndFechaHoraBajaIsNull(this.firebaseUid);

        if (usuario.isEmpty()) {
            log.warn("No hay un usuario vigente con el UID de ADMIN_LIDER_FIREBASE_UID: no se creó el líder");
            return;
        }

        if (this.administradorSistemasRepository.existsByUsuarioAndFechaHoraBajaIsNull(usuario.get())) {
            log.warn("El usuario de ADMIN_LIDER_FIREBASE_UID ya es administrador con otro rol: no se creó el líder");
            return;
        }

        AdministradorSistemas lider = new AdministradorSistemas();
        lider.setUsuario(usuario.get());
        lider.setRol(rolLider);
        lider.setFechaHoraAlta(LocalDateTime.now());
        this.administradorSistemasRepository.save(lider);

        log.info("Administrador líder creado");
    }
}
