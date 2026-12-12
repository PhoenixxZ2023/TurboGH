#!/bin/bash
# Exporta apenas metadados. Não inclui senhas, hashes ou chaves.
set -euo pipefail
umask 077
cd /etc/adm-lite/userDIR
mkdir -p -m 700 /etc/adm-lite/backups
tmp=$(mktemp /etc/adm-lite/backups/contas.XXXXXXXX)
trap 'rm -f -- "$tmp"' EXIT
printf 'usuario\tlimite\tvalidade\n' > "$tmp"
for file in *; do
    [[ -f $file && ! -L $file && $file =~ ^[a-zA-Z_][a-zA-Z0-9_-]*$ ]] || continue
    awk -v user="$file" '
    $1=="limite:" && $2~/^([0-9]+|TOKEN|HWID)$/ {lim=$2}
    $1=="data:" && $2~/^[0-9\/-]+$/ {dt=$2}
    END {if(dt || lim) print user "\t" lim "\t" dt}' "./$file" >> "$tmp"
done
mv -- "$tmp" "$tmp.tsv"
trap - EXIT
printf '\033[1mMETADADOS LOCAIS SEM SENHAS • %s.tsv\033[0m\n' "$tmp"
