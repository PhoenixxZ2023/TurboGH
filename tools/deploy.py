"""Instalação local transacional. Nunca sobrescreve uma VPS já configurada."""
from pathlib import Path
import hashlib
import json
import os
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
BASE = 'etc/adm-lite'
BIN = 'etc/ADMcgh/bin'

DIRS = [BASE, 'etc/ADMcgh']
COMMANDS = ['menu', 'cgh', 'adm', 'hcr', 'bhttp']
LAUNCHER = b"""#!/bin/bash
set -e
umask 077
cd /etc/adm-lite
exec /bin/bash ./menu "$@"
"""


def payload():
    manifest = json.loads((ROOT / 'tools/release.json').read_text())
    files = {}
    for src, dst in manifest.items():
        data = (ROOT / src).read_bytes()
        if not data or hashlib.sha256(data).hexdigest() != dst['sha256']:
            raise ValueError('INTEGRIDADE INVÁLIDA ' + src)
        if dst['bash']:
            subprocess.run(['/bin/bash', '-n'], input=data, check=True)
        for target in dst['paths']:
            path = Path(target)
            if path.is_absolute() or '..' in path.parts or not any(target.startswith(d+'/') for d in DIRS):
                raise ValueError(target)
            # Mantenha os destinos aceitos pelo atualizador das versões 2 e 3.
            if src == 'core/modulos.py' and target == BASE+'/artefatos.py':
                files[target] += b'\n' + data
                compile(files[target],target,'exec')
            else:
                files[target] = data
    for cmd in COMMANDS:
        mod = './menu' if cmd in COMMANDS[:3] else './menu-' + cmd
        files['usr/bin/'+cmd] = LAUNCHER.replace(b'./menu', mod.encode())
    receipt = {name: hashlib.sha256(data).hexdigest() for name, data in files.items()}
    files[BASE + '/installed.json'] = json.dumps(receipt, indent=2).encode()
    return files


def deploy(root, files):
    # Os pais são diretórios do sistema. Os diretórios exclusivos precisam ser novos.
    os.umask(0o077)
    dirs = DIRS + [BIN, BASE+'/userDIR']
    for item in DIRS + [p for p in files if p.startswith('usr/bin/')]:
        path = root/item
        if path.exists() or path.is_symlink():
            raise FileExistsError('DESTINO OCUPADO, PRESERVADO ' + str(path))
    created = []
    try:
        for name in dirs:
            path = root/name
            path.mkdir(mode=0o700)
            created.append(path)
        for name, data in files.items():
            path = root/name
            with path.open('xb') as out:
                created.append(path)
                out.write(data)
                if data.startswith(b'#!') or name.endswith(('/menu','/msg')):
                    os.fchmod(out.fileno(), 0o700)
    except BaseException:
        for path in reversed(created):
            if path.is_dir():
                path.rmdir()
            else:
                path.unlink()
        raise


if __name__ == '__main__':
    os.umask(0o077)
    files = payload()
    if sys.argv[1:] == ['check']:
        print('ARQUIVOS LOCAIS CONFERIDOS')
    elif sys.argv[1:] == ['upgrade'] and os.geteuid() == 0:
        sys.path.insert(0, str(ROOT/'core'))
        import atualizar
        try:
            atualizar.main('panel', files)
        except (OSError, ValueError, KeyError, TypeError, subprocess.SubprocessError) as exc:
            sys.exit(f'ATUALIZAÇÃO INTERROMPIDA • {exc}')
    elif sys.argv[1:] == ['install'] and os.geteuid() == 0:
        if not os.path.samefile('/bin', '/usr/bin'):
            sys.exit('REQUER /bin UNIFICADO COM /usr/bin')
        try:
            deploy(Path('/'), files)
        except OSError as error:
            sys.exit(str(error))
        print('MENU INSTALADO. USE menu. SERVIÇOS OPCIONAIS PERMANECEM DESATIVADOS.')
    else:
        sys.exit('EXECUTE COMO ROOT OU USE --check')
