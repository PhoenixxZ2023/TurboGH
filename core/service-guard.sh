#!/bin/bash
# Carregado somente pelos gerenciadores locais do TurboGH.
umask 077
tg_screen() {
    if [[ -t 1 ]]; then printf '\033[2J\033[H'; fi
    printf '\033[1;36m%s\033[0m\n' '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━' \
        " ◆  TURBOGH  $1" '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━'
}
tg_pause() {
    if [[ -t 0 ]]; then read -rp $'\n\033[1;33m ENTER PARA VOLTAR  \033[0m' _ || return 0; fi
}
fail() { printf '\033[1;31m%s\033[0m\n' "$*" >&2; return 1; }

valid_port() {
    [[ $1 =~ ^[1-9][0-9]{0,4}$ ]] && (( $1 <= 65535 )) || fail 'PORTA INVÁLIDA'
}

free_port() {
    local used
    valid_port "$2" || return 1
    case "$1" in
        tcp) used=$(ss -H -ltn "sport = :$2") || return 1 ;;
        udp) used=$(ss -H -uan "sport = :$2") || return 1 ;;
        *) return 1 ;;
    esac
    [[ -z $used ]] || fail "PORTA OCUPADA • $1 $2"
}

# Confere permissões, arquitetura e SHA-256 antes de iniciar o módulo.
obter_modulo() {
    local name=$1 option=$2
    if [[ ! -f /usr/local/lib/turbogh/$name ]]; then
        printf '\033[1;33m%s AUSENTE • BUSCANDO NA PUBLICAÇÃO DO TURBOGH\033[0m\n' "$name"
        bash /etc/adm-lite/update.sh "$option" || return 1
        [[ -f /usr/local/lib/turbogh/$name ]] || return 1
    fi
    approved "$name"
}

approved() {
    python3 -I "$(dirname -- "${BASH_SOURCE[0]}")/artefatos.py" "$1"
}

owned_unit() {
    local unit=/etc/systemd/system/$1.service
    [[ ! -d "$unit.d" && ! -e /run/systemd/system/$1.service ]] || { fail "UNIDADE EXTERNA • $1"; return 1; }
    if [[ -e $unit || -L $unit ]]; then
        [[ -f $unit && ! -L $unit ]] && grep -qx '# TurboGH local' "$unit" || fail "SERVIÇO EXTERNO PRESERVADO • $1"
    elif [[ -e /usr/lib/systemd/system/$1.service || -e /lib/systemd/system/$1.service ]]; then
        fail "SERVIÇO EXISTENTE • $1"
    fi
}

healthy() {
    local unit=$1 pid sockets attempt
    shift
    for attempt in {1..10}; do
        if systemctl is-active --quiet "$unit"; then
            pid=$(systemctl show "$unit" -p MainPID --value) || return 1
            if [[ $pid =~ ^[1-9][0-9]*$ ]]; then
                local ok=1 endpoint
                for endpoint in "$@"; do
                    case $endpoint in
                        tcp:*) sockets=$(ss -Hltnp "sport = :${endpoint#*:}") || return 1 ;;
                        udp:*) sockets=$(ss -Hlunp "sport = :${endpoint#*:}") || return 1 ;;
                        *) return 1 ;;
                    esac
                    [[ $sockets == *"pid=$pid,"* ]] || ok=0
                done
                (( ok )) && return 0
            fi
        fi
        sleep 0.3
    done
    fail "SERVIÇO SEM CONFIRMAÇÃO DE ESCUTA • $unit"
}

# Apenas pares conhecidos. Nunca executa as configurações como comandos.
read_settings() {
    local file=$1 key value
    shift
    local remaining=" $* "
    while IFS='=' read -r key value; do
        [[ $key =~ ^[A-Z_]+$ && $remaining == *" $key "* ]] || return 1
        remaining=${remaining/ $key / }
        value=${value#\"}
        value=${value%\"}
        case "$key" in
            TRANSPORT_MODE) [[ $value == plain || $value == auto || $value == tls ]] || return 1 ;;
            DL_POLL_TIMEOUT) [[ $value =~ ^[1-9][0-9]{0,4}(ms|s)$ ]] || return 1 ;;
            MAX_*) [[ $value =~ ^[1-9][0-9]{0,8}$ ]] || return 1 ;;
            *) valid_port "$value" || return 1 ;;
        esac
        printf -v "$key" '%s' "$value"
    done < "$file"
    [[ $remaining == ' ' ]]
}

# Salva o estado antes de alterar uma unidade própria. Os menus rodam em Bash separado.
begin_change() {
    owned_unit "$1" || exit 1
    tg_unit=$1
    tg_config=$2
    tg_path=/etc/systemd/system/$1.service
    tg_prev=$(mktemp -d)
    tg_active=0
    systemctl is-active --quiet "$1" && tg_active=1
    if [[ -f $tg_path ]]; then cp -p "$tg_path" "$tg_prev/unit"; fi
    if [[ -f $tg_config ]]; then cp -p "$tg_config" "$tg_prev/conf"; fi
    trap rollback_change EXIT
}

rollback_change() {
    trap - EXIT
    set +e
    printf '\033[1;31mFALHA. TENTANDO RESTAURAR O ESTADO ANTERIOR.\033[0m\n' >&2
    systemctl stop "$tg_unit"
    if [[ -f $tg_prev/unit ]]; then
        cp -p "$tg_prev/unit" "$tg_path" || return 1
    else
        systemctl disable "$tg_unit"
        rm -f "$tg_path"
    fi
    if [[ -f $tg_prev/conf ]]; then
        cp -p "$tg_prev/conf" "$tg_config" || return 1
    else
        rm -f "$tg_config"
    fi
    systemctl daemon-reload || return 1
    if (( tg_active )); then systemctl start "$tg_unit" || return 1; fi
    rm -rf -- "$tg_prev"
}

finish_change() {
    trap - EXIT
    rm -rf -- "$tg_prev"
}

restart_local() {
    local unit binary choice port
    printf '\033[1;36m%s\033[0m\n' '01  HCR' '02  BHTTP' '03  BADVPN' '00  VOLTAR'
    read -rp 'OPÇÃO ► ' choice || return
    case $choice in
        1|01)
            unit=hcr-server; binary=HCR
            read_settings /etc/ADMcgh/hcr/hcr.conf LISTEN_PORT TARGET_PORT TRANSPORT_MODE MAX_DL_FRAME DL_POLL_TIMEOUT MAX_SESSIONS || return 1
            port=$LISTEN_PORT ;;
        2|02)
            unit=bhttp; binary=BHTTP
            read_settings /etc/ADMcgh/conf/bhttp.conf BHTTP_PORT BHTTP_SSH || return 1
            port=$BHTTP_PORT ;;
        3|03)
            unit=turbogh-udpgw; binary=badvpn-udpgw
            read_settings /etc/ADMcgh/udpgw.conf UDPGW_PORT || return 1
            port=$UDPGW_PORT ;;
        *) return 0 ;;
    esac
    [[ -f /etc/systemd/system/$unit.service ]] || return 1
    owned_unit "$unit" && approved "$binary" || return 1
    read -rp "REINICIAR $unit? [s/N] ► " choice || return
    [[ $choice == [Ss] ]] || return 0
    systemctl restart "$unit" && healthy "$unit" "tcp:$port" && echo 'SERVIÇO ATIVO'
}

if [[ ${BASH_SOURCE[0]} == "$0" && ${1:-} == restart ]]; then
    restart_local
fi
