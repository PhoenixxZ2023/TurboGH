#!/usr/bin/env python3
"""Verifica a distribuição local sem executar os módulos ou os binários."""
from pathlib import Path
import hashlib
import json
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
BASE = 'etc/adm-lite/'
BIN = 'etc/ADMcgh/bin/'
FILES = {
    **{'core/'+s: BASE+s for s in ('menu', 'menu-bhttp', 'menu-hcr', 'service-guard.sh', 'contas.py', 'maintain.py', 'artefatos.py', 'menu-badvpn')},
    'update.sh': BASE+'update.sh',
    'core/modulos.py': BASE+'artefatos.py',
    'core/atualizar.py': BASE+'atualizar.py',
    'Plugins/m_backup.sh': BIN+'m_backup.sh',
}


def inspect():
    release = {}
    for name, dest in FILES.items():
        data = (ROOT/name).read_bytes()
        if not data:
            raise ValueError('VAZIO • '+name)
        release[name] = dict(paths=[dest], bash=not name.endswith('.py'), sha256=hashlib.sha256(data).hexdigest())
    return release


def main():
    manifest = ROOT/'tools/release.json'
    release = inspect()
    if sys.argv[1:] == ['--manifest']:
        manifest.write_text(json.dumps(release, indent=2)+'\n')
    if json.loads(manifest.read_text()) != release:
        sys.exit('MANIFESTO DIVERGENTE')
    for f in ['Plugins/server.key', 'Plugins/server.pub']:
        if (ROOT/f).exists():
            sys.exit('CHAVE FIXA PRESENTE')
    for f in ['install.sh', 'setup', 'setup.sh', 'pack_new', 'menu', 'core/http-server.sh',
              'core/SockPython.sh', 'styles/msg', 'Plugins/SlowDNS.sh', 'Plugins/UDP_menu.sh',
              'Plugins/gnula.sh', 'Plugins/mod-v2ray.sh', 'Plugins/hcr.sh', 'Plugins/bhttp.sh',
              'Plugins/tumbs.sh', 'bin/root-pass.sh']:
        subprocess.run(['bash', '-n', ROOT/f], check=True)
    for folder in ['core','tools','bin','Plugins']:
        for p in (ROOT/folder).glob('*.py'):
            compile(p.read_bytes(), str(p), 'exec')
    json.loads((ROOT/'Plugins/config.json').read_text())
    subprocess.run(['bash', ROOT/'install.sh', '--check'], check=True)
    print('VERIFICAÇÃO CONCLUÍDA')


if __name__ == '__main__':
    main()
