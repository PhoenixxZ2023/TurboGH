"""Extensão incorporada ao verificador para permitir atualização de painéis antigos."""
import asyncio
import getpass
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.parse
import urllib.request

CONFIG = Path('/etc/ADMcgh/modulos')
UNITS = Path('/etc/systemd/system')
KINDS = {'xhttp':'SSH_XHTTP • TLS LOCAL', 'btun':'BTUN • TUN E PAM', 'websocket':'WEBSOCKET', 'python':'PROXY PYTHON', 'slowdns':'SLOWDNS',
         'telegram':'BOT TELEGRAM'}
MARK = '# TurboGH local • módulos\n'
PROGRAM = '/etc/adm-lite/artefatos.py'


def port(value):
    if not re.fullmatch('[1-9][0-9]{0,4}', str(value)) or int(value) > 65535:
        raise ValueError('PORTA INVÁLIDA')
    return int(value)


def zone(value):
    labels = value.lower().rstrip('.').split('.')
    if len(value)>253 or len(labels)<2 or not all(
            re.fullmatch('[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?', x) for x in labels):
        raise ValueError('SUBDOMÍNIO INVÁLIDO')
    return '.'.join(labels)


def bot_reply(update, owner):
    msg = update.get('message', {})
    chat = msg.get('chat', {})
    if (chat.get('type') != 'private' or chat.get('id') != owner
            or msg.get('from', {}).get('id') != owner):
        return None
    command = msg.get('text', '').strip().lower()
    if command == '/status':
        minutes = int(float(Path('/proc/uptime').read_text().split()[0]))//60
        disk = shutil.disk_usage('/')
        return (f'TURBOGH • VPS ONLINE\nTEMPO ATIVO {minutes//60}H {minutes%60}M'
                f'\nCARGA {os.getloadavg()[0]:.2f} • DISCO LIVRE {disk.free//2**30} GB')
    return 'TURBOGH • USE /status PARA CONSULTAR A VPS.'


class DirectOnly(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args):
        raise ValueError('REDIRECIONAMENTO RECUSADO')


def telegram(token, method, fields):
    data = urllib.parse.urlencode(fields).encode()
    url = 'https://api.telegram.org/bot'+token+'/'+method
    with urllib.request.build_opener(DirectOnly).open(url, data, timeout=40) as response:
        result = json.load(response)
    if not result.get('ok'):
        raise ValueError('TELEGRAM INDISPONÍVEL')
    return result['result']


def bot():
    secret = Path(os.environ['CREDENTIALS_DIRECTORY'])/'bot'
    token, owner = secret.read_text().splitlines()
    offset = -1
    while True:
        try:
            updates = telegram(token, 'getUpdates', dict(offset=offset, timeout=25,
                               allowed_updates='["message"]'))
            for update in updates:
                offset = update['update_id']+1
                reply = bot_reply(update, int(owner))
                if reply:
                    telegram(token, 'sendMessage', dict(chat_id=owner, text=reply))
        except Exception:
            # Erros HTTP podem conter o token na URL.
            print('FALHA NA CONSULTA AO TELEGRAM', file=sys.stderr)
            time.sleep(10)


async def relay(client, writer, target):
    upstream = None
    async def pipe(src, dst):
        while True:
            data = await asyncio.wait_for(src.read(65536), 600)
            if not data:
                if dst.can_write_eof():
                    dst.write_eof()
                return
            dst.write(data)
            await asyncio.wait_for(dst.drain(), 30)
    try:
        reader, upstream = await asyncio.wait_for(asyncio.open_connection('127.0.0.1',target), 5)
        tasks = [asyncio.create_task(pipe(client, upstream)), asyncio.create_task(pipe(reader, writer))]
        try:
            await asyncio.gather(*tasks)
        finally:
            for task in tasks:
                task.cancel()
    except (OSError, asyncio.TimeoutError):
        pass
    finally:
        writer.close()
        if upstream:
            upstream.close()


async def python_service(bind, listen, target):
    server = await asyncio.start_server(lambda r,w: relay(r,w,target), bind, listen)
    async with server:
        await server.serve_forever()


def run(*args):
    subprocess.run(args, check=True)


def ctl(*args):
    run('systemctl', *args)


def atomic(path, data, mode=0o600):
    with tempfile.NamedTemporaryFile(dir=path.parent,delete=False) as handle:
        temp = Path(handle.name)
        try:
            handle.write(data)
            os.fchmod(handle.fileno(),mode)
            handle.flush()
            os.replace(temp,path)
        finally:
            temp.unlink(missing_ok=True)


