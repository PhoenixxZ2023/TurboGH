"""Atualizações com SHA-256 do TurboGH. O programa não executa conteúdo baixado."""
from pathlib import Path
import base64
import fcntl
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import urllib.request

sys.path.insert(0, str(Path(__file__).resolve().parent))
import artefatos as art
import maintain

ROOT = Path('/')
STATE = Path('/etc/adm-lite/updates')
URL = 'https://github.com/PhoenixxZ2023/TurboGH/releases/'
ARCH = os.uname().machine
SUFFIX = {'x86_64':'amd64', 'aarch64':'arm64'}
CHOICES = {'3':'HCR', '4':'BHTTP', '5':'BTUN', '6':'badvpn-udpgw','10':'dnstt-server'}
SERVICES = {'HCR':('hcr-server','hcr/hcr.conf','LISTEN_PORT'),
            'BHTTP':('bhttp','conf/bhttp.conf','BHTTP_PORT'),
            'badvpn-udpgw':('turbogh-udpgw','udpgw.conf','UDPGW_PORT')}
APP = {'etc/adm-lite/'+x for x in ('menu','menu-hcr','menu-bhttp','menu-badvpn',
       'service-guard.sh','artefatos.py','contas.py','maintain.py','update.sh','atualizar.py')}
APP.update('usr/bin/'+x for x in ('menu','adm','cgh','bhttp','hcr'))
APP.add('etc/ADMcgh/bin/m_backup.sh')
REDUCED_MENU = '23e5b35dee2e3833094b7affcc427b60637f97a9e00a1317af9e4bde8cae45a6'
OLD = APP - {'etc/adm-lite/update.sh','etc/adm-lite/atualizar.py'}
STORE = 'usr/local/lib/turbogh/'
BIN = {STORE+n+s for n in art.NAMES for s in ('','.json')}
ALLOWED = BIN | APP | {maintain.RECEIPT}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def sha(data):
    return hashlib.sha256(data).hexdigest()


