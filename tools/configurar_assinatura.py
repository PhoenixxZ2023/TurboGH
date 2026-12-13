"""Primeiro cadastro da chave do TurboGH. Executar na estação do mantenedor."""
import getpass
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import warnings

REPO = 'PhoenixxZ2023/TurboGH'
ENV = 'producao'
API = f'repos/{REPO}/environments/{ENV}'
FLAGS = ['--repo', 'github.com/' + REPO, '--env', ENV]
KEY = 'TURBOGH_SIGNING_KEY'
PASSWORD = 'TURBOGH_SIGNING_PASSWORD'
FPR = 'SIGNER_FINGERPRINT'


def run(*args, data=None):
    return subprocess.run(args, input=data, stdout=subprocess.PIPE, check=True).stdout


def api(path):
    return json.loads(run('gh', 'api', '--hostname', 'github.com', API + path))


def check_environment():
    policy = api('')['deployment_branch_policy'] or {}
    rules = api('/deployment-branch-policies')
    if (not policy.get('custom_branch_policies') or rules['total_count'] != 1
            or [(r.get('type'), r['name']) for r in rules['branch_policies']]
            != [('branch', 'main')]):
        raise SystemExit('RESTRINJA O AMBIENTE PRODUCAO SOMENTE À BRANCH MAIN.')
    for group, names in [('secrets', {KEY, PASSWORD}), ('variables', {FPR})]:
        result = api('/' + group)
        if (result['total_count'] != len(result[group])
                or names.intersection(x['name'].upper() for x in result[group])):
            raise SystemExit('CADASTRO EXISTENTE OU LISTAGEM INCOMPLETA. NADA SERÁ SUBSTITUÍDO.')


def generate(folder, password):
    with tempfile.TemporaryDirectory() as home:
        gpg = ['gpg', '--no-options', '--homedir', home, '--batch', '--no-tty']
        protected = gpg + ['--pinentry-mode', 'loopback', '--passphrase-fd', '0']
        try:
            run(*protected, '--quick-generate-key', 'TurboGH Releases', 'ed25519',
                'sign', '2y', data=password)
            listing = run(*gpg, '--with-colons', '--list-secret-keys').decode()
            fingerprint, = [line.split(':')[9] for line in listing.splitlines()
                            if line.startswith('fpr:')]
            if not re.fullmatch('[A-F0-9]{40}', fingerprint):
                raise SystemExit('CHAVE INCOMPATÍVEL.')
            private = run(*protected, '--armor', '--export-secret-keys', fingerprint,
                          data=password)
            public = run(*gpg, '--export', fingerprint)
            if not private.startswith(b'-----BEGIN PGP PRIVATE KEY BLOCK-----') or not public:
                raise SystemExit('FALHA AO EXPORTAR A CHAVE.')
            # Reimporte a cópia de backup em um chaveiro vazio, como no GitHub.
            with tempfile.TemporaryDirectory() as test:
                test_gpg = ['gpg', '--no-options', '--homedir', test, '--batch']
                sample = Path(test) / 'amostra'
                sample.write_text(fingerprint)
                keyring = Path(test) / 'public.gpg'
                keyring.write_bytes(public)
                try:
                    run(*test_gpg, '--import', data=private)
                    run(*test_gpg, '--pinentry-mode', 'loopback', '--passphrase-fd', '0',
                        '--local-user', fingerprint, '--detach-sign', str(sample), data=password)
                    run('gpgv', '--keyring', str(keyring), str(sample) + '.sig', str(sample))
                finally:
                    subprocess.run(['gpgconf', '--homedir', test, '--kill', 'gpg-agent'],
                                   check=False)
            folder.mkdir(mode=0o700)
            (folder / 'privada.asc').write_bytes(private)
            (folder / 'turbogh-public.gpg').write_bytes(public)
            (folder / 'fingerprint.txt').write_text(fingerprint + '\n')
            return fingerprint, private
        finally:
            subprocess.run(['gpgconf', '--homedir', home, '--kill', 'gpg-agent'], check=False)


def main():
    os.umask(0o077)
    os.environ.pop('GH_DEBUG', None)
    warnings.simplefilter('error', getpass.GetPassWarning)
    folder = Path.home() / 'TurboGH-assinatura'
    if folder.exists():
        raise SystemExit('A PASTA DE CHAVES JÁ EXISTE. PRESERVE O BACKUP.')
    check_environment()
    print('TURBOGH • PRIMEIRA ASSINATURA • PhoenixxZ2023/TurboGH • producao')
    secret = getpass.getpass('CRIE UMA SENHA EXCLUSIVA COM 16 OU MAIS CARACTERES: ')
    if (len(secret) < 16 or not secret.isprintable() or secret.strip() != secret
            or len(secret.encode()) > 128 or secret != getpass.getpass('CONFIRME A SENHA: ')):
        raise SystemExit('SENHA INVÁLIDA OU DIFERENTE.')
    password = secret.encode()
    fingerprint, private = generate(folder, password)
    print('BACKUP LOCAL:', folder, '\nIMPRESSÃO DIGITAL:', fingerprint)
    check_environment()
    run('gh', 'variable', 'set', FPR, *FLAGS, '--body', fingerprint)
    run('gh', 'secret', 'set', PASSWORD, *FLAGS, data=password)
    run('gh', 'secret', 'set', KEY, *FLAGS, data=private)
    if (api('/variables/' + FPR)['value'] != fingerprint
            or any(api('/secrets/' + name)['name'] != name for name in (KEY, PASSWORD))):
        raise SystemExit('CONFIRA O CADASTRO NO GITHUB.')
    print('CADASTRO CONFIRMADO. ENVIE À VPS APENAS turbogh-public.gpg.')


if __name__ == '__main__':
    try:
        main()
    except (OSError, subprocess.CalledProcessError, KeyError, ValueError, getpass.GetPassWarning):
        sys.exit('FALHA. CONFIRA O TERMINAL, GPG, GH E O AMBIENTE PRODUCAO. PRESERVE O BACKUP.')