def dns_keys():
    key, pub = CONFIG/'server.key', CONFIG/'server.pub'
    if key.is_symlink() or pub.is_symlink():
        raise ValueError('CAMINHO DE CHAVE INVÁLIDO')
    if not key.exists() and not pub.exists():
        with tempfile.TemporaryDirectory(dir=CONFIG) as tmp:
            a,b = Path(tmp)/'key', Path(tmp)/'pub'
            run('/usr/local/lib/turbogh/dnstt-server','-gen-key','-privkey-file',str(a),
                '-pubkey-file',str(b))
            if not a.stat().st_size or not b.stat().st_size:
                raise ValueError('CHAVES AUSENTES')
            atomic(key,a.read_bytes())
            atomic(pub,b.read_bytes())
    if not all(x.is_file() and not x.is_symlink() and x.stat().st_size for x in (key,pub)):
        raise ValueError('PAR DE CHAVES INCOMPLETO')
    print('CHAVE PÚBLICA •',pub.read_text().strip())


def local_tls():
    import ssl
    crt, key = CONFIG/'xhttp.crt', CONFIG/'xhttp.key'
    if crt.is_symlink() or key.is_symlink():
        raise ValueError('CAMINHO TLS INVÁLIDO')
    if not crt.exists() and not key.exists():
        with tempfile.TemporaryDirectory(dir=CONFIG) as tmp:
            a,b = Path(tmp)/'cert', Path(tmp)/'key'
            run('openssl','req','-x509','-newkey','rsa:2048','-nodes','-days','365',
                '-subj','/CN=localhost','-addext','subjectAltName=IP:127.0.0.1,DNS:localhost',
                '-keyout',str(b),'-out',str(a))
            atomic(crt,a.read_bytes())
            atomic(key,b.read_bytes())
    if not crt.is_file() or not key.is_file() or key.stat().st_mode & 0o077:
        raise ValueError('VERIFIQUE O CERTIFICADO E A CHAVE PRIVADA DO SSH_XHTTP')
    ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER).load_cert_chain(crt,key,password='')
    run('openssl','x509','-in',str(crt),'-noout','-checkend','0','-fingerprint','-sha256')


def check_btun_host():
    if os.uname().machine != 'x86_64' or not Path('/dev/net/tun').is_char_device():
        raise ValueError('BTUN EXIGE AMD64 E DISPOSITIVO TUN')
    profile = Path('/etc/pam.d/turbogh-btun')
    if not profile.is_file() or not profile.stat().st_size:
        raise ValueError('FALTA O PERFIL PAM DEDICADO /etc/pam.d/turbogh-btun')
    trusted(profile)
    if b'/usr/lib/turbogh-btun-pam.py' in profile.read_bytes():
        sock = Path('/run/turbogh-btun-pam.sock')
        if (sock.is_symlink() or not sock.is_socket() or
                subprocess.run(['/usr/bin/systemctl','is-active','--quiet','turbogh-btun-pam.socket'],
                               timeout=5).returncode):
            raise ValueError('AUTENTICAÇÃO BTUN INDISPONÍVEL • VERIFIQUE turbogh-btun-pam.socket')


def btun_user():
    import pwd
    try:
        account = pwd.getpwnam('turbogh-btun')
    except KeyError:
        return None
    if (not account.pw_uid or not account.pw_gid or account.pw_shell not in
            ('/usr/sbin/nologin','/sbin/nologin','/bin/false')):
        raise ValueError('CONTA DE SERVIÇO INCOMPATÍVEL • NENHUMA ALTERAÇÃO')
    return account.pw_uid


def check_network(routes):
    import ipaddress
    subnet = ipaddress.ip_network('10.77.0.0/16')
    for route in routes:
        dst = route.get('dst','default')
        if dst not in ('default','0.0.0.0/0') and subnet.overlaps(ipaddress.ip_network(dst,strict=False)):
            raise ValueError('REDE 10.77.0.0/16 EM USO • INTERFACE NÃO CRIADA')


