"""Confere o SHA-256 e a arquitetura antes de aceitar o módulo."""
from pathlib import Path
import hashlib
import json
import os
import stat
import sys

STORE = Path('/usr/local/lib/turbogh')
MACHINES = {'x86_64': 62, 'aarch64': 183}
NAMES = ('HCR', 'BHTTP', 'badvpn-udpgw', 'BTUN', 'dnstt-server')


def trusted(path):
    for item in (path, *path.parents):
        st = item.lstat()
        if st.st_uid != 0 or st.st_mode & 0o022 or stat.S_ISLNK(st.st_mode):
            raise ValueError('PERMISSÕES INSEGURAS • ' + str(item))
    if not path.is_file():
        raise ValueError('ARQUIVO INVÁLIDO')


def validate(name, arch, data, meta):
    if (name not in NAMES or arch not in MACHINES or meta.get('name') != name
            or meta.get('arch') != arch or len(data) < 64 or data[:6] != b'\x7fELF\x02\x01'
            or int.from_bytes(data[18:20], 'little') != MACHINES[arch]
            or not all(isinstance(meta.get(k), str) and meta[k].strip()
                       for k in ('version','source','license'))
            or hashlib.sha256(data).hexdigest() != meta.get('sha256')):
        raise ValueError('BINÁRIO OU METADADOS DIVERGENTES')


def check(name):
    if name not in NAMES:
        raise ValueError('MÓDULO INDISPONÍVEL')
    binary = STORE / name
    meta = STORE / (name+'.json')
    for path in (binary, meta):
        trusted(path)
    if not binary.stat().st_mode & stat.S_IXOTH or not STORE.stat().st_mode & stat.S_IXOTH:
        raise ValueError('BINÁRIO INACESSÍVEL AO USUÁRIO DO SERVIÇO')
    info = json.loads(meta.read_text())
    validate(name, os.uname().machine, binary.read_bytes(), info)
    print(name, info['version'], info['sha256'])


if __name__ == '__main__' and sys.argv[1:2] != ['modulo']:
    try:
        check(sys.argv[1])
    except (OSError, ValueError, AttributeError) as exc:
        sys.exit(f'MÓDULO BLOQUEADO • {exc}')
