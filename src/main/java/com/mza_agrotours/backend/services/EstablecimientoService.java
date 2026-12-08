package com.mza_agrotours.backend.services;

import com.mza_agrotours.backend.dtos.CondicionDTO;
import com.mza_agrotours.backend.dtos.archivo.ArchivoClaimRequest;
import com.mza_agrotours.backend.dtos.archivo.DTOFotosResponse;
import com.mza_agrotours.backend.dtos.calificacion.CalificacionPromedioParams;
import com.mza_agrotours.backend.dtos.chat.ChatInfoEstablecimientoDTO;
import com.mza_agrotours.backend.dtos.chat.ChatInfoRequest;
import com.mza_agrotours.backend.dtos.establecimiento.*;
import com.mza_agrotours.backend.entities.Archivo;
import com.mza_agrotours.backend.entities.Departamento;
import com.mza_agrotours.backend.entities.actividad.Actividad;
import com.mza_agrotours.backend.entities.actividad.ActividadRangoEtario;
import com.mza_agrotours.backend.entities.actividad.EstadoActividad;
import com.mza_agrotours.backend.entities.cultivo.TipoCultivo;
import com.mza_agrotours.backend.entities.establecimiento.Establecimiento;
import com.mza_agrotours.backend.entities.establecimiento.EstablecimientoEstado;
import com.mza_agrotours.backend.entities.establecimiento.EstadoEstablecimiento;
import com.mza_agrotours.backend.entities.productor.Productor;
import com.mza_agrotours.backend.entities.roles_permisos.Rol;
import com.mza_agrotours.backend.enums.CarpetaArchivo;
import com.mza_agrotours.backend.enums.EstadoActividadNombre;
import com.mza_agrotours.backend.enums.EstadoEstablecimientoNombre;
import com.mza_agrotours.backend.enums.TipoPermisoNombre;
import com.mza_agrotours.backend.enums.outbox.TipoOperacion;
import com.mza_agrotours.backend.exceptions.*;
import com.mza_agrotours.backend.mappers.EstablecimientoMapper;
import com.mza_agrotours.backend.repositories.*;
import com.mza_agrotours.backend.repositories.TipoCultivo.TipoCultivoRepository;
import com.mza_agrotours.backend.repositories.actividad.ActividadRepository;
import com.mza_agrotours.backend.repositories.actividad.EstadoActividadRepository;
import com.mza_agrotours.backend.services.outbox.OutboxService;
import jakarta.transaction.Transactional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.*;


@Service
public class EstablecimientoService  {
    private static final int CANTIDAD_DESTACADOS = 6;

    @Autowired
    private EstablecimientoRepository establecimientoRepository;

    @Autowired
    private CalificacionRepository calificacionRepository;

    @Autowired
    private EstadoEstablecimientoRepository estadoEstablecimientoRepository;

    @Autowired
    private DepartamentoRepository departamentoRepository;

    @Autowired
    private TipoCultivoRepository tipoCultivoRepository;

    @Autowired
    private EstablecimientoMapper establecimientoMapper;

    @Autowired
    private ArchivoService archivoService;

    @Autowired
    private RolRepository rolRepository;

    @Autowired
    private ProductorRepository productorRepository;

    @Autowired
    private ActividadRepository actividadRepository;

    @Autowired
    private EstadoActividadRepository estadoActividadRepository;

    @Autowired
    private OutboxService outboxService;

    @Autowired
    private ApplicationEventPublisher publisher;

    @Autowired
    private ChatService chatService;

    @Autowired
    private CalificacionService calificacionService;

    // ALTA ESTABLECIMIENTO
    @Transactional
    public DTODatosEstablecimiento altaAuxEstablecimiento(DTOEstablecimientoAlta dto){
        validarCuitDisponible(dto.getCuit());

        Departamento departamento = obtenerDepartamento(dto.getDepartamentoId());
        List<TipoCultivo> cultivos = obtenerCultivos(dto.getCultivos());

        Establecimiento establecimiento = establecimientoMapper.dtoEstablecimientoAltaToEstablecimiento(dto);
        establecimiento.setDepartamento(departamento);
        establecimiento.setTiposCultivos(cultivos);

        establecimiento = crearEstablecimiento(establecimiento, "Alta de establecimiento");

        return mapearADatosEstablecimiento(establecimiento);
    }

