package com.mza_agrotours.backend.config;

import com.mza_agrotours.backend.entities.AdministradorSistemas;
import com.mza_agrotours.backend.entities.Usuario;
import com.mza_agrotours.backend.entities.roles_permisos.Rol;
import com.mza_agrotours.backend.enums.RolProtegido;
import com.mza_agrotours.backend.repositories.AdministradorSistemasRepository;
import com.mza_agrotours.backend.repositories.RolRepository;
import com.mza_agrotours.backend.repositories.UsuarioRepository;
import com.mza_agrotours.backend.support.AbstractIntegrationTest;
import com.mza_agrotours.backend.support.FixtureUsuario;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

import static org.assertj.core.api.Assertions.assertThat;

@Transactional
class AdminLiderSeederIT extends AbstractIntegrationTest {

    @Autowired
    private RolRepository rolRepository;

    @Autowired
    private UsuarioRepository usuarioRepository;

    @Autowired
    private AdministradorSistemasRepository administradorSistemasRepository;

    @Autowired
    private FixtureUsuario usuarios;

    @Test
    void dadoUidVacio_cuandoCorre_entoncesNoCreaLider() {
        seeder("").run();

        assertThat(cantidadLideres()).isZero();
    }

    @Test
    void dadoUidSinUsuario_cuandoCorre_entoncesNoCreaLiderYNoFalla() {
        seeder("uid-inexistente").run();

        assertThat(cantidadLideres()).isZero();
    }

    @Test
    void dadoUsuarioRegistrado_cuandoCorre_entoncesLoPromueveALider() {
        Usuario usuario = usuarios.usuario("lider");

        seeder(usuario.getFirebaseUID()).run();

        AdministradorSistemas lider = this.administradorSistemasRepository
                .findByUsuarioAndFechaHoraBajaIsNull(usuario)
                .orElseThrow();
        assertThat(lider.getRol()).isEqualTo(rolLider());
        assertThat(lider.getFechaHoraAlta()).isNotNull();
    }

    @Test
    void dadoLiderVigente_cuandoCorreConOtroUid_entoncesNoCreaUnSegundoLider() {
        Usuario lider = usuarios.usuario("lider");
        seeder(lider.getFirebaseUID()).run();
        Usuario otro = usuarios.usuario("otro");

        seeder(otro.getFirebaseUID()).run();

        assertThat(cantidadLideres()).isEqualTo(1);
        assertThat(this.administradorSistemasRepository.existsByUsuarioAndFechaHoraBajaIsNull(otro)).isFalse();
    }

    @Test
    void dadoLiderVigente_cuandoCorreConElMismoUid_entoncesNoDuplica() {
        Usuario lider = usuarios.usuario("lider");
        AdminLiderSeeder seeder = seeder(lider.getFirebaseUID());

        seeder.run();
        seeder.run();

        assertThat(cantidadLideres()).isEqualTo(1);
    }

    @Test
    void dadoUsuarioQueYaEsAdmin_cuandoCorre_entoncesConservaSuRol() {
        AdministradorSistemas administrador = usuarios.administrador();
        Rol rolOriginal = administrador.getRol();

        seeder(administrador.getUsuario().getFirebaseUID()).run();

        assertThat(cantidadLideres()).isZero();
        assertThat(administrador.getRol()).isEqualTo(rolOriginal);
    }

    @Test
    void dadoLiderDadoDeBaja_cuandoCorre_entoncesPromueveAlNuevoUsuario() {
        AdministradorSistemas anterior = new AdministradorSistemas();
        anterior.setUsuario(usuarios.usuario("anterior"));
        anterior.setRol(rolLider());
        anterior.setFechaHoraAlta(LocalDateTime.now());
        anterior.setFechaHoraBaja(LocalDateTime.now());
        this.administradorSistemasRepository.save(anterior);
        Usuario nuevo = usuarios.usuario("nuevo");

        seeder(nuevo.getFirebaseUID()).run();

        assertThat(cantidadLideres()).isEqualTo(1);
        assertThat(this.administradorSistemasRepository.existsByUsuarioAndFechaHoraBajaIsNull(nuevo)).isTrue();
    }

    private AdminLiderSeeder seeder(String firebaseUid) {
        return new AdminLiderSeeder(firebaseUid,
                this.rolRepository,
                this.usuarioRepository,
                this.administradorSistemasRepository);
    }

    private Rol rolLider() {
        return this.rolRepository.findByNombre(RolProtegido.ADMIN_LIDER.getNombre()).orElseThrow();
    }

    private int cantidadLideres() {
        return this.administradorSistemasRepository.countByRolAndFechaHoraBajaIsNull(rolLider());
    }
}
