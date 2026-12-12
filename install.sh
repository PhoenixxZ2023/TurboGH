#!/bin/bash
set -eu
umask 077
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
[[ -s tools/deploy.py && -s core/menu ]] || {
    printf '\033[1;31mBAIXE O PROJETO COMPLETO E CONFIRA A REVISÃO ANTES DE INSTALAR.\033[0m\n' >&2
    exit 1
}
if [[ ${1:-} == --check ]]; then exec python3 -I tools/deploy.py check; fi
printf '\033[1;33mINSTALAÇÃO LOCAL PARA VPS NOVA DE TESTE. DIGITE INSTALAR PARA CONFIRMAR.\033[0m\n'
IFS= read -r resposta && [[ $resposta == INSTALAR ]] || { echo 'INSTALAÇÃO CANCELADA.'; exit 0; }
exec python3 -I tools/deploy.py install