    /**
     * Completa un Establecimiento recien construido (aun sin persistir) con su estado inicial
     * ACTIVO y lo guarda. Es el unico punto de nacimiento de un Establecimiento.
     */
    @Transactional
    public Establecimiento crearEstablecimiento(Establecimiento nuevoEstablecimiento, String motivoAlta) {
        EstablecimientoEstado estadoInicial = crearEstadoInicial(motivoAlta);
        nuevoEstablecimiento.getEstados().add(estadoInicial);
        nuevoEstablecimiento.setEstadoActual(estadoInicial);

        LocalDateTime fechaHoraAlta = LocalDateTime.now();
        nuevoEstablecimiento.setFechaHoraAlta(fechaHoraAlta);

        return establecimientoRepository.save(nuevoEstablecimiento);
    }
     ////US-EST-05 BM establecimiento (modificar)
    // Obtener datos establecimiento (panel productor)
    public DTODatosEstablecimiento obtenerDatosEstablecimiento(UUID id) {
        Establecimiento establecimiento = obtenerEstablecimiento(id);
        return mapearADatosEstablecimiento(establecimiento);
    }
    @Transactional
    public DTOUpdEstablecimientoResponse modificarEstablecimiento(UUID id, DTOUpdEstablecimientoRequest dto) {
        Establecimiento establecimiento = obtenerEstablecimiento(id);

        if(establecimientoRepository.existsEstablecimientoVigenteByNombreOtherThanId(dto.getNombre(), id)) {
            throw new AppException(EstablecimientoError.ESTABLECIMIENTO_NOMBRE_YA_EXISTE);
        }

        establecimiento.setNombre(dto.getNombre());
        establecimiento.setDescripcion(dto.getDescripcion());
        establecimiento.setTelefono(dto.getTelefono());
        establecimiento.setEmail(dto.getEmail());
        sincronizarFoto(dto.getFoto(), establecimiento);
        Establecimiento guardado = establecimientoRepository.save(establecimiento);

        DTOUpdEstablecimientoResponse response = new DTOUpdEstablecimientoResponse();
        response.setMensaje("Cambios guardados exitosamente.");
        response.setDatosEstablecimiento(mapearADatosEstablecimiento(guardado));
        return response;

    }

    // US-EST-06 helper
    public List<CondicionDTO> getCondicionesDeleteEstablecimiento(UUID establecimientoId) {
        Establecimiento establecimiento = this.establecimientoRepository.findByIdAndFechaHoraBajaIsNull(establecimientoId)
                .orElseThrow(() -> new EntityNotFoundException("No se encuentra el establecimiento indicado"));

        return getCondicionesDeleteEstablecimientoHelper(establecimiento);
    }

    //// US-EST-06 BM establecimiento (baja)
    @Transactional
    public DTOBajaEstablecimientoResponse bajaEstablecimiento(UUID id) {

        Establecimiento establecimiento = obtenerEstablecimiento(id);

        validarQueNoPoseaActividadesPublicadas(establecimiento);
        establecimiento.setFechaHoraBaja(LocalDateTime.now());

        LocalDateTime fechaHoraBajaAhora = LocalDateTime.now();

        EstadoEstablecimiento estadoEstablecimiento = this.estadoEstablecimientoRepository
                .findByNombreAndFechaBajaIsNull(EstadoEstablecimientoNombre.DADO_DE_BAJA)
                        .orElseThrow(() -> new ValidacionNegocioException("No se encuentra configurado el estado DADO DE BAJA"));
        establecimiento.cambiarEstado(estadoEstablecimiento, "Baja del establecimiento");

        List<Productor> productores = this.productorRepository.findVigentesByEstablecimiento(id);
        productores.forEach(productor -> productor.setFechaHoraBaja(fechaHoraBajaAhora));
        productorRepository.saveAll(productores);

        List<Rol> roles = this.rolRepository.findVigentesEnScope(TipoPermisoNombre.PRODUCTOR, id);
        roles.forEach(rol -> rol.setFechaHoraBaja(fechaHoraBajaAhora));
        rolRepository.saveAll(roles);

        // Se desvincula la cuenta de MP para dejar de renovar (y usar) su token
        establecimiento.getCuentaMercadoPagoVigente()
                .ifPresent(cuenta -> cuenta.setFechaHoraBaja(fechaHoraBajaAhora));

        EstadoActividad estadoActividadBaja = this.estadoActividadRepository.findByNombre(EstadoActividadNombre.DADO_DE_BAJA)
                .orElseThrow(() -> new ValidacionNegocioException("No se encuentra configurado el estado DADO DE BAJA"));

        establecimiento.getActividades()
                .stream().filter(actividad -> actividad.getFechaHoraBaja() == null)
                .forEach(actividad -> {
                    actividad.setEstado(estadoActividadBaja);
                    actividad.setFechaHoraBaja(fechaHoraBajaAhora);
                });
        this.actividadRepository.saveAll(establecimiento.getActividades());

        Establecimiento eliminado = establecimientoRepository.save(establecimiento);

        publisher.publishEvent(this.outboxService.crearOutboxPendiente(eliminado.getId().toString(), TipoOperacion.QUITAR_ESTABLECIMIENTO));

        DTOBajaEstablecimientoResponse response = new DTOBajaEstablecimientoResponse();
        response.setIdestablecimiento(eliminado.getId());
        response.setMensaje("Establecimiento dado de baja exitosamente.");
        return response;
    }
    //// US-EST-01 consulta de establecimientos (vista pública / visitante)
    public Page<DTOCatalogoEstablecimientoVisitante> consultarEstablecimientosVisitantes(String busqueda, List<UUID> cultivoIds, UUID departamentoId, Pageable pageable) {
        String texto = (busqueda == null || busqueda.isBlank()) ? null : busqueda.trim();
        List<UUID> cultivosId = (cultivoIds == null || cultivoIds.isEmpty()) ? null : cultivoIds;

        Page<Establecimiento> establecimientosPage = establecimientoRepository
                .obtenerEstablecimientosActivos(texto, cultivosId, departamentoId, pageable);

        return establecimientosPage.map(this::mapearACatalogoVisitante);
    }

