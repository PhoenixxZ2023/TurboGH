"""Gerencia somente as contas criadas por esta instalação."""
from datetime import date, timedelta
from pathlib import Path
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


def manage(op, name='', days=''):
    if op == 'list':
        for f in sorted(BASE.iterdir()):
            if f.is_file() and not f.name.startswith('.'):
                print(f.name, f.read_text().splitlines()[-1])
        return
    if not re.fullmatch('[a-z_][a-z0-9_-]{0,31}', name) or name == 'root':
        raise ValueError('NOME INVÁLIDO')
    record = BASE / name
    if op in ('1', '6'):
        if not re.fullmatch('[1-9][0-9]{0,3}', days):
            raise ValueError('VALIDADE INVÁLIDA')
        expires = str(date.today() + timedelta(days=int(days)))
    if op == '1':
        if record.exists() or record.is_symlink():
            raise ValueError('CADASTRO EXISTENTE')
        run('useradd', '-M', '-s', '/bin/false', '-c', 'TurboGH', '-e', expires, name)
        try:
            save(pwd.getpwnam(name), expires)
            run('passwd', name)
        except BaseException:
            run('userdel', name)
            record.unlink(missing_ok=True)
            raise
        return
    user = account(name)
    if op == '2':
        run('userdel', name)
        record.unlink()
    elif op == '3':
        run('passwd', name)
    elif op == '6':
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
