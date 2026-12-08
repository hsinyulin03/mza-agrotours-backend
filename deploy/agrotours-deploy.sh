#!/bin/bash
#
# Deploya un tag de la imagen del backend. Si no queda listo, vuelve al último
# tag que pasó el readiness check.
#
# Instalado como root en /usr/local/bin/agrotours-deploy. El pipeline solo
# puede ejecutarlo, no modificarlo.
#
# Sale con 0 solo si el tag nuevo quedó corriendo; con 1 en cualquier otro
# caso, aunque el rollback haya funcionado.

set -euo pipefail

readonly APP_DIR='/opt/agrotours'
readonly ENV_FILE="${APP_DIR}/.env"
readonly LAST_GOOD_FILE="${APP_DIR}/last-good-tag"
readonly READINESS_URL='http://127.0.0.1:8080/actuator/health/readiness'
readonly TIMEOUT_SECONDS=180
readonly POLL_SECONDS=5

log() {
  echo "[$(date +'%Y-%m-%dT%H:%M:%S%z')]: $*"
}

err() {
  echo "[$(date +'%Y-%m-%dT%H:%M:%S%z')]: $*" >&2
}

is_ready() {
  local code
  code="$(curl -s -o /dev/null --max-time 5 -w '%{http_code}' \
    "${READINESS_URL}")" || return 1
  [[ "${code}" == 2?? ]]
}

wait_until_ready() {
  local elapsed
  for (( elapsed = 0; elapsed < TIMEOUT_SECONDS; elapsed += POLL_SECONDS )); do
    sleep "${POLL_SECONDS}"
    if is_ready; then
      return 0
    fi
  done
  return 1
}

dump_backend_logs() {
  docker compose logs --tail 100 backend >&2 || true
}

#######################################
# Levanta un tag y espera a que esté listo. Se llama dentro de un if, donde
# set -e no aplica, así que cada paso corta por su cuenta.
# Arguments:
#   Tag de la imagen.
# Returns:
#   0 si quedó listo, distinto de 0 si no.
#######################################
run_tag() {
  local -r tag="$1"
  echo "BACKEND_TAG=${tag}" > "${ENV_FILE}" || return
  docker compose up -d || return
  wait_until_ready
}

#######################################
# Imprime el tag al que volver: el último que pasó el readiness check o, si
# todavía no hay ninguno registrado, el que está corriendo si está listo.
# Outputs:
#   El tag, o nada si no hay una versión buena conocida.
#######################################
last_good_tag() {
  if [[ -f "${LAST_GOOD_FILE}" ]]; then
    cat "${LAST_GOOD_FILE}"
  elif [[ -f "${ENV_FILE}" ]] && is_ready; then
    sed -n 's/^BACKEND_TAG=//p' "${ENV_FILE}"
  fi
}

main() {
  if [[ "$#" -ne 1 || ! "$1" =~ ^[0-9a-f]{40}$ ]]; then
    err 'Uso: agrotours-deploy <sha completo del commit>'
    exit 1
  fi
  local -r tag="$1"

  cd "${APP_DIR}"
  BACKEND_TAG="${tag}" docker compose pull backend

  local previous
  previous="$(last_good_tag)"

  if run_tag "${tag}"; then
    echo "${tag}" > "${LAST_GOOD_FILE}"
    log "Backend listo con ${tag}."
    docker image prune -af --filter 'until=168h' > /dev/null \
      || err 'No se pudieron borrar las imágenes viejas.'
    exit 0
  fi

  err "${tag} no quedó listo en ${TIMEOUT_SECONDS}s."
  dump_backend_logs

  if [[ -z "${previous}" || "${previous}" == "${tag}" ]]; then
    err 'No hay otra versión buena a la que volver.'
    exit 1
  fi

  log "Volviendo a ${previous}."
  if run_tag "${previous}"; then
    echo "${previous}" > "${LAST_GOOD_FILE}"
    err "Rollback completo: corre ${previous}, no ${tag}."
  else
    err "El rollback a ${previous} tampoco quedó listo."
    dump_backend_logs
  fi
  exit 1
}

main "$@"
