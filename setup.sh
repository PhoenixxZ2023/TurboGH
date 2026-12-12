#!/bin/bash
# TURBOGH • INSTALAÇÃO INTERATIVA
dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
exec bash "$dir/install.sh" --interativo "$@"