    // Landing: establecimientos destacados. Los que admiten reservas, por promedio bayesiano
    public List<DTOCatalogoEstablecimientoVisitante> obtenerEstablecimientosDestacados() {
        CalificacionPromedioParams calificacionPromedioParams = calificacionService.obtenerPuntajeCalificacion();
        return establecimientoRepository
                .obtenerEstablecimientosDestacados(LocalDateTime.now(),
                        calificacionPromedioParams.getPuntajeCalificacionFicticia(),
                        calificacionPromedioParams.getCantidadCalificacionesFicticias(),
                        PageRequest.of(0, CANTIDAD_DESTACADOS))
                .stream()
                .map(this::mapearACatalogoVisitante)
                .toList();
    }

    public List<DTOFiltroCultivoEstablecimiento> obtenerFiltroCultivos() {
        return establecimientoRepository.obtenerFiltroCultivos();
    }

    public List<DTOFiltroDepartamentoEstablecimiento> obtenerFiltroDepartamentos() {
        return establecimientoRepository.obtenerFiltroDepartamentos();
    }

   //// US-EST-02 consulta de un establecimiento (vista pública / visitante)
    public DTODetalleEstablecimientoVisitantes obtenerDetalleEstablecimientoVisitante(UUID id) {
        Establecimiento establecimiento = this.establecimientoRepository.obtenerEstablecimientoVigenteById(id)
                .orElseThrow(() -> new EntityNotFoundException("No se encuentra el establecimiento indicado"));
        return mapearADetalleVisitante(establecimiento);
    }

    public Map<String, ChatInfoEstablecimientoDTO> getNombresChatByUsuarioFirebaseIds(List<ChatInfoRequest> chatInfoRequests, UUID establecimientoId) {
       Establecimiento establecimiento = this.establecimientoRepository.findByIdAndFechaHoraBajaIsNull(establecimientoId)
               .orElseThrow(() -> new EstablecimientoNotFoundException("No se encuentra el establecimiento indicado"));

       return this.chatService.getNombresChatsByEstablecimientoAndUsuarioFirebaseIds(establecimiento, chatInfoRequests);
    }

    public String obtenerAutorMensaje(UUID establecimientoId, String prodFirebaseId) {
        return this.productorRepository.findNombreByEstablecimientoIdAndUsuarioFirebaseId(establecimientoId, prodFirebaseId)
                .orElseThrow(() -> new AppException(ProductorError.NOT_FOUND));
    }



    /**
     * METODOS AUXILIARES
     */
    // ALTA ESTABLECIMIENTO
    private void validarCuitDisponible(String cuit) {
        if (cuit != null && establecimientoRepository.existsByCuitAndFechaHoraBajaIsNull(cuit)) {
            throw new EntityAlreadyExistsException("Ya existe un establecimiento registrado con ese CUIT");
        }
    }

    private Departamento obtenerDepartamento(UUID departamentoId) {
        return departamentoRepository.findById(departamentoId)
                .orElseThrow(() -> new EntityNotFoundException("No se encuentra el departamento indicado"));
    }

