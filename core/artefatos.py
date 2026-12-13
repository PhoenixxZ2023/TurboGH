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


def frame(title, rows, columns):
    """Moldura única. Calcula as colunas antes de aplicar cores ao texto."""
    import textwrap
    import unicodedata
    width = max(12, min(68, columns - 1))
    inside = width - 4
    def clean(value):
        value = unicodedata.normalize('NFC', value)
        return ''.join(c if c.isprintable() and not unicodedata.combining(c)
                       and unicodedata.east_asian_width(c) not in ('W','F') else ' ' for c in value)
    def paint(text, color):
        return f'\033[1;{color}m{text}\033[0m'
    def rule(left, right):
        return paint(left + '─' * (width-2) + right, 36)
    side = paint('│',36)
    lines = [rule('┌','┐')]
    def line(text, color=37, prefix='', suffix='', suffix_color=32):
        body = inside - len(prefix)
        if suffix and len(text)+len(suffix)+2 > body:
            text += '  '+suffix
            suffix = ''
        for index, part in enumerate(textwrap.wrap(text, body, break_on_hyphens=False) or ['']):
            before = paint(prefix,33 if prefix=='00  ' else 32) if index==0 else ' '*len(prefix)
            pad = ' ' * (body-len(part)-len(suffix))
            tail = paint(suffix,suffix_color) if suffix else ''
            lines.append(side+' '+before+paint(part,color)+pad+tail+' '+side)
    name = clean(title).upper()
    heading = 'TURBOGH  •  '+name
    for part in ([heading] if len(heading)<=inside else ['TURBOGH',name]):
        for chunk in textwrap.wrap(part,inside):
            lines.append(side+' '+paint(chunk.center(inside),36)+' '+side)
    split = True
    pending = list(reversed(rows))
    while pending:
        raw = pending.pop()
        row = clean(raw).strip()
        if not row or row=='--':
            split = True
            continue
        if split or row.startswith('00 '):
            lines.append(rule('├','┤'))
        split = False
        # A lista de protocolos tem 26 itens. Só pareie opções que caibam inteiras.
        if name == 'PROTOCOLOS E FERRAMENTAS' and pending and inside >= 60:
            other = clean(pending[-1]).strip()
            cell = (inside-2)//2
            if ('|' not in row+other and other[:2].isdigit() and not other.startswith('00 ') and
                    max(len(row),len(other))+1 <= cell):
                pending.pop()
                def option(item, size):
                    return paint(item[:2],32)+'  '+paint(item[3:].ljust(size-4),37)
                lines.append(side+' '+option(row,cell)+'  '+option(other,inside-cell-2)+' '+side)
                continue
        label, _, value = row.partition('|')
        prefix = ''
        if label[:2].isdigit() and label[2:3]==' ':
            prefix, label = label[:2]+'  ', label[3:].strip()
        color = 33 if prefix=='00  ' else 31 if label.startswith(('REMOVER ','DESINSTALAR ')) else 37
        if label.startswith('#'):
            color, label = 36, label[1:]
        if label.startswith('>'):
            label = label[1:]
        shade = 31 if value in ('FALHOU','PARADO') else 33 if value in ('INATIVO/AUSENTE','INATIVO') else 32
        line(label,color,prefix,value,shade)
    lines.append(rule('└','┘'))
    return '\n'.join(lines)


def panel(title, *rows):
    try:
        columns = os.get_terminal_size(sys.stdout.fileno()).columns or 60
    except (OSError, AttributeError):
        columns = 60
    if sys.stdout.isatty():
        print('\033[2J\033[H',end='')
    print(frame(title,rows,columns),flush=True)


if __name__ == '__main__' and sys.argv[1:2] == ['painel']:
    if sys.argv[3:]==['--lista']:
        panel(sys.argv[2],*sys.stdin.read().splitlines())
    else:
        panel(*sys.argv[2:])
    sys.exit(0)


if __name__ == '__main__' and sys.argv[1:2] != ['modulo']:
    try:
        check(sys.argv[1])
    except (OSError, ValueError, AttributeError) as exc:
        sys.exit(f'MÓDULO BLOQUEADO • {exc}')