def prepare_tun():
    check_btun_host()
    uid = btun_user()
    interface = Path('/sys/class/net/tgbtun0')
    if interface.exists():
        btun_ready()
        print('INTERFACE JÁ CONFIGURADA')
        return
    check_network(json.loads(subprocess.check_output(['ip','-j','-4','route','show','table','all'])))
    print('INTERFACE tgbtun0 • 10.77.0.1/16 • SEM NAT OU ENCAMINHAMENTO')
    print('A INTERFACE PERSISTE ATÉ REINICIAR A VPS. A CONTA DE SERVIÇO É MANTIDA.')
    if uid is None:
        print('SERÁ CRIADA A CONTA DE SISTEMA turbogh-btun SEM SHELL OU SENHA.')
    if input('PREPARAR A INTERFACE? [s/N] ► ').strip().upper() not in ('S','SIM'):
        return
    if uid is None:
        run('/usr/sbin/useradd','--system','--no-create-home','--home-dir','/nonexistent',
            '--shell','/usr/sbin/nologin','--user-group','turbogh-btun')
        uid = btun_user()
        if not uid:
            raise ValueError('CONTA DE SERVIÇO NÃO CONFIRMADA')
    run('ip','tuntap','add','dev','tgbtun0','mode','tun','user',str(uid))
    try:
        run('ip','addr','add','10.77.0.1/16','dev','tgbtun0')
        run('ip','link','set','dev','tgbtun0','up')
        btun_ready()
    except BaseException:
        if (interface/'owner').read_text().strip()==str(uid):
            run('ip','tuntap','del','dev','tgbtun0','mode','tun')
        raise
    print('INTERFACE PRONTA • USE 01 PARA CONFIGURAR O SERVIÇO LOCAL')


def btun_ready():
    check_btun_host()
    uid = btun_user()
    if not uid:
        raise ValueError('CONTA DE SERVIÇO AUSENTE • USE A OPÇÃO 11')
    owner = Path('/sys/class/net/tgbtun0/owner')
    if not uid or not owner.is_file() or owner.read_text().strip()!=str(uid):
        raise ValueError('TUN tgbtun0 DEVE SER PERSISTENTE E PERTENCER AO SERVIÇO')
    info = json.loads(subprocess.check_output(['ip','-j','-4','addr','show','dev','tgbtun0']))
    if not info or 'UP' not in info[0]['flags'] or not any(
            a.get('local')=='10.77.0.1' and a.get('prefixlen')==16 for a in info[0]['addr_info']):
        raise ValueError('TUN tgbtun0 EXIGE ENDEREÇO 10.77.0.1/16 E INTERFACE ATIVA')


def verify_module(kind, install=False):
    modules = {'xhttp':('BHTTP','04'), 'btun':('BTUN','05'), 'slowdns':('dnstt-server','10')}
    if kind not in modules:
        return
    binary, option = modules[kind]
    if kind=='btun':
        btun_ready()
    if install and not (STORE/binary).exists():
        run('bash','/etc/adm-lite/update.sh',option)
    check(binary)
    if kind=='xhttp':
        local_tls()


def render(kind, bind='127.0.0.1', listen=0, target=0, domain=''):
    if kind not in KINDS or bind not in ('127.0.0.1','0.0.0.0'):
        raise ValueError('SERVIÇO INVÁLIDO')
    creds = []
    if kind in ('telegram','python'):
        creds.append('program:'+PROGRAM)
    identity = 'DynamicUser=yes'
    devices = 'PrivateDevices=yes'
    if kind in ('xhttp','btun') and bind!='127.0.0.1':
        raise ValueError('SOMENTE ESCUTA LOCAL')
    if kind == 'btun':
        listen = port(listen)
        identity = 'User=turbogh-btun'
        devices = 'DevicePolicy=closed\nDeviceAllow=/dev/net/tun rw'
        cmd = (f'/usr/local/lib/turbogh/BTUN -tcp-listen {bind}:{listen} -udp-listen {bind}:{listen} '
               '-tun tgbtun0 -subnet 10.77.0.0/16 -auth pam -pam-service turbogh-btun -stats-file=')
    elif kind == 'telegram':
        creds.append('bot:'+str(CONFIG/'bot'))
        cmd = '/usr/bin/python3 -I %d/program modulo bot'
    else:
        listen, target = port(listen), port(target)
        if listen == target and kind != 'slowdns':
            raise ValueError('ESCOLHA PORTAS DIFERENTES')
        if kind == 'xhttp':
            creds.extend(['cert:'+str(CONFIG/'xhttp.crt'),'key:'+str(CONFIG/'xhttp.key')])
            cmd = (f'/usr/local/lib/turbogh/BHTTP -listen= -xhttp-listen {bind}:{listen} '
                   f'-target 127.0.0.1:{target} -tls-cert %d/cert -tls-key %d/key')
        elif kind == 'websocket':
            cmd = f'/usr/bin/websockify {bind}:{listen} 127.0.0.1:{target}'
        elif kind == 'python':
            cmd = f'/usr/bin/python3 -I %d/program modulo tcp {bind} {listen} {target}'
        else:
            creds.append('key:'+str(CONFIG/'server.key'))
            cmd = (f'/usr/local/lib/turbogh/dnstt-server -udp {bind}:{listen} '
                   f'-privkey-file %d/key {zone(domain)} 127.0.0.1:{target}')
    cmd = cmd.replace('%d/', '${CREDENTIALS_DIRECTORY}/')
    credentials = ''.join('LoadCredential='+c+'\n' for c in creds)
    condition = 'ConditionPathExists=/sys/class/net/tgbtun0\n' if kind=='btun' else ''
    caps = 'CAP_NET_BIND_SERVICE' if 0 < listen < 1024 else ''
    return MARK+f"""[Unit]
Description=TurboGH {kind}
After=network-online.target
{condition}[Service]
{identity}
NoNewPrivileges=yes
PrivateTmp=yes
{devices}
ProtectSystem=strict
ProtectHome=yes
CapabilityBoundingSet={caps}
AmbientCapabilities={caps}
LimitNOFILE=2048
TasksMax=128
MemoryMax=256M
{credentials}ExecStart={cmd}
Restart=on-failure
RestartSec=5
[Install]
WantedBy=multi-user.target
"""