    private List<TipoCultivo> obtenerCultivos(List<UUID> cultivosIds) {
        if (cultivosIds == null || cultivosIds.isEmpty()) {
            return new ArrayList<>();
        }

        List<TipoCultivo> cultivos = tipoCultivoRepository.findActivosByIds(cultivosIds);

        if (cultivos.size() != cultivosIds.size()) {
            throw new EntityNotFoundException("Uno o más tipos de cultivo no existen o se encuentran dados de baja");
        }

        return cultivos;
    }

    private EstablecimientoEstado crearEstadoInicial(String motivo) {
        EstadoEstablecimiento estadoActivo = estadoEstablecimientoRepository
                .findByNombreAndFechaBajaIsNull(EstadoEstablecimientoNombre.ACTIVO)
                .orElseThrow(() -> new ValidacionNegocioException("No se encuentra configurado el estado ACTIVO"));

        EstablecimientoEstado estadoInicial = new EstablecimientoEstado();
        estadoInicial.setFechaInicio(LocalDateTime.now());
        estadoInicial.setFechaFin(null);
        estadoInicial.setMotivo(motivo);
        estadoInicial.setEstadoEstablecimiento(estadoActivo);
        return estadoInicial;
    }
    // OBTENER DATOS ESTABLECIMIENTO
    private Establecimiento obtenerEstablecimiento(UUID id) {
        return establecimientoRepository.findByIdAndFechaHoraBajaIsNull(id)
                .orElseThrow(() -> new EntityNotFoundException("No se encuentra el establecimiento indicado"));
    }
    private DTODatosEstablecimiento mapearADatosEstablecimiento(Establecimiento establecimiento) {
        DTODatosEstablecimiento dto = establecimientoMapper.establecimientoToDtoDatosEstablecimiento(establecimiento);
        // Se obtienen los cultivos del establecimiento
        // y se verfica si tienen actividades activas
        dto.setCultivos(obtenerCultivosDelEstablecimiento(establecimiento));
        dto.setFoto(mapearFoto(establecimiento.getFoto()));
        return dto;
    }
    private List<DTOCultivoEstablecimientoResponse> obtenerCultivosDelEstablecimiento(Establecimiento establecimiento) {
        if (establecimiento == null || establecimiento.getTiposCultivos() == null) {
            return List.of();
        }

        return establecimiento.getTiposCultivos().stream()
                .filter(cultivo -> cultivo.getFechaHoraBaja() == null)
                .map(cultivo -> {
                    DTOCultivoEstablecimientoResponse dto = new DTOCultivoEstablecimientoResponse();
                    dto.setId(cultivo.getId());
                    dto.setNombre(cultivo.getNombre());
                    return dto;
                })
                .toList();
    }

    // CONSULTA ESTABLECIMIENTOS (catálogo y landing)
    private DTOCatalogoEstablecimientoVisitante mapearACatalogoVisitante(Establecimiento establecimiento) {
        DTOCatalogoEstablecimientoVisitante dto = establecimientoMapper
                .establecimientoToDtoConsultarEstableciminetoS(establecimiento);
        dto.setCultivos(obtenerCultivosConActividadPublicada(establecimiento));
        dto.setDptoEstablecimiento(establecimientoMapper.departamentoToDto(establecimiento.getDepartamento()));
        dto.setCantidadActividades(contarActividadesPublicadas(establecimiento));
        dto.setFoto(mapearFoto(establecimiento.getFoto()));
        return dto;
    }

    private List<DTOCultivoEstablecimientoResponse> obtenerCultivosConActividadPublicada(
            Establecimiento establecimiento) {
        Map<UUID, TipoCultivo> cultivosUnicos = new LinkedHashMap<>();

        establecimiento.getActividades().stream()
                .filter(this::esActividadPublicada)
                .flatMap(actividad -> actividad.getCultivos().stream())
                .filter(cultivo -> cultivo.getFechaHoraBaja() == null)
                .forEach(cultivo -> cultivosUnicos.putIfAbsent(cultivo.getId(), cultivo));

        return cultivosUnicos.values().stream()
                .map(c -> {
                    DTOCultivoEstablecimientoResponse dto = new DTOCultivoEstablecimientoResponse();
                    dto.setId(c.getId());
                    dto.setNombre(c.getNombre());
                    return dto;
                })
                .toList();
    }

