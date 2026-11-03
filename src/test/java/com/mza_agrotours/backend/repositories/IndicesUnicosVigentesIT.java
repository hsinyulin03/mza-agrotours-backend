package com.mza_agrotours.backend.repositories;

import com.mza_agrotours.backend.entities.AdministradorSistemas;
import com.mza_agrotours.backend.entities.Usuario;
import com.mza_agrotours.backend.entities.cultivo.TipoCultivo;
import com.mza_agrotours.backend.entities.establecimiento.Establecimiento;
import com.mza_agrotours.backend.entities.productor.Productor;
import com.mza_agrotours.backend.entities.receta.Receta;
import com.mza_agrotours.backend.enums.Dificultad;
import com.mza_agrotours.backend.enums.DuracionNombre;
import com.mza_agrotours.backend.enums.EstadoProductorNombre;
import com.mza_agrotours.backend.repositories.TipoCultivo.TipoCultivoRepository;
import com.mza_agrotours.backend.repositories.receta.DuracionRepository;
import com.mza_agrotours.backend.repositories.receta.RecetaRepository;
import com.mza_agrotours.backend.support.AbstractIntegrationTest;
import com.mza_agrotours.backend.support.FixtureCatalogo;
import com.mza_agrotours.backend.support.FixtureEstablecimiento;
import com.mza_agrotours.backend.support.FixtureProductor;
import com.mza_agrotours.backend.support.FixtureUsuario;
import com.mza_agrotours.backend.support.Seq;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

/**
 * Indices parciales de V20261102_2200: la clave es unica solo entre filas vigentes.
 * Cada violacion aborta la transaccion en Postgres, por eso va al final de su test.
 */
@Transactional
class IndicesUnicosVigentesIT extends AbstractIntegrationTest {

    @Autowired private UsuarioRepository usuarioRepository;
    @Autowired private EstablecimientoRepository establecimientoRepository;
    @Autowired private TipoCultivoRepository tipoCultivoRepository;
    @Autowired private RecetaRepository recetaRepository;
    @Autowired private DuracionRepository duracionRepository;
    @Autowired private AdministradorSistemasRepository administradorSistemasRepository;
    @Autowired private ProductorRepository productorRepository;

    @Autowired private FixtureUsuario usuarios;
    @Autowired private FixtureEstablecimiento establecimientos;
    @Autowired private FixtureProductor productores;
    @Autowired private FixtureCatalogo catalogo;

    @Test
    void usuarioRechazaEmailVigenteRepetidoSinImportarMayusculas() {
        Usuario original = usuarios.usuario("dup");
        Usuario otro = usuarios.usuario("otro");

        otro.setEmail(original.getEmail().toUpperCase());

        assertThatThrownBy(() -> usuarioRepository.saveAndFlush(otro))
                .isInstanceOf(DataIntegrityViolationException.class);
    }

    @Test
    void usuarioAceptaEmailDeUnUsuarioDadoDeBaja() {
        Usuario original = usuarios.usuario("dup");
        original.setFechaHoraBaja(LocalDateTime.now());
        usuarioRepository.saveAndFlush(original);

        Usuario otro = usuarios.usuario("otro");
        otro.setEmail(original.getEmail());

        assertThatCode(() -> usuarioRepository.saveAndFlush(otro)).doesNotThrowAnyException();
    }

    @Test
    void establecimientoRechazaCuitVigenteRepetido() {
        Establecimiento original = establecimientos.establecimientoActivo();
        Establecimiento otro = establecimientos.establecimientoActivo();

        otro.setCuit(original.getCuit());

        assertThatThrownBy(() -> establecimientoRepository.saveAndFlush(otro))
                .isInstanceOf(DataIntegrityViolationException.class);
    }

    @Test
    void establecimientoAceptaCuitDeUnoDadoDeBaja() {
        Establecimiento original = establecimientos.establecimientoActivo();
        original.setFechaHoraBaja(LocalDateTime.now());
        establecimientoRepository.saveAndFlush(original);

        Establecimiento otro = establecimientos.establecimientoActivo();
        otro.setCuit(original.getCuit());

        assertThatCode(() -> establecimientoRepository.saveAndFlush(otro)).doesNotThrowAnyException();
    }

    @Test
    void tipoCultivoRechazaNombreVigenteRepetidoSinImportarMayusculas() {
        TipoCultivo original = tipoCultivoRepository.saveAndFlush(tipoCultivo("Olivo " + Seq.next()));

        TipoCultivo otro = tipoCultivo(original.getNombre().toUpperCase());

        assertThatThrownBy(() -> tipoCultivoRepository.saveAndFlush(otro))
                .isInstanceOf(DataIntegrityViolationException.class);
    }

