package com.mza_agrotours.backend.security;

import com.mza_agrotours.backend.enums.PermisoCodigo;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.cors.CorsConfiguration;

import java.util.List;

@Configuration
@EnableWebSecurity
@EnableMethodSecurity
public class SecurityConfig {
    private final FirebaseTokenFilter firebaseTokenFilter;

    private static final String ROL_ADMIN_LIDER = "Administrador Líder";

    public SecurityConfig(FirebaseTokenFilter firebaseTokenFilter) {
        this.firebaseTokenFilter = firebaseTokenFilter;
    }

    @Bean
    public SecurityFilterChain securityFilterChain(
            HttpSecurity http,
            @Value("${app.cors.allowed-origins}")
            List<String> allowedOrigins) throws Exception {
        http
                .cors(cors -> cors.configurationSource(request -> {
                    CorsConfiguration config = new CorsConfiguration();
                    config.setAllowedOrigins(allowedOrigins);
                    config.setAllowedMethods(List.of("*"));
                    config.setAllowedHeaders(List.of("*"));
                    return config;
                }))
                .csrf(AbstractHttpConfigurer::disable)
                .sessionManagement(sm -> sm.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(auth -> auth
                        // Administradores
                        // TODO: añadir prefijo de ruta /admin por ej /admin/administradores-sistemas
                        // Discusion: el endpoint /admin/administradores-sistemas nos dice el scope (admin)
                        // y el recurso sobre el que se desea leer o modificar (administradores-sistemas)
                        .requestMatchers("/administradores-sistemas/").hasAuthority(PermisoCodigo.LEER_ADMIN.name())
                        .requestMatchers("/administradores-sistemas/**").hasAuthority(PermisoCodigo.GESTIONAR_ADMIN.name())

                        // Roles
                        .requestMatchers(HttpMethod.GET, "/admin/roles").hasAuthority(PermisoCodigo.LEER_ROLES_ADMIN.name())
                        .requestMatchers("/admin/roles").hasRole(ROL_ADMIN_LIDER)
                        .requestMatchers("/admin/roles/**").hasRole(ROL_ADMIN_LIDER)

                        // Administrador de establecimientos
                        .requestMatchers("/admin/establecimientos/**").hasAuthority(PermisoCodigo.LEER_ESTABLECIMIENTO.name())
                        .requestMatchers("/admin/establecimientos").hasAuthority(PermisoCodigo.GESTIONAR_ESTABLECIMIENTO.name())

                        // Pais y departamento
                        .requestMatchers("/pais/**").permitAll()
                        .requestMatchers("/departamentos/**").permitAll()
                        .requestMatchers("/clima/**").permitAll()

                        // Usuario
                        .requestMatchers("/usuario/create").permitAll()
                        .requestMatchers("/usuario/**").authenticated()

                        // Solicitudes
                        .requestMatchers("/solicitudes-establecimiento/me/**").authenticated()
                        .requestMatchers("/solicitudes-establecimiento/").hasAuthority(PermisoCodigo.LEER_SOLICITUD_ESTABLECIMIENTO.name())
                        .requestMatchers("/solicitudes-establecimiento/observar/**").hasAuthority(PermisoCodigo.GESTIONAR_SOLICITUD_ESTABLECIMIENTO.name())
                        // Las pruebas viven en una carpeta privada: la url firmada la pide
                        // quien puede leer la solicitud, no cualquier autenticado.
                        .requestMatchers(HttpMethod.GET, "/solicitudes-establecimiento/*/pruebas/*/url").hasAuthority(PermisoCodigo.LEER_SOLICITUD_ESTABLECIMIENTO.name())

                        .requestMatchers(HttpMethod.GET,"/establecimientos/catalogo").permitAll()
                        .requestMatchers(HttpMethod.GET,"/establecimientos/destacados").permitAll()
                        .requestMatchers(HttpMethod.GET,"/establecimientos/filtros/cultivos").permitAll()
                        .requestMatchers(HttpMethod.GET,"/establecimientos/filtros/departamentos").permitAll()
                        .requestMatchers(HttpMethod.GET,"/establecimientos/*/departamentos").permitAll()
                        .requestMatchers(HttpMethod.GET,"/establecimientos/*/detalle").permitAll()

                        .requestMatchers(HttpMethod.GET,"/admin/recetas/*").hasAuthority(PermisoCodigo.LEER_RECETAS.name())
                        .requestMatchers("/admin/recetas/**").hasAuthority(PermisoCodigo.GESTIONAR_RECETAS.name())

                        .requestMatchers(HttpMethod.GET, "/admin/tipos-cultivo/*").hasAuthority(PermisoCodigo.LEER_CULTIVOS.name())
                        .requestMatchers("/admin/tipos-cultivo/**").hasAuthority(PermisoCodigo.GESTIONAR_CULTIVOS.name())

                        .requestMatchers("/tipo-cultivo").permitAll()
                        .requestMatchers("/tipo-cultivo/**").permitAll()

                        .requestMatchers("/recetas").permitAll()
                        .requestMatchers("/recetas/**").permitAll()

                        .requestMatchers("/admin/faq/**").hasAuthority(PermisoCodigo.GESTIONAR_FAQ.name())
                        .requestMatchers("/faq/**").permitAll()

                        .requestMatchers(HttpMethod.GET,"/admin/incidencias/**").hasAuthority(PermisoCodigo.LEER_INCIDENCIAS.name())
                        .requestMatchers("/admin/incidencias/**").hasAuthority(PermisoCodigo.GESTIONAR_INCIDENCIAS.name())

                        .requestMatchers(HttpMethod.GET, "/admin/reembolsos/**").hasAuthority(PermisoCodigo.LEER_REEMBOLSOS.name())
                        .requestMatchers("/admin/reembolsos/**").hasAuthority(PermisoCodigo.GESTIONAR_REEMBOLSOS.name())

                        .requestMatchers(HttpMethod.GET, "/admin/deudas/**").hasAuthority(PermisoCodigo.LEER_DEUDAS.name())
                        .requestMatchers("/admin/deudas/**").hasAuthority(PermisoCodigo.GESTIONAR_DEUDAS.name())

                        .requestMatchers(HttpMethod.GET, "/admin/parametros").hasAuthority(PermisoCodigo.LEER_PARAMETROS.name())
                        .requestMatchers("/admin/parametros").hasAuthority(PermisoCodigo.GESTIONAR_PARAMETROS.name())
                        .requestMatchers("/visitantes/parametros/**").permitAll()

                        //Manual de usuario
                        .requestMatchers("/admin/manual-usuario/**").hasAuthority(PermisoCodigo.GESTIONAR_PARAMETROS.name())
                        .requestMatchers("/admin/manual-usuario").hasAuthority(PermisoCodigo.GESTIONAR_PARAMETROS.name())

                        //Permisos
                        .requestMatchers( "/permisos/grupos-permisos/admin").hasAuthority(PermisoCodigo.LEER_ADMIN.name())
                        .requestMatchers("/permisos/grupos-permisos/productor").authenticated()

                        //Actividades
                        .requestMatchers("/actividades/*/reservar").authenticated()
                        .requestMatchers("/actividades/**").permitAll()

                        //Reserva
                        .requestMatchers("/reserva/**").authenticated()

                        // Callback de OAuth de MP: lo invoca el navegador al volver de MP, sin token.
                        // Lo protege la validación del state (CuentaMercadoPagoService)
                        .requestMatchers(HttpMethod.GET, "/mercadopago/oauth/callback").permitAll()
                        // Webhook de pagos de MP: llega sin token, lo protege la firma (MercadoPagoWebhookController)
                        .requestMatchers(HttpMethod.POST, "/mercadopago/webhooks/pagos").permitAll()

                        //Docs
                        .requestMatchers(
                                "/swagger-ui/**",
                                "/swagger-ui.html",
                                "/v3/api-docs/**",
                                "/v3/api-docs.yaml",
                                "/actuator/health/**"
                        ).permitAll()

                        .anyRequest().authenticated())
                .addFilterBefore(firebaseTokenFilter, UsernamePasswordAuthenticationFilter.class);

        return http.build();
    }
}

