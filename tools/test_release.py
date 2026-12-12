"""Testes isolados. Nunca usam contas, serviços ou binários reais."""
import json
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import unittest
from unittest.mock import patch, call

import deploy
from deploy import ROOT
sys.path.insert(0, str(ROOT/'core'))
import contas
import maintain


class Release(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        (self.root/'etc').mkdir()
        (self.root/'usr/bin').mkdir(parents=True)
        self.files = deploy.payload()
        self.base = self.root/'etc/adm-lite'

    def install(self):
        deploy.deploy(self.root, self.files)

    def shell(self, code, ok=True):
        r = subprocess.run(['bash', '-c', 'source core/service-guard.sh\n'+code], cwd=ROOT,
                           capture_output=True, text=True, timeout=8)
        self.assertEqual(r.returncode == 0, ok, r.stderr)
        return r.stdout

    def test_cancel(self):
        r = subprocess.run(['bash','install.sh'],cwd=ROOT,input=b'\n',capture_output=True)
        self.assertIn(b'CANCELADA', r.stderr+r.stdout)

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

    def test_accounts(self):
        self.install()
        user = SimpleNamespace(pw_uid=1042,pw_name='ana',pw_shell='/bin/false',pw_gecos='TurboGH')
        with patch.object(contas,'BASE',self.base/'userDIR'), patch.object(contas.pwd,'getpwnam',return_value=user), patch.object(contas,'run') as run:
            contas.manage('1','ana','15')
            other = contas.BASE/'bia'
            other.write_text('dados')
            record = contas.BASE/'ana'
            before = record.read_text()
            contas.manage('3','ana')
            self.assertEqual(run.call_args,call('passwd','ana'))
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

    def test_arm(self):
        self.shell('uname(){ echo aarch64; }; approved HCR',False)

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

    def test_menu(self):
        self.install()
        code = (self.base/'menu').read_text().replace('/etc/adm-lite',str(self.base)).replace('(( EUID == 0 ))','true')
        result = subprocess.run(['bash','-c',code],input='1\n4\n0\n5\n0\n0\n',
                                text=True,capture_output=True,timeout=3,check=True)
        self.assertIn('USUÁRIOS SSH',result.stdout)
        self.assertIn('BHTTP E BTUN',result.stdout)

    def test_receipt(self):
        self.install()
        target = self.root/'etc/foreign'
        target.write_text('preservado')
        (self.root/maintain.RECEIPT).write_text('{}')
        with self.assertRaises(ValueError):
            maintain.verify(self.root,True)
        self.assertTrue(target.exists())

    def test_no_remote_code(self):
        for data in self.files.values():
            for item in (b'wget ', b'curl ', b'iptables ', b'crontab -r', b'chmod 777',b'rm -rf /tmp/*'):
                self.assertNotIn(item,data)


if __name__ == '__main__':
    unittest.main()
