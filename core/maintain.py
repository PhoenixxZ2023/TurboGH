"""Verificação e remoção restritas ao manifesto instalado."""
from pathlib import Path
import json
import hashlib
import sys

RECEIPT = 'etc/adm-lite/installed.json'


def verify(root, remove=False):
    receipt = root / RECEIPT
    entries = json.loads(receipt.read_text())
    allowed = {'usr/bin/'+cmd for cmd in ('menu','adm','cgh','bhttp','hcr')}
    allowed.update('etc/adm-lite/'+f for f in (
        'menu','menu-bhttp','menu-hcr','service-guard.sh','contas.py','maintain.py', 'artefatos.py', 'menu-badvpn', 'atualizar.py', 'update.sh'))
    allowed.add('etc/ADMcgh/bin/m_backup.sh')
    if not isinstance(entries, dict) or set(entries) != allowed:
        raise ValueError('LISTA DE ARQUIVOS INVÁLIDA')
    paths = []
    for name, digest in entries.items():
        path = root / name
        if (not path.is_relative_to(root) or '..' in path.parts or path.resolve() != path
                or not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest() != digest):
            raise ValueError('ARQUIVO AUSENTE OU ALTERADO • ' + name)
        paths.append(path)
    if remove:
        for path in paths:
            path.unlink()
        receipt.unlink()


if __name__ == '__main__':
    if sys.argv[1:] not in (['check'], ['remove']):
        sys.exit(1)
    try:
        verify(Path('/'), sys.argv[1] == 'remove')
    except (ValueError, OSError) as e:
        sys.exit(str(e))
    print('MENU REMOVIDO. DADOS E SERVIÇOS PRESERVADOS.' if sys.argv[1] == 'remove' else 'INTEGRIDADE CONFIRMADA.')
