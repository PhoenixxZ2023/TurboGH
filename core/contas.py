"""Gerencia somente as contas criadas por esta instalação."""
from datetime import date, timedelta
from pathlib import Path
from collections import Counter
import fcntl
import os
import pwd
import re
import subprocess
import sys
import tempfile

BASE = Path('/etc/adm-lite/userDIR')


def run(*args):
    subprocess.run(args, check=True)


def change_password(name):
    if not sys.stdin.isatty() or not sys.stdout.isatty():
        raise ValueError('USE UM TERMINAL INTERATIVO')
    print('\033[1;33mSENHA VISÍVEL ► \033[0m', end='', flush=True)
    try:
        line = sys.stdin.readline()
    finally:
        print(f'\033[2J\033[H\033[1;36m◆ TURBOGH • CONTA SSH • {name}\033[0m', flush=True)
    if not line.endswith('\n'):
        raise ValueError('ENTRADA INTERROMPIDA')
    password = line[:-1]
    if not password.strip() or not password.isprintable():
        raise ValueError('SENHA VAZIA OU INVÁLIDA')
    subprocess.run(['/usr/sbin/chpasswd'], input=f'{name}:{password}\n'.encode(), check=True)


def account(name):
    record = BASE / name
    if not record.is_file() or record.is_symlink():
        raise ValueError('CONTA NÃO GERENCIADA')
    data = dict(line.split(': ', 1) for line in record.read_text().splitlines())
    user = pwd.getpwnam(name)
    if not user.pw_uid or str(user.pw_uid) != data['uid'] or user.pw_shell != '/bin/false' or user.pw_gecos != 'TurboGH':
        raise ValueError('IDENTIDADE DA CONTA DIVERGENTE')
    return user


def save(user, expires):
    with tempfile.NamedTemporaryFile(dir=BASE, delete=False, mode='w') as tmp:
        tmp.write(f'uid: {user.pw_uid}\ndata: {expires}\n')
    os.replace(tmp.name, BASE / user.pw_name)


def sessions(rows, managed):
    """Conta uma vez por processo de sessão OpenSSH do UID gerenciado."""
    counts = Counter()
    for row in rows:
        fields = row.split(None, 2)
        if len(fields) != 3 or fields[1] not in ('sshd', 'sshd-session'):
            continue
        name = managed.get(fields[0])
        if name and re.fullmatch(r'(?:sshd|sshd-session): ' + re.escape(name) + r'@(?:notty|pts/[0-9]+|[0-9]+)', fields[2].strip()):
            counts[name] += 1
    return counts


def show_accounts(online=False, expired_only=False):
    managed = {}
    for f in sorted(BASE.iterdir()):
        if not f.is_file() or f.name.startswith('.'):
            continue
        try:
            user = account(f.name)
            data = dict(line.split(': ', 1) for line in f.read_text().splitlines())
            expires = date.fromisoformat(data['data'])
        except (KeyError, ValueError, OSError):
            print('CADASTRO INCONSISTENTE •', f.name)
            continue
        if expired_only and expires > date.today():
            continue
        managed[str(user.pw_uid)] = f.name
        if not online:
            days = (expires-date.today()).days
            status = 'VENCIDA' if days <= 0 else f'{days} DIA(S) RESTANTE(S)'
            print(f'{f.name:<32} {expires:%d/%m/%Y}  {status}')
    if not online:
        print('TOTAL DE CONTAS •', len(managed))
        return
    rows = subprocess.check_output(['ps','-eww','-o','euid=,comm=,args='], text=True, errors='replace')
    counts = sessions(rows.splitlines(), managed)
    print('\033[1;36mUSUÁRIOS ONLINE • OPENSSH\033[0m')
    for name, total in sorted(counts.items()):
        print(f'{name:<32} {total} SESSÃO(ÕES)')
    print(f'{len(counts)} USUÁRIO(S) • {sum(counts.values())} SESSÃO(ÕES) DETECTADA(S)')


