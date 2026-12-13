#!/bin/bash
set -eu
umask 077
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
[[ -s tools/deploy.py && -s core/menu ]] || {
    printf '\033[1;31mBAIXE O PROJETO COMPLETO E CONFIRA A REVISÃO ANTES DE INSTALAR.\033[0m\n' >&2
    exit 1
}
if (( $# == 0 )); then
    exec python3 -I tools/deploy.py install
fi
if (( $# == 1 )) && [[ $1 == --check ]]; then
    exec python3 -I tools/deploy.py check
fi
printf '%s\n' 'USO: bash install.sh [--check]' >&2
exit 2
