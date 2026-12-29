#!/usr/bin/env bash 

if [ "$CI" = "true" ]; then
  notty='-T'
fi

# change to directory where this script lives
cd "$(dirname "$(readlink -f "$0")")"

set -x  # print commands before running them

set -e  # fail on error

# Start the web interface too, except in CI or when services are named.
if [ "$#" = 0 ] && [ "$CI" != "true" ]; then
  ui=1
  docker compose --profile ui up -d
else
  docker compose up -d "$@"
fi

# if chris is running, run chrisomatic
if [ -n "$(docker compose ps chris -q)" ]; then
  docker compose run --rm $notty chrisomatic
fi

{ set +x; } 2> /dev/null

if [ -n "$ui" ]; then
  # A new CUBE has no home folder for the user chris, and the web interface expects one.
  # CUBE refuses to create a folder that exists already, so running this again is harmless.
  for folder in home/chris/uploads home/chris/feeds; do
    docker compose exec -T chris curl -s -o /dev/null -u chris:chris1234 \
      -H 'Content-Type: application/vnd.collection+json' -H 'Accept: application/json' \
      --data '{"template":{"data":[{"name":"path","value":"'"$folder"'"}]}}' \
      http://localhost:8000/api/v1/filebrowser/
  done

  echo
  echo "miniChRIS is ready: open http://localhost:4180 and log in as chris, password chris1234"
fi
