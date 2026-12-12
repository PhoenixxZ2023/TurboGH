#!/bin/bash
dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
module="$dir/../core/menu-bhttp"
[[ -f "$module" ]] || module=/etc/adm-lite/menu-bhttp
exec bash "$module" "$@"
