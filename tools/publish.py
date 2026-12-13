"""Gera somente os arquivos autorizados para uma release do TurboGH."""
import base64
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

import deploy
sys.path.insert(0, str(deploy.ROOT/'core'))
from artefatos import validate

BAD_REV = 'fc448e42caa5a8a343f466042b4668838ce1fd8b'


def sha(data):
    return hashlib.sha256(data).hexdigest()


def dump(path, value):
    path.write_text(json.dumps(value,sort_keys=True,indent=2)+'\n')


def badvpn(source, out):
    revision = subprocess.check_output(['git','-C',source,'rev-parse','HEAD'],text=True).strip()
    if revision != BAD_REV:
        raise ValueError('REVISÃO BADVPN DIVERGENTE')
    binary = source/'target/release/badvpn-udpgw'
    name = 'badvpn-udpgw'
    out.mkdir(parents=True,exist_ok=True)
    shutil.copyfile(binary,out/name)
    shutil.copyfile(source/'LICENSE',out/'LICENSE-BadVPN.txt')
    dump(out/(name+'.json'),dict(name=name,arch=os.uname().machine,version=BAD_REV,
         license='MIT',source='PhoenixxZ2023/badvpn-promax',sha256=sha(binary.read_bytes())))


def sign(path, signature):
    fingerprint = os.environ['SIGNER_FINGERPRINT']
    if not re.fullmatch('[A-F0-9]{40}',fingerprint):
        raise ValueError('IMPRESSÃO DIGITAL INVÁLIDA')
    subprocess.run(['gpg','--batch','--no-tty','--pinentry-mode','loopback',
                    '--passphrase-fd','0','--local-user',fingerprint,'--output',signature,
                    '--detach-sign',path],input=(os.environ.get('SIGNING_PASSWORD','')+'\n').encode(),check=True)
    subprocess.run(['gpg','--batch','--verify',signature,path],check=True)


def package(inputs,out,tag,modules,signer=sign):
    if not re.fullmatch(r'turbogh-[1-9][0-9]{0,18}',tag):
        raise ValueError('TAG INVÁLIDA')
    out.mkdir()
    script={p:base64.b64encode(data).decode() for p,data in deploy.payload().items() if p!='etc/adm-lite/installed.json'}
    dump(out/'script.json',script)
    shutil.copyfile(deploy.ROOT/'LICENSE',out/'LICENSE-TurboGH.txt')
    for short,arch in [('amd64','x86_64'),('arm64','aarch64')]:
        folder=inputs/short
        for name in modules:
            data=(folder/name).read_bytes()
            info=json.loads((folder/(name+'.json')).read_bytes())
            validate(name,arch,data,info)
            prefix=name+'-'+short
            (out/prefix).write_bytes(data)
            info['tag']=tag
            meta=out/(prefix+'.json')
            dump(meta,info)
            signer(meta,out/(prefix+'.json.sig'))
            if name=='badvpn-udpgw':
                shutil.copyfile(folder/'LICENSE-BadVPN.txt',out/'LICENSE-BadVPN.txt')
    hashes={f.name:sha(f.read_bytes()) for f in out.iterdir()}
    manifest=out/'manifest.json'
    dump(manifest,dict(project='PhoenixxZ2023/TurboGH',tag=tag,modules=modules,files=hashes))
    signer(manifest,out/'manifest.sig')


if __name__=='__main__':
    if sys.argv[1]=='bad':
        badvpn(Path(sys.argv[2]),Path(sys.argv[3]))
    elif sys.argv[1]=='release':
        modules={'base':['badvpn-udpgw'],'hcr':['badvpn-udpgw','HCR'],
                 'completa':['badvpn-udpgw','HCR','BHTTP','BTUN']}[sys.argv[2]]
        package(Path('inputs'),Path('dist'),os.environ['TAG'],modules)
    else:
        sys.exit(1)