def owned(name, path):
    if (path.is_symlink() or path.exists() and (not path.is_file() or not path.read_text().startswith(MARK))
            or any((Path(base)/(name+suffix)).exists() for base in
                   ['/lib/systemd/system','/usr/lib/systemd/system','/run/systemd/system']
                   for suffix in ('','.d')) or Path(str(path)+'.d').exists()):
        raise ValueError('UNIDADE EXTERNA PRESERVADA')


def configure(kind, name, path):
    bind, listen, target, domain, token = '127.0.0.1', 0, 0, '', None
    if kind == 'btun':
        btun_ready()
        listen = port(input('PORTA LOCAL TCP E UDP [7301] ► ') or 7301)
        proto = 'tcp'
        print(f'127.0.0.1:{listen} TCP E UDP • tgbtun0 • PAM DEDICADO')
        if not path.exists():
            for protocol in ('tcp','udp'):
                run('bash','-c','source /etc/adm-lite/service-guard.sh && free_port "$1" "$2"',
                    'check',protocol,str(listen))
    elif kind == 'telegram':
        owner = input('ID NUMÉRICO DO ADMINISTRADOR ► ').strip()
        if not re.fullmatch('[1-9][0-9]{0,18}',owner):
            raise ValueError('ID INVÁLIDO')
        if not sys.stdin.isatty():
            raise ValueError('USE UM TERMINAL PRIVADO')
        token = getpass.getpass('TOKEN DO BOT EXCLUSIVO ► ').strip()
        if not re.fullmatch('[0-9]+:[a-zA-Z0-9_-]{20,}',token):
            raise ValueError('TOKEN INVÁLIDO')
        try:
            telegram(token,'getMe',{})
            if telegram(token,'getWebhookInfo',{}).get('url'):
                raise ValueError()
        except Exception:
            raise ValueError('CONFIRA A CONEXÃO E USE UM BOT VÁLIDO SEM WEBHOOK') from None
        token = (token+'\n'+owner+'\n').encode()
    else:
        if kind == 'slowdns':
            check('dnstt-server')
            domain = zone(input('SUBDOMÍNIO NS ► ').strip())
        if kind == 'websocket' and not Path('/usr/bin/websockify').is_file():
            if input('INSTALAR WEBSOCKIFY PELO APT? [S/n] ► ').strip().upper() not in ('','S','SIM'):
                return
            run('apt-get','update')
            run('apt-get','install','-y','--no-remove','--no-upgrade','websockify')
        default = {'xhttp':8443,'websocket':8080,'python':8081,'slowdns':5300}[kind]
        listen = port(input(f'PORTA DE ESCUTA [{default}] ► ') or default)
        target = port(input('PORTA DO SSH LOCAL [22] ► ') or 22)
        if kind!='xhttp' and input('ESCUTAR EM TODAS AS INTERFACES? [s/N] ► ').upper()=='S':
            bind='0.0.0.0'
        proto = 'udp' if kind=='slowdns' else 'tcp'
        print(f'{bind}:{listen} {proto.upper()} → SSH LOCAL {target}')
        if not path.exists():
            run('bash','-c','source /etc/adm-lite/service-guard.sh && free_port "$1" "$2"',
                'check',proto,str(listen))
    unit = render(kind,bind,listen,target,domain)
    if input('INSTALAR E INICIAR O SERVIÇO? [S/n] ► ').strip().upper() not in ('','S','SIM'):
        return
    if kind in ('btun','xhttp'):
        verify_module(kind,True)
    if kind=='slowdns':
        dns_keys()
    secret=CONFIG/'bot'
    was_active = path.exists() and subprocess.call(['systemctl','is-active','--quiet',name])==0
    was_enabled = path.exists() and subprocess.call(['systemctl','is-enabled','--quiet',name])==0
    previous = {p:p.read_bytes() if p.exists() else None for p in ([path,secret] if token else [path])}
    try:
        if token:
            atomic(secret,token)
        atomic(path,unit.encode(),0o644)
        ctl('daemon-reload')
        ctl('restart',name)
        if listen:
            run('bash','-c','source /etc/adm-lite/service-guard.sh && healthy "$1" "$2"',
                'check',name,proto+':'+str(listen))
            if kind=='btun':
                run('bash','-c','source /etc/adm-lite/service-guard.sh && healthy "$1" "$2"',
                    'check',name,'udp:'+str(listen))
        else:
            time.sleep(1)
            ctl('is-active','--quiet',name)
        if kind != 'btun' or was_enabled:
            ctl('enable',name)
        else:
            print('BTUN • INÍCIO MANUAL. USE 08 SOMENTE SE A TUN FOR RECRIADA NO BOOT.')
    except BaseException:
        subprocess.call(['systemctl','stop',name])
        if not was_enabled:
            subprocess.call(['systemctl','disable',name])
        for p,data in previous.items():
            if data is None:
                p.unlink(missing_ok=True)
            else:
                atomic(p,data,0o644 if p==path else 0o600)
        ctl('daemon-reload')
        if was_active:
            ctl('start',name)
        raise
    print('SERVIÇO ATIVO')


