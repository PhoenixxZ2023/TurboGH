#!/bin/bash
# Carregado somente pelos gerenciadores locais do TurboGH.
umask 077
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

# A confiança vem do chaveiro externo administrado pela VPS.
approved() (
    set -e
    case "$1" in HCR|BTUN|BHTTP) ;; *) exit 1 ;; esac
    [[ $(uname -m) == x86_64 ]] || { fail 'ARQUITETURA SEM BINÁRIO APROVADO'; exit 1; }
    if [[ ! -d /usr/local/lib/turbogh || ! -f /etc/turbogh/trusted.gpg ]]; then
        fail 'PROTOCOLO INDISPONÍVEL. FALTAM ARTEFATOS ASSINADOS OU CHAVEIRO DE CONFIANÇA.'
        exit 1
    fi
    cd /usr/local/lib/turbogh || exit 1
    [[ -f $1 && -x $1 && ! -L $1 ]] || { fail "FALTA BINÁRIO APROVADO • $1"; exit 1; }
    gpgv --keyring /etc/turbogh/trusted.gpg "$1.json.sig" "$1.json" || exit 1
    python3 -I - "$1" <<'PY'
import hashlib, json, os, stat, sys
from pathlib import Path
name = sys.argv[1]
for p in [Path.cwd(), Path(name), Path(name+'.json'), Path('/etc/turbogh/trusted.gpg')]:
    st = p.lstat()
    if st.st_uid or st.st_mode & 0o022 or stat.S_ISLNK(st.st_mode):
        sys.exit('PERMISSÕES INSEGURAS')
meta = json.loads(Path(name+'.json').read_text())
data = Path(name).read_bytes()
if not (meta.get('name') == name and meta.get('arch') == 'x86_64'
        and all(meta.get(k) for k in ['version', 'source', 'license'])
        and data[:6] == b'\x7fELF\x02\x01' and data[18:20] == b'\x3e\x00'
        and hashlib.sha256(data).hexdigest() == meta.get('sha256')):
    sys.exit('ARTEFATO NÃO APROVADO')
print(name, meta['version'], meta['sha256'])
PY
)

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
