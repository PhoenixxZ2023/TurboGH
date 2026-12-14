"""Testes isolados. Nunca usam contas, serviços ou binários reais."""
import json
import shutil
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import unittest
from unittest.mock import patch, call

import hashlib
import build_protocol
import deploy
from deploy import ROOT
sys.path.insert(0, str(ROOT/'core'))
import artefatos
import contas
import maintain
import modulos as mod


class Release(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        (self.root/'etc').mkdir()
        (self.root/'usr/bin').mkdir(parents=True)
        self.files = deploy.payload()
        self.base = self.root/'etc/adm-lite'

    def test_modulos(self):
        self.install()
        code = (self.base/'artefatos.py').read_bytes()
        env = {'__name__':'test'}
        exec(compile(code,'painel','exec'),env)
        for kind in mod.KINDS:
            unit = env['render'](kind,'127.0.0.1',5300,22,'ns.example.org')
            self.assertIn('\nExecStart=',unit)
            self.assertNotIn('\\n',unit)
            self.assertIn('User=turbogh-btun' if kind=='btun' else 'DynamicUser=yes',unit)
        for invalid in ['-1','65536','22;id','']:
            self.assertRaises(ValueError,mod.port,invalid)
        self.assertRaises(ValueError,mod.zone,'ns.example\nExecStart=bad')
        self.assertRaises(ValueError,mod.render,'python','127.0.0.1',22,22)

    def test_local_protocols(self):
        for kind in ('xhttp','btun'):
            self.assertRaises(ValueError,mod.render,kind,'0.0.0.0',8443,22)
            self.assertRaises(ValueError,mod.render,kind,'127.0.0.1','22;id',22)
        unit=mod.render('xhttp','127.0.0.1',8443,22)
        self.assertIn('-listen= -xhttp-listen 127.0.0.1:8443',unit)
        self.assertIn('-tls-cert ${CREDENTIALS_DIRECTORY}/cert -tls-key ${CREDENTIALS_DIRECTORY}/key',unit)
        unit=mod.render('btun','127.0.0.1',7301)
        self.assertIn('-auth pam -pam-service turbogh-btun',unit)
        self.assertIn('-udp-listen 127.0.0.1:7301',unit)
        self.assertNotIn('CAP_NET_ADMIN',unit)
        with patch.object(mod,'btun_ready',side_effect=ValueError), patch.object(mod,'run') as run:
            self.assertRaises(ValueError,mod.verify_module,'btun',True)
            run.assert_not_called()

    def test_unified_menu(self):
        import re
        menu=(ROOT/'core/menu').read_text()
        main=menu.split("page 'PAINEL PRINCIPAL'")[1]
        for name in ('BHTTP','BADVPN','HCR','BTUN'):
            self.assertNotIn(name,main)
        self.assertIn('05 CONEXÕES E PROTOCOLOS',main)
        for title in ('CONEXÕES E PROTOCOLOS','FERRAMENTAS E DIAGNÓSTICOS'):
            body=menu.split("page '"+title+"'")[1].split('esac')[0]
            codes=re.findall(r"'(\d\d) ",body.split('pick ||')[0])
            self.assertEqual(len(codes),len(set(codes)))
            for code in codes:
                self.assertIn(code+')',body)
            self.assertIn('00',codes)

    def test_reparar(self):
        unit=self.root/'turbogh-xhttp.service'
        new=mod.render('xhttp','127.0.0.1',8443,22)
        old=new.replace('${CREDENTIALS_DIRECTORY}/','%d/')
        unit.write_text(old)
        external=self.root/'hcr-server.service'
        external.write_text('externa')
        with patch.object(mod,'UNITS',self.root), patch.object(mod.os,'geteuid',return_value=0), \
             patch.object(mod,'trusted',create=True), patch.object(mod,'ctl') as ctl, \
             patch.object(mod.subprocess,'check_output',side_effect=['error','loaded']), \
             patch('builtins.input',side_effect=['','S','S']):
            mod.repair_credentials()
            self.assertEqual(unit.read_text(),old)
            self.assertRaises(ValueError,mod.repair_credentials)
            self.assertEqual(unit.read_text(),old)
            mod.repair_credentials()
            self.assertEqual(unit.read_text(),new)
            mod.repair_credentials()
            self.assertEqual(ctl.call_args_list,[call('daemon-reload')]*3)
            self.assertEqual(external.read_text(),'externa')

    def test_tun_conflict(self):
        mod.check_network([{'dst':'default'},{'dst':'172.16.0.0/16'}])
        for conflict in ('10.77.1.0/24','10.77.0.0/16','10.0.0.0/8','10.77.0.1'):
            self.assertRaises(ValueError,mod.check_network,[{'dst':conflict}])

    def test_tun_cancel(self):
        with patch.object(mod,'check_btun_host'), patch.object(mod,'btun_user',return_value=None), \
             patch.object(Path,'exists',return_value=False), patch.object(mod,'run') as run, \
             patch.object(mod.subprocess,'check_output',return_value=b'[]'), patch('builtins.input',return_value=''):
            mod.prepare_tun()
            run.assert_not_called()

    def test_tun_rollback(self):
        with patch.object(mod,'check_btun_host'), patch.object(mod,'btun_user',return_value=1234), \
             patch.object(Path,'exists',return_value=False), patch.object(Path,'read_text',return_value='1234'), \
             patch.object(mod,'run',side_effect=[None,ValueError,None]) as run, \
             patch.object(mod.subprocess,'check_output',return_value=b'[]'), patch('builtins.input',return_value='S'):
            self.assertRaises(ValueError,mod.prepare_tun)
            run.assert_called_with('ip','tuntap','del','dev','tgbtun0','mode','tun')

    def test_existing_services(self):
        source=(ROOT/'core/menu').read_text().split('existing_service() {')[1].split('protocols() {')[0]
        code='existing_service() {'+source+"""
page(){ rows=(); }
items(){ :; }
pause(){ :; }
pick(){ read -r selection; }
systemctl(){
    case "$*" in
        *LoadState*) echo loaded ;;
        *ActiveState*) echo active ;;
        *) echo "$*" ;;
    esac
}
existing_service "$1"
"""
        for name in ('xray.service','hysteria-server.service'):
            result=subprocess.run(['bash','-c',code,'test',name],input='3\nn\n2\ns\n0\n',
                                  capture_output=True,text=True,timeout=4,check=True)
            self.assertIn('start '+name,result.stdout)
            self.assertNotIn('stop '+name,result.stdout)
            self.assertIn('ALTERAÇÃO CONFIRMADA',result.stdout)

    def test_modelos_systemd(self):
        for kind in mod.KINDS:
            unit=mod.render(kind,'127.0.0.1',8443,22,'ns.example.org')
            self.assertNotIn('%d/',unit)
            if 'LoadCredential=' in unit:
                self.assertIn('${CREDENTIALS_DIRECTORY}/', unit)
            if shutil.which('systemd-analyze'):
                import re
                path=self.root/f'turbogh-{kind}.service'
                path.write_text(re.sub(r'ExecStart=\S+', 'ExecStart=/usr/bin/true',unit))
                subprocess.run(['systemd-analyze','verify',str(path)],check=True,capture_output=True)

    def test_bot(self):
        msg = {'chat':{'id':4,'type':'private'},'from':{'id':4},'text':'/status'}
        self.assertIn('\nTEMPO',mod.bot_reply({'message':msg},4))
        self.assertIsNone(mod.bot_reply({'message':msg},3))
        msg['chat']['type']='group'
        self.assertIsNone(mod.bot_reply({'message':msg},4))

    def test_modulo_rollback(self):
        path=self.root/'teste.service'
        path.write_text(mod.MARK+'antigo')
        with patch('builtins.input',side_effect=['','','N','S']), \
             patch.object(mod.subprocess,'call',return_value=0), \
             patch.object(mod,'ctl') as ctl, patch.object(mod,'run',side_effect=ValueError):
            self.assertRaises(ValueError,mod.configure,'python',path.name,path)
            ctl.assert_called_with('start',path.name)
        self.assertEqual(path.read_text(),mod.MARK+'antigo')

    def install(self):
        deploy.deploy(self.root, self.files)

    def shell(self, code, ok=True):
        r = subprocess.run(['bash', '-c', 'source core/service-guard.sh\n'+code], cwd=ROOT,
                           capture_output=True, text=True, timeout=8)
        self.assertEqual(r.returncode == 0, ok, r.stderr)
        return r.stdout

    def test_installer_without_input(self):
        # Execute o script com um substituto isolado, inclusive nos testes como root.
        for folder in ('tools', 'core'):
            (self.root/folder).mkdir()
        (self.root/'tools/release.json').write_text('{}')
        (self.root/'core/menu').write_text('menu')
        (self.root/'tools/deploy.py').write_text('import sys\nprint(sys.argv[1])\n')
        for script in ('install.sh', 'setup', 'setup.sh'):
            (self.root/script).write_bytes((ROOT/script).read_bytes())
            for args, status, expected in [
                    ([], 0, 'install'), (['--check'], 0, 'check'), (['--upgrade'], 0, 'upgrade'),
                    (['--invalid'], 2, ''), (['--check','extra'], 2, '')]:
                with self.subTest(script=script, args=args):
                    r = subprocess.run(['bash',script,*args],cwd=self.root,
                                       stdin=subprocess.DEVNULL,capture_output=True,
                                       text=True,timeout=5)
                    self.assertEqual(r.returncode,status,r.stderr)
                    self.assertEqual(r.stdout.strip(),expected)

    def test_direct_installer(self):
        # A origem simulada fornece os arquivos reais, sem rede nem escrita em /etc.
        (self.root/'install.sh').write_bytes((ROOT/'install.sh').read_bytes())
        tools = self.root/'bin'
        tools.mkdir()
        for name in ('bash', 'dirname', 'python3'):
            (tools/name).symlink_to(shutil.which(name))
        for client in ('wget', 'curl'):
            stub = tools/client
            stub.write_text("""#!/bin/bash
set -eu
file=${!#}
target=${@: -2:1}
[[ $file == "https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/"* ]]
relative=${file#*TurboGH/*/}
[[ $relative != "$FAIL" ]] || exit 8
/bin/cp "$SOURCE/$relative" "$target"
if [[ $relative == "$CORRUPT" ]]; then echo bad >> "$target"; fi
""")
            stub.chmod(0o700)
            for bad, fail in [('', ''), ('tools/deploy.py',''), ('tools/release.json',''),
                              ('core/menu',''), ('','core/menu')]:
                with self.subTest(client=client, bad=bad, fail=fail):
                    env=dict(os.environ, PATH=str(tools), SOURCE=str(ROOT),
                             TMPDIR=str(self.root), CORRUPT=bad, FAIL=fail)
                    r=subprocess.run(['bash','install.sh','--check'],cwd=self.root,
                                     env=env,stdin=subprocess.DEVNULL,capture_output=True,
                                     text=True,timeout=15)
                    self.assertEqual(r.returncode==0,not (bad or fail),r.stderr)
                    if bad:
                        self.assertIn('SHA-256 DIVERGENTE', r.stderr)
                    if not (bad or fail):
                        self.assertIn('ARQUIVOS LOCAIS CONFERIDOS',r.stdout)
                    self.assertFalse(list(self.root.glob('turbogh-*')))
            stub.unlink()

    def test_install(self):
        originals = ['etc/crontab','etc/resolv.conf','etc/pam.d/common-password',
                     'etc/ssh/sshd_config','etc/nginx/sites-enabled/default','tmp/test']
        for path in originals:
            f = self.root/path
            f.parent.mkdir(parents=True, exist_ok=True)
            f.write_text('original')
        self.install()
        maintain.verify(self.root)
        for name in self.files:
            self.assertEqual((self.root/name).stat().st_mode & 0o077,0)
        for name in originals:
            self.assertEqual((self.root/name).read_text(),'original')

    def test_again(self):
        self.install()
        with self.assertRaises(FileExistsError):
            self.install()
        maintain.verify(self.root)

    def test_conflict(self):
        (self.root/'usr/bin/hcr').symlink_to('absent')
        with self.assertRaises(FileExistsError):
            self.install()
        self.assertFalse(self.base.exists())

    def test_partial(self):
        self.files['etc/adm-lite/missing/x'] = b'x'
        with self.assertRaises(FileNotFoundError):
            self.install()
        self.assertFalse(self.base.exists())
        self.assertEqual(list((self.root/'usr/bin').iterdir()), [])

    def test_modified(self):
        self.install()
        (self.base/'menu').write_text('alterado')
        with self.assertRaises(ValueError):
            maintain.verify(self.root, True)
        self.assertTrue((self.root/'usr/bin/adm').exists())

    def test_remove(self):
        self.install()
        f = self.base/'userDIR/ana'
        f.write_text('dados')
        maintain.verify(self.root, True)
        self.assertEqual(f.read_text(),'dados')
        self.assertFalse((self.root/'usr/bin/menu').exists())

    def test_integrity(self):
        (self.root/'tools').mkdir()
        name = 'tools/release.json'
        (self.root/name).write_bytes((ROOT/name).read_bytes())
        (self.root/'core').mkdir()
        (self.root/'core/menu').write_text('alterado')
        with patch.object(deploy,'ROOT',self.root), self.assertRaises(ValueError):
            deploy.payload()

    def test_senha_visivel(self):
        with patch.object(contas.sys,'stdin') as terminal, patch.object(contas.sys,'stdout') as out, \
                patch.object(contas.subprocess,'run') as command:
            terminal.readline.return_value='teste $123!\n'
            contas.change_password('ana')
            terminal.readline.assert_called_once_with()
            command.assert_called_once_with(['/usr/sbin/chpasswd'],input=b'ana:teste $123!\n',check=True)
            self.assertNotIn('teste $123!',str(out.write.call_args_list))
            command.reset_mock()
            for value in ('','\n','  \n','texto\x00\n','sem-enter'):
                terminal.readline.return_value=value
                self.assertRaises(ValueError,contas.change_password,'ana')
            command.assert_not_called()

    def test_cancelar_senha_desfaz_criacao(self):
        self.install()
        user = SimpleNamespace(pw_uid=1042,pw_name='ana')
        with patch.object(contas,'BASE',self.base/'userDIR'), patch.object(contas.pwd,'getpwnam',return_value=user), \
                patch.object(contas,'run') as run, patch.object(contas,'change_password',side_effect=ValueError):
            self.assertRaises(ValueError,contas.manage,'1','ana','15')
            run.assert_called_with('userdel','ana')
            self.assertFalse((contas.BASE/'ana').exists())

    def test_accounts(self):
        self.install()
        user = SimpleNamespace(pw_uid=1042,pw_name='ana',pw_shell='/bin/false',pw_gecos='TurboGH')
        with patch.object(contas,'BASE',self.base/'userDIR'), patch.object(contas.pwd,'getpwnam',return_value=user), patch.object(contas,'run') as run, patch.object(contas,'change_password') as change:
            contas.manage('1','ana','15')
            other = contas.BASE/'bia'
            other.write_text('dados')
            record = contas.BASE/'ana'
            before = record.read_text()
            contas.manage('3','ana')
            self.assertEqual(change.call_args_list,[call('ana'),call('ana')])
            self.assertEqual(record.read_text(), before)
            self.assertNotIn('senha', before)
            self.assertEqual(other.read_text(),'dados')
            user.pw_uid=0
            with self.assertRaises(ValueError):
                contas.manage('3','ana')

    def test_backup(self):
        self.install()
        (self.base/'userDIR/ana').write_text('senha: teste\nlimite: 2\ndata: 2026-12-25\n')
        script = (ROOT/'Plugins/m_backup.sh').read_text().replace('/etc/adm-lite',str(self.base))
        subprocess.run(['bash','-c',script],check=True,capture_output=True)
        f, = (self.base/'backups').iterdir()
        self.assertIn('ana\t2\t2026-12-25',f.read_text())
        self.assertNotIn('teste',f.read_text())
        self.assertEqual(f.stat().st_mode & 0o777,0o600)

    def test_ports(self):
        for port in ('0','08','65536','1a','-1','1 2'):
            self.shell('valid_port "'+port+'"',False)
        self.shell('valid_port 65535')
        self.shell('ss(){ echo busy; }; free_port tcp 7300',False)
        self.shell('ss(){ [[ "$2" == "-uan" ]]; }; free_port udp 7300')
        self.shell('ss(){ return 1; }; free_port tcp 80',False)

    def test_settings(self):
        self.shell('read_settings <(echo BTUN_TCP=7301) BTUN_TCP && [[ $BTUN_TCP == 7301 ]]')
        self.shell('read_settings <(echo BTUN_TCP=bad) BTUN_TCP',False)

    def test_unknown_binary(self):
        self.shell('approved DESCONHECIDO',False)

    def test_service(self):
        mocks = 'sleep(){ :; }; systemctl(){ echo 345; }; ss(){ echo "pid=345,"; }; '
        self.shell(mocks+'healthy btun tcp:7301 udp:7301')
        self.shell(mocks.replace('pid=345','pid=123')+'healthy hcr-server tcp:80',False)
        self.shell(mocks+'systemctl(){ return 1; }; healthy bhttp tcp:80',False)

    def test_json(self):
        src = (ROOT/'Plugins/UDP_menu.sh').read_text().split('\n)\n')[0]+'\n)\n'
        out = self.root/'config.json'
        src = src.replace('/etc/adm-lite/HYSTERIA/config.json',str(out))
        self.shell(src+'''json_hysteria Plugins/config.json '.obfs=$valor' 'a&b/c' ''')
        self.assertEqual(json.loads(out.read_text())['obfs'],'a&b/c')
        before = out.read_bytes()
        self.shell(src+'''json_hysteria Plugins/config.json 'null' '' ''',False)
        self.assertEqual(before,out.read_bytes())

    def test_rollback_service(self):
        directory = self.root/'units'
        directory.mkdir()
        unit = directory/'btun.service'
        unit.write_text('# TurboGH local\noriginal')
        config = self.root/'btun.conf'
        config.write_text('original')
        guard = (ROOT/'core/service-guard.sh').read_text().replace('/etc/systemd/system',str(directory))
        script = guard + f"""
        systemctl() {{ :; }}
        begin_change btun {config}
        echo novo > "$tg_path"
        echo nova > "$tg_config"
        exit 1
        """
        self.shell(script,False)
        self.assertEqual(unit.read_text(),'# TurboGH local\noriginal')
        self.assertEqual(config.read_text(),'original')

    def test_moldura(self):
        import re
        for columns in [20,24,32,40,42,56,65,70,72,80,120]:
            rows = ['01 USUÁRIOS SSH','02 VENCIDAS','03 ATUALIZAR TODOS OS BINÁRIOS PUBLICADOS',
                    '04 CONEXÕES','05 ENDEREÇO|127.0.0.1:65535','00 VOLTAR']
            for title in ('PAINEL PRINCIPAL','CONEXÕES E PROTOCOLOS','RECURSOS DA VPS'):
                frame = artefatos.frame(title,rows,columns)
                lines = re.sub(r'\x1b\[[0-9;]*m','',frame).splitlines()
                self.assertTrue(lines[0].startswith('┌') and lines[-1].endswith('┘'))
                self.assertEqual({len(x) for x in lines},{min(columns-1,68)})
                self.assertEqual(sum(x.count('00  ') for x in lines),1)
                self.assertIn('VOLTAR',frame)
                self.assertIn('PUBLICADOS',frame)

    def test_menu(self):
        self.install()
        code = (self.base/'menu').read_text().replace('/etc/adm-lite',str(self.base)).replace('(( EUID == 0 ))','true')
        accounts = self.base/'contas.py'
        accounts.write_text(accounts.read_text().replace('/etc/adm-lite',str(self.base)))
        result = subprocess.run(['bash','-c',code],input='1\n4\n13\n0\n2\n0\n5\n39\n0\n0\n0\n',
                                text=True,capture_output=True,timeout=10,check=True)
        self.assertEqual(result.stderr,'')
        self.assertIn('USUÁRIOS SSH',result.stdout)
        self.assertNotIn('BHTTP',result.stdout.split('OPÇÃO')[0].split('USUÁRIOS SSH')[0])
        for label in ('BHTTP','BTUN','HCR','BADVPN','SSH_XHTTP','XRAY','SHADOWSOCKS','HYSTERIA','VALIDAR BINÁRIOS'):
            self.assertIn(label,result.stdout)
        for label in ('ONLINE', 'VENCIDAS', 'DISCO', 'RAM', 'CONEXÕES E PROTOCOLOS',
                      'PROCESSOS POR RAM', 'OPENVPN', 'CONTAS VENCIDAS'):
            self.assertIn(label,result.stdout)
        self.assertNotIn(r'\033',result.stdout)
        self.assertNotIn('VPS • TESTE',result.stdout)

    def test_receipt(self):
        self.install()
        target = self.root/'etc/foreign'
        target.write_text('preservado')
        (self.root/maintain.RECEIPT).write_text('{}')
        with self.assertRaises(ValueError):
            maintain.verify(self.root,True)
        self.assertTrue(target.exists())

    def test_online(self):
        rows = ['1002 sshd sshd: ana@notty', '1002 sshd-session sshd-session: ana@pts/1',
                '0 sshd sshd: ana [priv]', '1002 bash sshd: ana@notty',
                '1011 sshd sshd: ana@pts/0', '1002 sshd sshd: ana2@notty',
                '1011 sshd sshd: bia@pts/1', '1003 sshd sshd: outro@pts/3']
        self.assertEqual(contas.sessions(rows, {'1002':'ana','1011':'bia'}), {'ana':2,'bia':1})

    def test_extend(self):
        self.install()
        user = SimpleNamespace(pw_uid=1005,pw_name='ana',pw_shell='/bin/false',pw_gecos='TurboGH')
        with patch.object(contas,'BASE',self.base/'userDIR'), patch.object(contas.pwd,'getpwnam',return_value=user), patch.object(contas,'run') as run:
            contas.save(user,'2090-01-10')
            contas.manage('10','ana','3')
            run.assert_called_once_with('chage','-E','2090-01-13','ana')
            contas.save(user,'2000-01-01')
            contas.manage('10','ana','5')
            target = str(contas.date.today()+contas.timedelta(days=5))
            self.assertEqual(run.call_args,call('chage','-E',target,'ana'))

    def test_architecture(self):
        for arch, machine in artefatos.MACHINES.items():
            data = bytearray(64)
            data[:6] = b'\x7fELF\x02\x01'
            data[18:20] = machine.to_bytes(2,'little')
            info = dict(name='HCR',arch=arch,source='mock',version='1',license='test',
                        sha256=hashlib.sha256(data).hexdigest())
            artefatos.validate('HCR',arch,data,info)
            with self.assertRaises(ValueError):
                artefatos.validate('HCR',arch,data+b'x',info)
            with self.assertRaises(ValueError):
                artefatos.validate('BHTTP',arch,data,info)
            data[18]=1
            info['sha256']=hashlib.sha256(data).hexdigest()
            with self.assertRaises(ValueError):
                artefatos.validate('HCR',arch,data,info)

    def test_missing_or_unknown_module(self):
        with patch.object(artefatos, 'STORE',self.root):
            with self.assertRaises((OSError, ValueError)):
                artefatos.check('HCR')
            with self.assertRaises(ValueError):
                artefatos.check('DESCONHECIDO')

    def test_source_filter(self):
        src = self.root/'source'
        src.mkdir()
        (src/'go.mod').write_bytes(b'fixture')
        (src/'extra.go').write_text('unused')
        spec = {'files':{'go.mod':hashlib.sha256(b'fixture').hexdigest()}}
        with patch.dict(build_protocol.SOURCES, {'fixture':spec}):
            build_protocol.stage('fixture',src,self.root/'build')
            self.assertFalse((self.root/'build/extra.go').exists())
            (src/'go.mod').write_bytes(b'other')
            with self.assertRaises(ValueError):
                build_protocol.stage('fixture',src,self.root/'build2')

    def test_bad_port_busy(self):
        self.install()
        script = (self.base/'menu-badvpn').read_text()
        script = script.replace('(( EUID == 0 ))','true').replace('/etc/ADMcgh',str(self.root/'etc/ADMcgh'))
        script = script.replace('unit=turbogh-udpgw', '''ss(){ echo busy; }
systemctl(){ touch unexpected; return 1; }
owned_unit(){ :; }
unit=turbogh-udpgw''')
        (self.base/'sim').write_text(script)
        r = subprocess.run(['bash','sim'], cwd=self.base,input='1\n7300\n',text=True,capture_output=True)
        self.assertNotEqual(r.returncode,0)
        self.assertIn('PORTA OCUPADA', r.stderr)
        self.assertFalse((self.base/'unexpected').exists())
        self.assertFalse((self.root/'etc/ADMcgh/udpgw.conf').exists())

    def test_unit_generation(self):
        self.install()
        units = self.root/'units'
        units.mkdir()
        for module, command, name in [
                ('menu-hcr', 'load_config; TRANSPORT_MODE=tls; render_service', 'hcr-server'),
                ('menu-bhttp','load_bhttp_conf; render_bhttp_service','bhttp'),
                ('menu-badvpn','configure 7300','turbogh-udpgw')]:
            body = (self.base/module).read_text()
            end = {'menu-hcr':'\nrequire_root\n','menu-bhttp':'\nmain_menu ',
                   'menu-badvpn':'\nwhile true; do'}[module]
            body = body.split(end)[0].replace('(( EUID == 0 ))','true')
            body = body.replace('/etc/systemd/system',str(units)).replace('/etc/ADMcgh',str(self.root/'etc/ADMcgh'))
            (self.base/'generate').write_text(body+"""
systemctl(){ :; }
approved(){ :; }
free_port(){ :; }
begin_change(){ :; }
healthy(){ :; }
finish_change(){ :; }
"""+command+'\n')
            subprocess.run(['bash','generate'],cwd=self.base,check=True,capture_output=True)
            unit = (units/(name+'.service')).read_text()
            self.assertIn('DynamicUser=yes', unit)
            self.assertIn('ExecStart=/usr/local/lib/turbogh/',unit)
            self.assertNotIn('User=root',unit)
            if name=='turbogh-udpgw':
                self.assertIn('--listen-addr 127.0.0.1:7300',unit)
                self.assertNotIn('0.0.0.0',unit)
            elif name=='hcr-server':
                self.assertIn('LoadCredential=key:',unit)
                self.assertIn('--tls-key ${CREDENTIALS_DIRECTORY}/key',unit)

    def test_incomplete_settings(self):
        self.shell("read_settings <(echo BHTTP_PORT=80) BHTTP_PORT BHTTP_SSH",False)
        self.shell("read_settings <(printf 'BHTTP_PORT=80\\nBHTTP_PORT=81\\n') BHTTP_PORT",False)

    def test_no_remote_code(self):
        for data in self.files.values():
            for item in (b'wget ', b'curl ', b'iptables ', b'crontab -r', b'chmod 777',b'rm -rf /tmp/*'):
                self.assertNotIn(item,data)


if __name__ == '__main__':
    unittest.main()
