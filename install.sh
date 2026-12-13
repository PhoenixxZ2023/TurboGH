#!/bin/bash
set -euo pipefail
umask 077
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
if (( $# == 0 )); then
    action=install
elif (( $# == 1 )) && [[ $1 == --check ]]; then
    action=check
else
    printf '%s\n' 'USO: bash install.sh [--check]' >&2
    exit 2
fi

# A cópia completa continua funcionando sem conexão.
if [[ -s tools/deploy.py && -s core/menu && -s tools/release.json ]]; then
    exec python3 -I tools/deploy.py "$action"
fi
if [[ $action == install && $EUID != 0 ]]; then
    echo 'EXECUTE COMO ROOT OU USE --check' >&2
    exit 1
fi
if ! command -v python3 >/dev/null; then
    [[ $action == install ]] || { echo 'INSTALE PYTHON 3' >&2; exit 1; }
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y python3 ca-certificates
fi

exec python3 -I - "$action" <<'PY'
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

# Atualize a revisão e os dois hashes juntos ao renovar o pacote remoto.
revision = 'c7fa3f43a05db2a4cd309d26f2e0ebed92dbe3cd'
base = 'https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/' + revision + '/'
if shutil.which('curl'):
    client = ['curl', '-q', '-fsSL', '--proto', '=https', '--retry', '2', '--max-time', '45', '-o']
elif shutil.which('wget'):
    client = ['wget', '--https-only', '--timeout=45', '--tries=3', '-nv', '-O']
else:
    sys.exit('INSTALE WGET OU CURL')


def fetch(folder, name, digest):
    if Path(name).is_absolute() or '..' in Path(name).parts:
        sys.exit('CAMINHO INVÁLIDO')
    path = folder / name
    path.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run([*client, str(path), base + name], check=True, timeout=180)
    if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
        sys.exit('SHA-256 DIVERGENTE • ' + name)
    return path


try:
    print('TURBOGH • BAIXANDO E VERIFICANDO O MENU', flush=True)
    with tempfile.TemporaryDirectory(prefix='turbogh-') as tmp:
        root = Path(tmp)
        deploy = fetch(root, 'tools/deploy.py',
                       '0ca5ee18437f98bb672963b4d459479c772308a84b33cb6fc53eda978ceb2f3f')
        manifest = fetch(root, 'tools/release.json',
                         '2f1d61dd612be15c94d20974dd583d4f7e092b4b7c9e64efacb3168508061e9a')
        for name, entry in json.loads(manifest.read_bytes()).items():
            fetch(root, name, entry['sha256'])
        sys.exit(subprocess.call([sys.executable, '-I', str(deploy), sys.argv[1]], cwd=root))
except (OSError, subprocess.SubprocessError) as exc:
    sys.exit('FALHA AO PREPARAR O TURBOGH • ' + str(exc))
PY
