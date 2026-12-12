#!/bin/bash
# TURBOGH • INSTALAÇÃO LOCAL OU POR DOWNLOAD DO GITHUB
set -eu
aviso() { printf '\033[1;33m%s\033[0m\n' "$1" >&2; }
dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
url=https://github.com/PhoenixxZ2023/TurboGH/archive/refs/heads/main.tar.gz
completo() {
    [[ -s "$dir/setup" && -s "$dir/pack_new" && -s "$dir/core/menu" &&
       -s "$dir/styles/msg" && -d "$dir/Plugins" ]]
}
if completo; then
    aviso "ORIGEM LOCAL • $dir"
else
    aviso "ORIGEM • $url"
fi
aviso 'ATENÇÃO • O SETUP LIMPA ARQUIVOS EM /tmp E ALTERA PACOTES, REDE E SERVIÇOS.'
aviso 'USE UMA VPS DE TESTE OU FAÇA UM SNAPSHOT ANTES DE CONTINUAR.'
aviso 'DIGITE INSTALAR PARA CONFIRMAR OU PRESSIONE ENTER PARA CANCELAR.'
if ! IFS= read -r resposta || [[ "$resposta" != INSTALAR ]]; then
    aviso 'INSTALAÇÃO CANCELADA.'
    exit 0
fi
if (( EUID != 0 )); then
    aviso 'EXECUTE O INSTALADOR COMO ROOT.'
    exit 1
fi
if ! completo; then
    dir=$(mktemp -d /var/tmp/turbogh.XXXXXXXX)
    trap 'rm -rf -- "$dir"' EXIT
    aviso 'BAIXANDO O TURBOGH DO GITHUB...'
    if command -v curl >/dev/null; then
        curl -fL --retry 2 -o "$dir/turbogh.tar.gz" "$url"
    else
        wget -O "$dir/turbogh.tar.gz" "$url"
    fi
    tar -xzf "$dir/turbogh.tar.gz" --strip-components=1 -C "$dir"
    completo || { aviso 'PACOTE INCOMPLETO. INSTALAÇÃO INTERROMPIDA.'; exit 1; }
fi
for arquivo in setup pack_new core/menu styles/msg; do
    bash -n "$dir/$arquivo" || { aviso "ERRO DE SINTAXE EM $arquivo"; exit 1; }
done
cd "$dir"
if [[ "${1:-}" == --interativo ]]; then
    shift
    bash "$dir/setup" "$@"
else
    bash "$dir/setup" --ADMcgh "$@"
fi