class HTTPS(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        require(newurl.startswith('https://'), 'REDIRECIONAMENTO INSEGURO')
        return super().redirect_request(req, fp, code, msg, headers, newurl)


def download(url, limit):
    with urllib.request.build_opener(HTTPS).open(url, timeout=45) as response:
        data = response.read(limit+1)
        require(0 < len(data) <= limit, 'TAMANHO INVÁLIDO')
        return data


def metadata(doc):
    value = json.loads(doc)
    require(isinstance(value, dict), 'MANIFESTO INVÁLIDO')
    return value


def local_app():
    receipt = ROOT/maintain.RECEIPT
    art.trusted(receipt)
    entries = json.loads(receipt.read_bytes())
    require(isinstance(entries,dict) and set(entries) in (APP,OLD), 'INSTALAÇÃO INCOMPATÍVEL')
    for name, digest in entries.items():
        path = ROOT/name
        art.trusted(path)
        require(sha(path.read_bytes()) == digest, 'ARQUIVO LOCAL ALTERADO • '+name)
    for name in APP-set(entries):
        require(not os.path.lexists(ROOT/name), 'DESTINO OCUPADO • '+name)
    return entries


def script(data):
    payload = json.loads(data)
    require(isinstance(payload,dict) and set(payload)==APP, 'PACOTE DE SCRIPT INCOMPATÍVEL')
    files = {}
    for name, content in payload.items():
        raw = base64.b64decode(content, validate=True)
        require(raw, name)
        if name.endswith('.py'):
            compile(raw, name, 'exec')
        else:
            subprocess.run(['/bin/bash','-n'],input=raw,check=True)
        files[name] = raw
    files[maintain.RECEIPT] = json.dumps({p:sha(v) for p,v in files.items()},indent=2).encode()
    return files


def prepare(choice):
    require(ARCH in SUFFIX, 'ARQUITETURA NÃO SUPORTADA')
    latest = URL+'latest/download/'
    doc = download(latest+'manifest.json', 128000)
    checksum = download(latest+'manifest.sha256', 128)
    require(checksum == (sha(doc)+'  manifest.json\n').encode(), 'SHA-256 DIVERGENTE • manifest.json')
    manifest = metadata(doc)
    require(isinstance(manifest.get('files'), dict), 'LISTA DE ARQUIVOS INVÁLIDA')
    tag = manifest['tag']
    require(manifest.get('project')=='PhoenixxZ2023/TurboGH' and
            re.fullmatch(r'turbogh-[1-9][0-9]{0,18}',tag), 'RELEASE INVÁLIDA')
    previous = STATE/'sequence'
    require(not previous.exists() or int(tag[8:]) >= int(previous.read_text()), 'RELEASE ANTERIOR BLOQUEADA')
    def asset(name, limit=64000000):
        data = download(URL+'download/'+tag+'/'+name,limit)
        require(sha(data)==manifest['files'][name], 'SHA-256 DIVERGENTE • '+name)
        return data
    if choice=='1':
        local_app()
        files = script(asset('script.json',4000000))
        require(sha(files['etc/adm-lite/menu']) != REDUCED_MENU,
                'PUBLICAÇÃO COM MENU REDUZIDO • PAINEL ATUAL PRESERVADO')
        require('CONEXÕES E PROTOCOLOS'.encode() in files['etc/adm-lite/menu'],
                'PUBLICAÇÃO SEM MENU UNIFICADO • USE install.sh --upgrade')
        require(all(b'${CREDENTIALS_DIRECTORY}/' in files['etc/adm-lite/'+item]
                    for item in ('artefatos.py','menu-hcr')), 'PUBLICAÇÃO SEM CORREÇÃO TLS • USE install.sh --upgrade')
        return tag,files
    names = manifest['modules']
    require(isinstance(names,list) and set(names)<=set(art.NAMES), 'MÓDULOS INVÁLIDOS')
    require(isinstance(manifest.get('extra',{}),dict),'MAPA DE ARQUITETURAS INVÁLIDO')
    extra = manifest.get('extra',{}).get(SUFFIX[ARCH],[])
    require(isinstance(extra,list) and set(extra)<=set(art.NAMES),'MÓDULOS EXTRAS INVÁLIDOS')
    names = names + extra
    wanted = names if choice=='2' else [CHOICES[choice]]
    require(wanted and set(wanted)<=set(names),'MÓDULO AUSENTE NESTA RELEASE')
    result = {}
    for name in wanted:
        prefix = name+'-'+SUFFIX[ARCH]
        data = asset(prefix)
        meta = asset(prefix+'.json',128000)
        info = metadata(meta)
        require(info.get('tag')==tag, 'VERSÃO DIVERGENTE')
        art.validate(name,ARCH,data,info)
        for ext,content in (('',data),('.json',meta)):
            result[STORE+name+ext]=content
        print(name, ARCH, sha(data))
    return tag,result


def replace(path, data, mode):
    if data is None:
        path.unlink(missing_ok=True)
        return
    with tempfile.NamedTemporaryFile(dir=path.parent,delete=False) as f:
        tmp = Path(f.name)
        try:
            f.write(data)
            f.flush()
            os.fchmod(f.fileno(),mode)
            os.fsync(f.fileno())
            os.replace(tmp, path)
        finally:
            tmp.unlink(missing_ok=True)


def running(files):
    active = []
    for name,(unit,_,_) in SERVICES.items():
        if STORE+name not in files:
            continue
        path = ROOT/'etc/systemd/system'/(unit+'.service')
        if path.is_symlink() or path.exists():
            art.trusted(path)
            require(path.read_text().startswith('# TurboGH local\n'), 'UNIDADE EXTERNA • '+unit)
            cmd = ['systemctl','show',unit,'--property=ActiveState','--value']
            state = subprocess.check_output(cmd,text=True).strip()
            require(state in ('active','inactive','failed'), 'SERVIÇO EM TRANSIÇÃO')
            if state=='active':
                require((ROOT/(STORE+name)).is_file(), 'BINÁRIO ATIVO AUSENTE')
                active.append(name)
    return active


def restart(active):
    for name in active:
        unit,conf,key = SERVICES[name]
        config = (ROOT/'etc/ADMcgh'/conf).read_text()
        port = re.search(r'^'+key+r'="([0-9]{1,5})"$', config, re.M)
        require(port and 0<int(port[1])<=65535, 'PORTA INVÁLIDA • '+unit)
        subprocess.run(['systemctl','restart',unit],check=True,timeout=90)
        subprocess.run(['bash','-c','source /etc/adm-lite/service-guard.sh && healthy "$1" "tcp:$2"',
                        'check',unit,port[1]],check=True,timeout=30)


def mode(name):
    if name in BIN:
        return 0o644 if name.endswith('.json') else 0o755
    return 0o600 if name.endswith(('.py','.json')) else 0o700


def restore(folder, manual=False):
    record = json.loads((folder/'journal').read_text())
    files = {}
    for name, entry in record['entries'].items():
        require(name in ALLOWED, 'CAMINHO DE BACKUP INVÁLIDO')
        path = ROOT/name
        if manual:
            require(not path.is_symlink() and path.is_file() and sha(path.read_bytes())==entry['new'],
                    'ALTERAÇÃO POSTERIOR • '+name)
        data = (folder/name).read_bytes() if entry['old'] else None
        require(data is None or sha(data)==entry['old'], 'BACKUP DANIFICADO')
        files[name] = (data,entry['mode'])
    active = running(files) if manual else record['active']
    for name in active:
        require(files[STORE+name][0] is not None,'PARE O SERVIÇO ANTES DE DESFAZER A PRIMEIRA INSTALAÇÃO')
    if manual:
        # Uma interrupção durante a restauração será concluída na próxima chamada.
        record['active']=active
        replace(folder/'journal',json.dumps(record).encode(),0o600)
        folder=folder.rename(STATE/'pending')
    for name,(data,permissions) in files.items():
        replace(ROOT/name,data,permissions)
    restart(active)
    shutil.rmtree(folder)


def apply(files, tag):
    require(files and set(files)<=ALLOWED, 'PACOTE INVÁLIDO')
    if set(files)&BIN:
        for module, unit in [('BHTTP','turbogh-xhttp'), ('BTUN','turbogh-btun'), ('BTUN','btun'),('dnstt-server','turbogh-slowdns')]:
            if STORE+module in files and (ROOT/'etc/systemd/system'/(unit+'.service')).exists():
                require(subprocess.check_output(['systemctl','show',unit,'-p','ActiveState','--value'],
                        text=True).strip() in ('inactive','failed'), 'PARE O SERVIÇO ANTES DE ATUALIZAR • '+unit)
        dest=ROOT/STORE
        if not dest.exists():
            dest.mkdir(mode=0o755)
            dest.chmod(0o755)
        require(dest.resolve()==dest and dest.stat().st_uid==os.geteuid() and not dest.stat().st_mode&0o022 and dest.stat().st_mode&0o001,
                'DIRETÓRIO DE BINÁRIOS INSEGURO')
        for name in art.NAMES:
            if STORE+name in files and any(os.path.lexists(dest/(name+e)) for e in ('','.json')):
                art.check(name)
    active=running(files)
    pending=STATE/'pending'
    entries={}
    with tempfile.TemporaryDirectory(dir=STATE) as work:
        folder=Path(work)/'snapshot'
        folder.mkdir()
        for name,data in files.items():
            path=ROOT/name
            entry={'old':None,'mode':mode(name),'new':sha(data)}
            if os.path.lexists(path):
                art.trusted(path)
                old=path.read_bytes()
                entry.update(old=sha(old),mode=path.stat().st_mode & 0o777)
                backup=folder/name
                backup.parent.mkdir(parents=True,exist_ok=True)
                backup.write_bytes(old)
            entries[name]=entry
        if all(e['old']==e['new'] for e in entries.values()):
            print('ARQUIVOS JÁ ATUALIZADOS')
            return
        (folder/'journal').write_text(json.dumps(dict(entries=entries,active=active)))
        folder.rename(pending)
    try:
        for name,data in files.items():
            replace(ROOT/name,data,mode(name))
        for name in art.NAMES:
            if STORE+name in files:
                art.check(name)
        if maintain.RECEIPT in files:
            local_app()
        restart(active)
        if tag is not None:
            replace(STATE/'sequence',tag[8:].encode(),0o600)
    except BaseException:
        restore(pending)
        raise
    last=STATE/'last'
    if last.exists():
        shutil.rmtree(last)
    pending.rename(last)
    print('ATUALIZAÇÃO CONCLUÍDA •',tag or 'PAINEL PRINCIPAL')


def require_root():
    require(os.geteuid()==0,'REQUER ROOT')


def main(choice, panel=None):
    require_root()
    require((ROOT/maintain.RECEIPT).is_file(),'INSTALE PRIMEIRO A VERSÃO COM MANIFESTO')
    os.umask(0o077)
    STATE.mkdir(mode=0o700,exist_ok=True)
    require(STATE.resolve()==STATE and STATE.stat().st_uid==os.geteuid() and not STATE.stat().st_mode&0o077,
            'DIRETÓRIO DE ESTADO INSEGURO')
    with (STATE/'lock').open('a') as lock:
        fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
        pending=STATE/'pending'
        if pending.exists():
            restore(pending)
            print('OPERAÇÃO INTERROMPIDA DESFEITA. REPITA A OPÇÃO.')
            return
        if panel is not None:
            current = local_app()
            require(set(panel) == APP | {maintain.RECEIPT}, 'PACOTE INCOMPLETO')
            if current == json.loads(panel[maintain.RECEIPT]):
                print('PAINEL JÁ ATUALIZADO')
                return
            require(current.get('etc/adm-lite/menu') in (REDUCED_MENU, 'a217962cdce0c25caff932ed63e0caed62081682d6e80a63bcce4802cc93dddc', '16eced23f0cb37cba9742ff6d425ea50343a2184f3b6bbe6b7dd3ef30cdd5cf9', 'd0552624db1b127140d8e898efdbadfb441865c4a0c3a6fd61c74e64ed756f5a', '58677e64e694a27240b4cbad98e4812e54ef84da6ebdda71caaf681bafcedc1e', '86ed939d350a2b5ae802f98f1fd228e612b8deb1bfb03043090e904dba1073c2'),
                    'VERSÃO DO MENU NÃO RECONHECIDA')
            require(set(current)==APP, 'INSTALAÇÃO INCOMPATÍVEL')
            apply(panel, None)
        elif choice=='7':
            local_app()
            print('SCRIPT VERIFICADO')
            for name in art.NAMES:
                if (art.STORE/name).exists():
                    art.check(name)
                else:
                    print(name, 'AUSENTE')
        elif choice=='8':
            last=STATE/'last'
            require(last.is_dir(),'NENHUM BACKUP DISPONÍVEL')
            if input('RESTAURAR A ÚLTIMA ALTERAÇÃO? [s/N] ► ').strip().upper() in ('S','SIM'):
                restore(last,True)
                print('RESTAURAÇÃO CONCLUÍDA')
        else:
            tag,files=prepare(choice)
            print(tag, '•', len(files),'ARQUIVOS VALIDADOS')
            print('SHA-256 VERIFICADO • A ORIGEM DEPENDE DO GITHUB RELEASES DO PROJETO')
            answer = input('ATUALIZAR? [S/n] • ENTER = SIM ► ').strip().upper()
            if answer in ('', 'S', 'SIM', 'ATUALIZAR'):
                apply(files,tag)
            else:
                print('ATUALIZAÇÃO CANCELADA')


if __name__=='__main__':
    try:
        main(sys.argv[1])
    except (OSError,ValueError,TypeError,KeyError,EOFError,SyntaxError,subprocess.SubprocessError) as exc:
        sys.exit(f'ATUALIZAÇÃO INTERROMPIDA • {exc}')