    @Test
    void tipoCultivoAceptaNombreDeUnoDadoDeBaja() {
        TipoCultivo original = tipoCultivo("Olivo " + Seq.next());
        original.setFechaHoraBaja(LocalDateTime.now());
        tipoCultivoRepository.saveAndFlush(original);

        TipoCultivo otro = tipoCultivo(original.getNombre());

        assertThatCode(() -> tipoCultivoRepository.saveAndFlush(otro)).doesNotThrowAnyException();
    }

    @Test
    void recetaRechazaNombreVigenteRepetidoSinImportarMayusculas() {
        Receta original = recetaRepository.saveAndFlush(receta("Tapenade " + Seq.next()));

        Receta otra = receta(original.getNombre().toUpperCase());

        assertThatThrownBy(() -> recetaRepository.saveAndFlush(otra))
                .isInstanceOf(DataIntegrityViolationException.class);
    }

    @Test
    void recetaAceptaNombreDeUnaDadaDeBaja() {
        Receta original = receta("Tapenade " + Seq.next());
        original.setFechaHoraBaja(LocalDateTime.now());
        recetaRepository.saveAndFlush(original);

        Receta otra = receta(original.getNombre());

        assertThatCode(() -> recetaRepository.saveAndFlush(otra)).doesNotThrowAnyException();
    }

    @Test
    void administradorRechazaSegundoVigenteParaElMismoUsuario() {
        AdministradorSistemas original = usuarios.administrador();

        AdministradorSistemas otro = administrador(original.getUsuario());

        assertThatThrownBy(() -> administradorSistemasRepository.saveAndFlush(otro))
                .isInstanceOf(DataIntegrityViolationException.class);
    }

    @Test
    void administradorAceptaNuevoAltaTrasLaBaja() {
        AdministradorSistemas original = usuarios.administrador();
        original.setFechaHoraBaja(LocalDateTime.now());
        administradorSistemasRepository.saveAndFlush(original);

        AdministradorSistemas otro = administrador(original.getUsuario());

        assertThatCode(() -> administradorSistemasRepository.saveAndFlush(otro)).doesNotThrowAnyException();
    }

    @Test
    void productorRechazaSegundoVigenteDelMismoUsuarioEnElEstablecimiento() {
        Establecimiento establecimiento = establecimientos.establecimientoActivo();
        Productor original = productores.productorDe(establecimiento);

        Productor otro = productor(original.getUsuario(), establecimiento);

        assertThatThrownBy(() -> productorRepository.saveAndFlush(otro))
                .isInstanceOf(DataIntegrityViolationException.class);
    }

    @Test
    void productorAceptaElMismoUsuarioEnOtroEstablecimiento() {
        Productor original = productores.productorDe(establecimientos.establecimientoActivo());

        Productor otro = productor(original.getUsuario(), establecimientos.establecimientoActivo());

        assertThatCode(() -> productorRepository.saveAndFlush(otro)).doesNotThrowAnyException();
    }

    @Test
    void productorAceptaNuevoAltaTrasLaBaja() {
        Establecimiento establecimiento = establecimientos.establecimientoActivo();
        Productor original = productores.productorDe(establecimiento);
        original.setFechaHoraBaja(LocalDateTime.now());
        productorRepository.saveAndFlush(original);

        Productor otro = productor(original.getUsuario(), establecimiento);

        assertThatCode(() -> productorRepository.saveAndFlush(otro)).doesNotThrowAnyException();
    }

    private TipoCultivo tipoCultivo(String nombre) {
        TipoCultivo tipoCultivo = new TipoCultivo();
        tipoCultivo.setNombre(nombre);
        tipoCultivo.setDescripcion("Cultivo de prueba");
        tipoCultivo.setPorcionReferencia("100 g");
        return tipoCultivo;
    }

    private Receta receta(String nombre) {
        Receta receta = new Receta();
        receta.setNombre(nombre);
        receta.setDescripcion("Receta de prueba");
        receta.setPorciones(2);
        receta.setTiempoMinsAprox(15);
        receta.setDificultad(Dificultad.FACIL);
        receta.setDuracion(duracionRepository.findByNombre(DuracionNombre.RAPIDA)
                .orElseThrow(() -> new IllegalStateException("DuracionSeeder no creo RAPIDA")));
        return receta;
    }

    private AdministradorSistemas administrador(Usuario usuario) {
        AdministradorSistemas administrador = new AdministradorSistemas();
        administrador.setUsuario(usuario);
        administrador.setRol(catalogo.rolAdmin());
        administrador.setFechaHoraAlta(LocalDateTime.now());
        return administrador;
    }

    private Productor productor(Usuario usuario, Establecimiento establecimiento) {
        Productor productor = new Productor();
        productor.setFechaHoraAlta(LocalDateTime.now());
        productor.setEstablecimiento(establecimiento);
        productor.setUsuario(usuario);
        productor.setRol(catalogo.rolProductor());
        productor.cambiarEstado(catalogo.estadoProductor(EstadoProductorNombre.ACTIVO),
                "Alta de prueba", LocalDateTime.now(), null);
        return productor;
    }
}
