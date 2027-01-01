#!/usr/bin/env bash

# change to directory where this script lives
cd "$(dirname "$(readlink -f "$0")")"

source scripts/engine.sh

set -ex

# remove all plugin instance jobs
pls=$("$engine" ps -q -a -f 'label=org.chrisproject.miniChRIS=plugininstance')
[ -z "$pls" ] || "$engine" rm -fv $pls

# stop and remove everything
compose --profile '*' down -v --remove-orphans
