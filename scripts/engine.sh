# Chooses Docker or Podman, for minichris.sh and unmake.sh. Source this file from the repository's
# own directory: it sets $engine and defines the function "compose".
#
# Docker is used if it is installed, and Podman if it is not. To choose, set CONTAINER_ENGINE to
# "docker" or "podman". A choice of Podman is kept in the file .env, where Compose also finds the
# path of Podman's socket, so that unmake.sh and your own "podman compose" commands agree with it.

function engine_fail() {
  printf 'miniChRIS: %s\n' "$@" >&2
  exit 1
}

function engine_choose() {
  engine="${CONTAINER_ENGINE:-}"
  if [ -z "$engine" ] && [ -f .env ]; then
    engine="$(sed -n 's/^CONTAINER_ENGINE=//p' .env)"
  fi
  if [ -z "$engine" ]; then
    if command -v docker > /dev/null; then
      engine=docker
    elif command -v podman > /dev/null; then
      engine=podman
    else
      engine_fail 'install Docker or Podman first.'
    fi
  fi

  case "$engine" in
    docker | podman) ;;
    *) engine_fail "CONTAINER_ENGINE must be \"docker\" or \"podman\", and not \"$engine\"." ;;
  esac
  command -v "$engine" > /dev/null || engine_fail "$engine is not installed."

  # The package podman-docker installs a command "docker" that runs Podman.
  if [ "$engine" = docker ] && [[ "$(docker --version 2> /dev/null)" = podman* ]]; then
    engine=podman
  fi
}

# Write the choice to .env in place of an earlier one, and keep everything else in that file.
# Docker needs no settings, so for Docker the file is only touched if it exists.
function engine_remember() {
  local others=''
  if [ -f .env ]; then
    others="$(grep -vE '^(CONTAINER_ENGINE|DOCKER_SOCK)=' .env || true)"
  elif [ "$engine" = docker ]; then
    return
  fi
  {
    [ -z "$others" ] || printf '%s\n' "$others"
    [ "$engine" = docker ] || printf 'CONTAINER_ENGINE=podman\nDOCKER_SOCK=%s\n' "$1"
  } > .env
}

function engine_prepare_podman() {
  local socket start
  export PODMAN_COMPOSE_WARNING_LOGS=false

  if [[ "$(podman compose version 2> /dev/null)" != *'Docker Compose'* ]]; then
    engine_fail 'Podman needs the program docker-compose, version 2.6 or later. podman-compose is not enough.' \
      'See https://docs.docker.com/compose/install/standalone/'
  fi

  # pfcon starts plugins through Podman's socket, so Podman must be listening on it.
  socket="$(podman info --format '{{.Host.RemoteSocket.Path}}')"
  socket="${socket#unix://}"
  # On macOS and Windows the socket is inside Podman's virtual machine, which looks after it.
  if [ "$(uname -s)" = Linux ] && [ ! -S "$socket" ]; then
    start='systemctl start podman.socket'
    [ "$(id -u)" = 0 ] || start='systemctl --user start podman.socket'
    $start 2> /dev/null || true
    [ -S "$socket" ] || engine_fail "Podman is not listening on $socket. Start it with:" "  $start"
  fi
  engine_remember "$socket"
}

function compose() {
  "$engine" compose "$@"
}

engine_choose
if [ "$engine" = podman ]; then
  engine_prepare_podman
else
  engine_remember
fi
