"""Empacota apenas os executáveis autorizados. Nunca envia a fonte privada."""
import json
import lzma
from pathlib import Path
import sys

from publish import dump, validate, sha

ROOT = Path(__file__).resolve().parents[1]
ARCH = {'amd64':'x86_64', 'arm64':'aarch64'}
DNS_VERSION = 'v1.20260501.0'
DNS_MODULE = 'www.bamsoftware.com/git/dnstt.git/dnstt-server'
APPROVAL = 'Distribuição binária autorizada pelo titular para TurboGH'
DIGESTS = {
    'amd64': {
        'BHTTP':'42e44845b94d8f8aa7402641c85284e42741744b21899d78071101b7dccfc3e1',
        'BTUN':'a0f9341d60375b85dee642ed256bf56200d6ddda1318c8fd68cd350717b8349d',
    },
    'arm64': {'BHTTP':'81b1bd1895cbed1324f260e827048cf6a5520cc59db34414e732532ffb3f818d'},
}


def stage(short, out, dns):
    specs = json.loads((ROOT/'tools/fontes.json').read_text())
    out.mkdir(exist_ok=True)
    for name, expected in DIGESTS[short].items():
        with lzma.open(ROOT/'prebuilt'/short/(name+'.xz')) as f:
            data = f.read(16000001)
        if sha(data) != expected:
            raise ValueError('SHA-256 DIVERGENTE • '+name)
        info = dict(name=name, arch=ARCH[short], version=specs[name]['version'],
                    source='BTUN-1.0.44-servidor-source.zip', inputs=specs[name]['files'],
                    license=APPROVAL, sha256=expected)
        validate(name, ARCH[short], data, info)
        (out/name).write_bytes(data)
        dump(out/(name+'.json'), info)
    if dns:
        data = dns.read_bytes()
        info = dict(name='dnstt-server', arch=ARCH[short], version=DNS_VERSION,
                    source=DNS_MODULE, license='CC0-1.0', sha256=sha(data))
        validate(info['name'], ARCH[short], data, info)
        (out/info['name']).write_bytes(data)
        dump(out/'dnstt-server.json', info)


if __name__ == '__main__':
    stage(sys.argv[1],Path('out'),Path(sys.argv[2]))
