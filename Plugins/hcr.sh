#!/bin/bash
dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
module="$dir/../core/menu-hcr"
[[ -f "$module" ]] || module=/etc/adm-lite/menu-hcr
exec bash "$module" "$@"