    private List<String> obtenerNombresCultivosActivos(Establecimiento establecimiento) {
        return establecimiento.getTiposCultivos().stream()
                .filter(cultivo -> cultivo.getFechaHoraBaja() == null)
                .map(TipoCultivo::getNombre)
                .toList();
    }
    // ACTIVIDADES (compartido entre consulta, baja y detalle)
    private boolean esActividadPublicada(Actividad actividad) {
        return actividad.getFechaHoraBaja() == null
                && actividad.getEstado().getNombre() == EstadoActividadNombre.PUBLICADO;
    }

    private Integer contarActividadesPublicadas(Establecimiento establecimiento) {
        return (int) establecimiento.getActividades().stream()
                .filter(this::esActividadPublicada)
                .count();
    }

    private void validarQueNoPoseaActividadesPublicadas(Establecimiento establecimiento) {
        if (actividadRepository.existeActividadPublicadaByEstablecimientoId(establecimiento.getId())) {
            throw new ValidacionNegocioException("No se puede dar de baja el establecimiento porque posee actividades publicadas");
        }
    }
    // DETALLE ESTABLECIMIENTO
    private DTODetalleEstablecimientoVisitantes mapearADetalleVisitante(Establecimiento establecimiento) {
        DTODetalleEstablecimientoVisitantes dto =
                establecimientoMapper.establecimientoToDtoDetalleVisitantes(establecimiento);
        dto.setCultivos(obtenerCultivosConActividadPublicada(establecimiento));
        dto.setActividades(obtenerActividadesPublicadasDetalle(establecimiento));
        dto.setFoto(mapearFoto(establecimiento.getFoto()));

        return dto;
    }

    private List<DTODetalleEstablecimientoActividad> obtenerActividadesPublicadasDetalle(Establecimiento establecimiento) {
        return establecimiento.getActividades().stream()
                .filter(this::esActividadPublicada)
                .map(this::mapearAActividadDetalle)
                .toList();
    }

    private DTODetalleEstablecimientoActividad mapearAActividadDetalle(Actividad actividad) {
        DTODetalleEstablecimientoActividad dto = establecimientoMapper.actividadToDtoDetalle(actividad);

        // Cultivos asociados a la actividad
        List<DTOCultivoEstablecimientoResponse> cultivosAsociados = (actividad.getCultivos() == null)
                ? List.of()
                : actividad.getCultivos().stream()
                  .map(c -> new DTOCultivoEstablecimientoResponse(c.getId(), c.getNombre()))
                  .toList();
        dto.setCultivos(cultivosAsociados);
        // Obtener precio base vigente
        BigDecimal precioBase = obtenerPrecioBaseVigente(actividad);
        dto.setPrecioDesde(precioBase);
        dto.setFotoPortada(mapearFoto(actividad.archivoPortada()));

        dto.setCalificacionPromedio(actividad.getCalificacionPromedio());
        dto.setCantidadResenias(actividad.getCalificaciones().size());
        return dto;
    }

    private BigDecimal obtenerPrecioBaseVigente(Actividad actividad) {
        if (actividad == null || actividad.getActividadRangoEtarios() == null) {
            return null;
        }

        return actividad.getActividadRangoEtarios().stream()
                .filter(ActividadRangoEtario::isEsTarifaBase)
                .filter(r -> r.getFechaHoraBaja() == null)
                .map(ActividadRangoEtario::getPrecio)
                .findFirst()
                .orElse(null);
    }

    private List<CondicionDTO> getCondicionesDeleteEstablecimientoHelper(Establecimiento establecimiento) {
        List<CondicionDTO> condiciones = new ArrayList<>();

        if (actividadRepository.existeActividadPublicadaByEstablecimientoId(establecimiento.getId())) {
            condiciones.add(
                    new CondicionDTO(
                        "No se puede dar de baja el establecimiento porque posee actividades publicadas",
                        "No se puede dar de baja el establecimiento porque posee actividades publicadas"
                    )
            );
        }

        return List.of();
    }

    /**
     * La foto que llega es el estado final: en null se quita la actual, y si
     * es la misma key no se toca nada. Reclamar una key ya asociada fallaria.
     */
    private void sincronizarFoto(ArchivoClaimRequest pedida, Establecimiento establecimiento) {
        Archivo actual = establecimiento.getFoto();

        if (pedida == null) {
            establecimiento.setFoto(null);
            return;
        }

        if (actual != null && actual.getKey().equals(pedida.getKey())) {
            return;
        }

        establecimiento.setFoto(this.archivoService.reclamarArchivo(pedida, CarpetaArchivo.ESTABLECIMIENTOS));
    }

    private DTOFotosResponse mapearFoto(Archivo foto) {
        return this.archivoService.mapearFoto(foto);
    }
}