def repair_credentials():
    """Só altera os argumentos de credenciais das unidades geradas pelo painel."""
    if os.geteuid():
        raise ValueError('REQUER ROOT')
    candidates = {'turbogh-'+k+'.service': MARK for k in ('xhttp','python','telegram','slowdns')}
    candidates['hcr-server.service'] = '# TurboGH local\n'
    changes = {}
    for name, mark in candidates.items():
        path = UNITS/name
        if not os.path.lexists(path):
            continue
        try:
            trusted(path)
            if name != 'hcr-server.service':
                owned(name,path)
            if any(os.path.lexists(Path(base)/(name+suffix))
                   for base in ('/run/systemd/system','/usr/lib/systemd/system','/lib/systemd/system')
                   for suffix in ('','.d')) or os.path.lexists(str(path)+'.d'):
                raise ValueError()
            old = path.read_bytes()
            if not old.startswith(mark.encode()) or b'\nDynamicUser=yes\n' not in old:
                raise ValueError()
            lines = old.splitlines(keepends=True)
            starts = [i for i,x in enumerate(lines) if x.startswith(b'ExecStart=')]
            if len(starts)!=1:
                raise ValueError()
            i = starts[0]
            args = lines[i]
            refs = re.findall(rb' %d/(cert|key|program)(?=\s|$)',args)
            if not refs:
                continue
            if any(b'\nLoadCredential='+ref+b':/' not in old for ref in refs):
                raise ValueError()
            lines[i] = re.sub(rb' %d/(?=(?:cert|key|program)(?:\s|$))', b' ${CREDENTIALS_DIRECTORY}/',args)
            changes[path] = (old,b''.join(lines),path.stat().st_mode & 0o777)
            print('CORREÇÃO DISPONÍVEL •',name)
        except (ValueError,OSError):
            print('UNIDADE EXTERNA OU INCOMPATÍVEL PRESERVADA •',name)
    if not changes:
        print('NENHUMA UNIDADE COMPATÍVEL PENDENTE')
        return
    if input('CORRIGIR CAMINHOS SEM REINICIAR SERVIÇOS? [s/N] ► ').strip().upper() not in ('S','SIM'):
        return
    updated = []
    try:
        for path,(old,new,mode) in changes.items():
            trusted(path)
            if path.read_bytes()!=old:
                raise ValueError('UNIDADE ALTERADA DURANTE A REVISÃO')
            atomic(path,new,mode)
            updated.append(path)
        ctl('daemon-reload')
        for path in updated:
            state = subprocess.check_output(['systemctl','show',path.name,'-p','LoadState','--value'],text=True)
            if state.strip() != 'loaded':
                raise ValueError('SYSTEMD NÃO CARREGOU '+path.name)
    except BaseException:
        for path in updated:
            old,_,mode = changes[path]
            atomic(path,old,mode)
        if updated:
            ctl('daemon-reload')
        raise
    print('UNIDADES CORRIGIDAS • REINICIE CADA SERVIÇO PELO MENU QUANDO CONVENIENTE')