def dashboard():
    """Resumo local, sem consultar serviços externos ou expor credenciais."""
    import platform
    import shutil
    import time

    def cpu():
        values = list(map(int, Path('/proc/stat').read_text().splitlines()[0].split()[1:9]))
        return sum(values), sum(values[3:5])

    total, idle = cpu()
    managed, expired = {}, 0
    for f in BASE.iterdir():
        if not f.is_file() or f.name.startswith('.'):
            continue
        try:
            user = account(f.name)
            data = dict(line.split(': ', 1) for line in f.read_text().splitlines())
            expired += date.fromisoformat(data['data']) <= date.today()
            managed[str(user.pw_uid)] = f.name
        except (KeyError, ValueError, OSError):
            continue
    online = '?'
    if shutil.which('ps'):
        rows = subprocess.run(['ps','-eww','-o','euid=,comm=,args='], capture_output=True,
                              text=True, errors='replace')
        if not rows.returncode:
            online = len(sessions(rows.stdout.splitlines(), managed))
    ports = set()
    if shutil.which('ss'):
        rows = subprocess.run(['ss','-Hltn'],capture_output=True,text=True)
        for line in rows.stdout.splitlines():
            fields = line.split()
            if len(fields) >= 4 and fields[3].split(':')[-1].isdigit():
                ports.add(int(fields[3].split(':')[-1]))
    mem = {s.split(':')[0]: int(s.split()[1]) for s in Path('/proc/meminfo').read_text().splitlines()}
    ram = round(100*(1-mem['MemAvailable']/mem['MemTotal']))
    disk = shutil.disk_usage('/')
    uptime = int(float(Path('/proc/uptime').read_text().split()[0])) // 60
    system = dict(row.split('=',1) for row in Path('/etc/os-release').read_text().splitlines() if '=' in row)
    distro = (system.get('ID','LINUX')+' '+system.get('VERSION_ID','')).replace('"','').upper()
    ip = '—'
    if shutil.which('hostname'):
        ips = subprocess.run(['hostname','-I'],capture_output=True,text=True).stdout.split()
        ip = next((x for x in ips if re.fullmatch(r'[0-9.]+',x)),ip)
    time.sleep(.1)
    ticks, rest = cpu()
    usage = round(100*(1-(rest-idle)/max(1,ticks-total))) if ticks > total else 0
    def bar(percent):
        count = min(8,max(0,round(percent*.08)))
        color = 31 if percent >= 90 else 33 if percent >= 75 else 32
        return f'\033[1;{color}m'+('█'*count)+('░'*(8-count))+f' {percent:3}%\033[0m'
    print(f'\033[1;37m {distro}  •  {platform.machine().upper()}  •  {os.cpu_count()} CPU')
    print(f' IP LOCAL  {ip}   {uptime//1440}D {uptime//60%24:02}H {uptime%60:02}M')
    print(f' CPU {bar(usage)}  \033[1;37mRAM {bar(ram)}')
    print(f'\033[1;37m DISCO {disk.used//2**30}/{disk.total//2**30} GB   RAM {mem["MemTotal"]//1024} MB')
    compact = ', '.join(map(str, sorted(ports)[:6])) or '—'
    print(' TCP  '+compact+(f'  +{len(ports)-6}' if len(ports)>6 else ''))
    print(f'\033[1;32m ONLINE {online}  \033[1;37mCONTAS {len(managed)}  \033[1;33mVENCIDAS {expired}\033[0m')


def manage(op, name='', days=''):
    if op == 'expired':
        return show_accounts(expired_only=True)
    if op == 'dashboard':
        return dashboard()
    if op in ('list', 'online'):
        return show_accounts(op == 'online')
    if not re.fullmatch('[a-z_][a-z0-9_-]{0,31}', name) or name == 'root':
        raise ValueError('NOME INVÁLIDO')
    record = BASE / name
    if op in ('1', '6', '10'):
        if not re.fullmatch('[1-9][0-9]{0,3}', days):
            raise ValueError('VALIDADE INVÁLIDA')
        expires = str(date.today() + timedelta(days=int(days)))
    if op == '1':
        if record.exists() or record.is_symlink():
            raise ValueError('CADASTRO EXISTENTE')
        run('useradd', '-M', '-s', '/bin/false', '-c', 'TurboGH', '-e', expires, name)
        try:
            save(pwd.getpwnam(name), expires)
            change_password(name)
        except BaseException:
            run('userdel', name)
            record.unlink(missing_ok=True)
            raise
        print('USUÁRIO CRIADO •', name, '• VALIDADE', expires)
        return
    user = account(name)
    if op == '12':
        print(name, '• UID', user.pw_uid)
        run('chage', '-l', name)
        run('passwd', '-S', name)
    elif op == '2':
        run('userdel', name)
        record.unlink()
    elif op == '3':
        change_password(name)
        print('SENHA ALTERADA •', name)
    elif op in ('6', '10'):
        if op == '10':
            data = dict(line.split(': ', 1) for line in record.read_text().splitlines())
            start = max(date.today(), date.fromisoformat(data['data']))
            expires = str(start + timedelta(days=int(days)))
        run('chage', '-E', expires, name)
        save(user, expires)
    elif op in ('7', '8'):
        run('passwd', '-u' if op == '7' else '-l', name)
    else:
        raise ValueError('OPÇÃO INVÁLIDA')


if __name__ == '__main__':
    os.umask(0o077)
    with (BASE / '.lock').open('a') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        try:
            manage(*sys.argv[1:])
        except (KeyError, ValueError, OSError, subprocess.CalledProcessError) as e:
            sys.exit(f'FALHA NA CONTA • {e}')
