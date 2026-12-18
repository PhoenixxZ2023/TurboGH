"""Compila somente as fontes conferidas, em cópia temporária e sem módulos externos."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import zipfile

SOURCES = json.loads(Path(__file__).with_name('fontes.json').read_text())
ARCH = {'x86_64': 'amd64', 'aarch64': 'arm64'}


def stage(name, source, dest):
    source = source.resolve()
    with_zip = source.is_file()
    archive = zipfile.ZipFile(source) if with_zip else None
    try:
        for filename, expected in SOURCES[name]['files'].items():
            if archive:
                item = archive.getinfo('btun-server/' + filename)
                if item.file_size > 1024 * 1024:
                    raise ValueError('ARQUIVO GRANDE DEMAIS')
                data = archive.read(item)
            else:
                data = (source / filename).read_bytes()
            if hashlib.sha256(data).hexdigest() != expected:
                raise ValueError('FONTE DIVERGENTE • ' + filename)
            output = dest / filename
            output.parent.mkdir(parents=True, exist_ok=True)
            output.write_bytes(data)
    finally:
        if archive:
            archive.close()


def build(args):
    if os.geteuid() == 0:
        raise ValueError('COMPILE SEM ROOT')
    name, arch = args.name, args.arch
    if name == 'BTUN' and arch != os.uname().machine:
        raise ValueError('BTUN COM PAM EXIGE COMPILAÇÃO NATIVA')
    spec = SOURCES[name]
    out = args.output.resolve()
    out.mkdir(parents=True, exist_ok=True)
    target = out / name
    meta = out / (name + '.json')
    if any(os.path.lexists(out / (name + suffix)) for suffix in ('', '.json')):
        raise ValueError('DESTINO OCUPADO')
    go = shutil.which('go')
    if not go:
        raise ValueError('COMPILADOR GO AUSENTE')
    env = dict(PATH=os.environ['PATH'], HOME=str(Path.home()), GOENV='off', CGO_ENABLED='1' if name=='BTUN' else '0',
               GOTOOLCHAIN='local', GOPROXY='off', GOWORK='off', GOSUMDB='off', GOFLAGS='-buildvcs=false')
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        stage(name, args.source, work)
        inputs = dict(spec['files'])
        version = spec['version']
        if name == 'HCR':
            folder = Path(__file__).resolve().parent
            patch = (folder/'hcr-compat.patch').read_bytes()
            subprocess.run(['git','apply','--whitespace=error','-'], input=patch,
                           cwd=work, env=env, check=True)
            server = work/'internal/hcr/server.go'
            if hashlib.sha256(server.read_bytes()).hexdigest() != 'dbc11d2bb346bdcfed8040a5ceb69474e6b074143efc77ef402f2f691f57bac8':
                raise ValueError('HCR CORRIGIDO DIVERGENTE')
            tests = (folder/'hcr_compat_test.go').read_bytes()
            server.with_name('compat_test.go').write_bytes(tests)
            inputs['tools/hcr-compat.patch'] = hashlib.sha256(patch).hexdigest()
            inputs['tools/hcr_compat_test.go'] = hashlib.sha256(tests).hexdigest()
            version += '-compat1'

        def run(*params):
            subprocess.run([go, *params], cwd=work, env=env, check=True)

        run('test', '-count=1', '-timeout=60s', './...')
        env.update(GOOS='linux', GOARCH=ARCH[arch])
        run('build', '-ldflags=-s -w', '-trimpath', '-o', 'server', './'+spec['command'])
        data = (work/'server').read_bytes()
        record = dict(name=name, arch=arch, version=version, license=args.license,
                      source='PhoenixxZ2023/HCR2026' if name == 'HCR' else 'BTUN-1.0.44-servidor-source.zip',
                      inputs=inputs, sha256=hashlib.sha256(data).hexdigest())
        with target.open('xb') as stream:
            stream.write(data)
        target.chmod(0o755)
        with meta.open('x') as stream:
            json.dump(record, stream, indent=2)
        print(name, arch, record['sha256'], 'SHA-256 CALCULADO')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('name', choices=SOURCES)
    parser.add_argument('source', type=Path)
    parser.add_argument('output', type=Path)
    parser.add_argument('--arch', choices=ARCH, default=os.uname().machine)
    parser.add_argument('--license', required=True, help='Referência à licença ou autorização verificada')
    try:
        options = parser.parse_args()
        if not options.license.strip():
            parser.error('INFORME A LICENÇA')
        build(options)
    except (ValueError, OSError, KeyError, zipfile.BadZipFile, subprocess.CalledProcessError) as exc:
        parser.exit(1, f'FALHA • {exc}\n')
