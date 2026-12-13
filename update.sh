#!/bin/bash
set -euo pipefail
umask 077
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
base=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
[[ ! -f "$base/core/atualizar.py" ]] || base="$base/core"
if (( $# == 0 )); then
    printf '\033[1;36m%s\033[0m\n' 'TURBOGH • ATUALIZAÇÕES' \
      '01  ATUALIZAR SCRIPT' '02  ATUALIZAR TODOS OS BINÁRIOS PUBLICADOS' \
      '03  ATUALIZAR HCR' '04  ATUALIZAR BHTTP' '05  ATUALIZAR BTUN • SOMENTE ARQUIVO' \
      '06  ATUALIZAR BADVPN' '07  VERIFICAR INTEGRIDADE SHA-256' \
      '08  RESTAURAR ÚLTIMA ALTERAÇÃO' '09  REMOVER SOMENTE O MENU' '10  ATUALIZAR SLOWDNS' '00  VOLTAR'
    read -rp 'OPÇÃO ► ' choice || exit 0
else
    choice=$1
fi
case "${choice#0}" in
    0|'') exit 0 ;;
    9)
        read -rp 'DADOS E SERVIÇOS SERÃO PRESERVADOS. DIGITE REMOVER ► ' confirm || exit 0
        [[ $confirm == REMOVER ]] || exit 0
        exec python3 -I /etc/adm-lite/maintain.py remove ;;
    [1-8]|10) exec python3 -I "$base/atualizar.py" "${choice#0}" ;;
    *) echo 'OPÇÃO INVÁLIDA' >&2; exit 1 ;;
esac