def manage_module(kind):
    if kind not in KINDS or os.geteuid()!=0:
        raise ValueError('MÓDULO INVÁLIDO OU SEM ROOT')
    import fcntl
    os.umask(0o077)
    CONFIG.mkdir(mode=0o700,exist_ok=True)
    if CONFIG.resolve()!=CONFIG or CONFIG.stat().st_uid or CONFIG.stat().st_mode & 0o077:
        raise ValueError('PASTA INSEGURA')
    name = 'turbogh-'+kind+'.service'
    path = UNITS/name
    with (CONFIG/'lock').open('a') as lock:
        fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
        while True:
            owned(name,path)
            actions = {'1':'INSTALAR OU CONFIGURAR','2':'ESTADO','3':'INICIAR',
                       '4':'PARAR','5':'REMOVER','6':'LOGS'}
            actions.update({'8':'ATIVAR NO INÍCIO','9':'DESATIVAR NO INÍCIO','10':'REINICIAR'})
            if kind=='btun':
                actions['11']='PREPARAR TUN LOCAL ATÉ REINICIAR'
                actions['7']='TESTE TEMPORÁRIO EM REDE ISOLADA'
            if kind=='slowdns':
                actions['7']='CHAVE PÚBLICA'
            panel(KINDS[kind], *(f'{int(k):02} {v}' for k,v in sorted(actions.items(),key=lambda x:int(x[0]))), '00 VOLTAR')
            selected=input('OPÇÃO ► ').lstrip('0')
            if not selected:
                return
            if selected not in actions:
                continue
            panel(KINDS[kind], actions[selected])
            if selected=='1':
                configure(kind,name,path)
            elif selected=='11' and kind=='btun':
                prepare_tun()
            elif selected=='7' and kind=='btun':
                run('bash','/etc/adm-lite/menu-bhttp','teste-btun')
                continue
            elif selected=='7' and kind=='slowdns' and (CONFIG/'server.pub').is_file():
                print((CONFIG/'server.pub').read_text().strip())
            elif not path.exists():
                print('SERVIÇO NÃO INSTALADO')
            elif selected=='2':
                subprocess.call(['systemctl','--no-pager','status',name])
            elif selected in ('3','8','9','10'):
                if selected!='9':
                    verify_module(kind)
                ctl({'3':'start','8':'enable','9':'disable','10':'restart'}[selected],name)
                if selected in ('3','10'):
                    ctl('is-active','--quiet',name)
                print('OPERAÇÃO CONCLUÍDA')
            elif selected=='4':
                ctl('stop',name)
                print('SERVIÇO PARADO')
            elif selected=='5' and input('REMOVER SERVIÇO? [s/N] ► ').strip().upper() in ('S','SIM'):
                ctl('disable','--now',name)
                path.unlink()
                ctl('daemon-reload')
                print('SERVIÇO REMOVIDO')
                if kind=='telegram':
                    (CONFIG/'bot').unlink(missing_ok=True)
                if kind=='slowdns':
                    print('CHAVES LOCAIS PRESERVADAS')
            elif selected=='6':
                run('journalctl','--no-pager','-u',name,'-n','25')
            if sys.stdin.isatty():
                input('ENTER PARA VOLTAR ► ')


if __name__=='__main__' and sys.argv[1:2]==['modulo']:
    try:
        if sys.argv[2]=='reparar':
            repair_credentials()
        elif sys.argv[2]=='bot':
            bot()
        elif sys.argv[2]=='tcp':
            asyncio.run(python_service(sys.argv[3],port(sys.argv[4]),port(sys.argv[5])))
        else:
            manage_module(sys.argv[2])
    except (ValueError, OSError, EOFError, subprocess.SubprocessError) as e:
        sys.exit('MÓDULO INTERROMPIDO • '+str(e))
