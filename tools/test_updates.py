"""Exercícios offline do publicador e do atualizador em árvore descartável."""
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

import deploy
import publish
sys.path.insert(0,str(deploy.ROOT/'core'))
import atualizar as up


class Updates(unittest.TestCase):
    def setUp(self):
        tmp=tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tmp=Path(tmp.name)
        self.root=self.tmp/'root'
        for p in ['etc','usr/bin','usr/local/lib']:
            (self.root/p).mkdir(parents=True)
        deploy.deploy(self.root,deploy.payload())
        self.state=self.root/'etc/adm-lite/updates'
        self.state.mkdir()
        self.store=self.root/up.STORE
        self.store.mkdir(mode=0o755)
        self.store.chmod(0o755)
        self.assets=self.tmp/'release'
        self.modules=['HCR','BHTTP']
        self.build()
        for obj,key,value in [(up,'ROOT',self.root),(up,'STATE',self.state),
                (up,'download',self.fetch),(up.art,'STORE',self.store),
                (up.art,'trusted',lambda p:None)]:
            mock=patch.object(obj,key,value)
            mock.start()
            self.addCleanup(mock.stop)

    def build(self):
        for arch,short in [('x86_64','amd64'),('aarch64','arm64')]:
            folder=self.tmp/'inputs'/short
            folder.mkdir(parents=True)
            for name in self.modules:
                data=bytearray(80)
                data[:6]=b'\x7fELF\x02\x01'
                data[18:20]=up.art.MACHINES[arch].to_bytes(2,'little')
                data.extend(name.encode())
                (folder/name).write_bytes(data)
                publish.dump(folder/(name+'.json'),dict(name=name,arch=arch,sha256=up.sha(data),
                             license='fixture',source='fixture',version='fixture'))
        publish.package(self.tmp/'inputs',self.assets,'turbogh-12',self.modules)

    def fetch(self,url,limit):
        return (self.assets/url.rsplit('/',1)[1]).read_bytes()

    def install(self,choice='2'):
        tag,files=up.prepare(choice)
        up.apply(files,tag)

    def test_arch_extra(self):
        self.assets=self.tmp/'subset'
        publish.package(self.tmp/'inputs',self.assets,'turbogh-13',['HCR'],{'amd64':['BHTTP']})
        for arch in ['x86_64','aarch64']:
            with patch.object(up,'ARCH',arch):
                tag,files=up.prepare('2')
                self.assertEqual(up.STORE+'BHTTP' in files,arch=='x86_64')

    def test_all_and_restore(self):
        self.install()
        for name in self.modules:
            self.assertEqual((self.store/name).stat().st_mode&0o777,0o755)
        up.restore(self.state/'last',True)
        self.assertFalse(any(self.store.iterdir()))

    def test_confirmacao_curta(self):
        for answer in ('','s','S','sim','ATUALIZAR','N','n','qualquer'):
            with self.subTest(answer=answer), patch.object(up,'require_root'), \
                    patch('builtins.input',return_value=answer), patch.object(up,'apply') as apply:
                up.main('2')
                self.assertEqual(apply.called,answer not in ('N','n','qualquer'))

    def test_eof_nao_atualiza(self):
        with patch.object(up,'require_root'), patch('builtins.input',side_effect=EOFError), \
                patch.object(up,'apply') as apply, self.assertRaises(EOFError):
            up.main('2')
        apply.assert_not_called()

    def test_restauracao_exige_sim(self):
        (self.state/'last').mkdir()
        for answer in ('','n','N','S','s','sim'):
            with patch.object(up,'require_root'), patch('builtins.input',return_value=answer), \
                    patch.object(up,'restore') as restore:
                up.main('8')
                self.assertEqual(restore.called,answer.lower() in ('s','sim'))

    def test_panel_upgrade(self):
        files = deploy.payload()
        original = files['etc/adm-lite/contas.py']
        files['etc/adm-lite/contas.py'] += b'\n# revision\n'
        receipt = json.loads(files[up.maintain.RECEIPT])
        receipt['etc/adm-lite/contas.py'] = up.sha(files['etc/adm-lite/contas.py'])
        files[up.maintain.RECEIPT] = json.dumps(receipt).encode()
        user = self.root/'etc/adm-lite/userDIR/ana'
        user.write_text('preservado')
        self.state.chmod(0o700)
        (self.state/'sequence').write_text('2')
        old = json.loads((self.root/up.maintain.RECEIPT).read_bytes())
        old['etc/adm-lite/menu'] = '23e5b35dee2e3833094b7affcc427b60637f97a9e00a1317af9e4bde8cae45a6'
        with patch.object(up, 'require_root'), patch.object(up.os,'umask'), \
                patch.object(up,'local_app',side_effect=[old, receipt]):
            up.main('panel', files)
        self.assertEqual((self.state/'sequence').read_text(), '2')
        self.assertEqual(user.read_text(), 'preservado')
        self.assertEqual((self.root/'etc/adm-lite/contas.py').read_bytes(), original+b'\n# revision\n')
        up.restore(self.state/'last', True)
        self.assertEqual((self.root/'etc/adm-lite/contas.py').read_bytes(), original)
        self.assertEqual(user.read_text(), 'preservado')

    def test_block_reduced_release(self):
        with patch.object(up, 'REDUCED_MENU', up.sha((self.root/'etc/adm-lite/menu').read_bytes())):
            with self.assertRaisesRegex(ValueError, 'MENU REDUZIDO'):
                up.prepare('1')

    def test_selector(self):
        self.install('3')
        self.assertTrue((self.store/'HCR').exists())
        self.assertFalse((self.store/'BHTTP').exists())
        with self.assertRaises(ValueError):
            self.install('5')

    def test_both_architectures(self):
        for arch, machine in up.art.MACHINES.items():
            with self.subTest(arch=arch), patch.object(up,'ARCH',arch):
                tag,files=up.prepare('4')
                self.assertEqual(files[up.STORE+'BHTTP'][18:20],machine.to_bytes(2,'little'))

    def test_wrong_arch(self):
        with patch.object(up,'ARCH','other'), self.assertRaises(ValueError):
            self.install()

    def test_invalid_checksum(self):
        (self.assets/'manifest.sha256').write_bytes(b'bad')
        with self.assertRaises(ValueError):
            self.install()
        self.assertFalse(any(self.store.iterdir()))

    def test_changed_files(self):
        for name, choice in [('manifest.json','2'), ('HCR-'+up.SUFFIX[up.ARCH]+'.json','3'), ('script.json','1')]:
            with self.subTest(name=name):
                path=self.assets/name
                original=path.read_bytes()
                path.write_bytes(original+b' ')
                with self.assertRaisesRegex(ValueError, 'SHA-256 DIVERGENTE'):
                    self.install(choice)
                path.write_bytes(original)
                self.assertFalse(any(self.store.iterdir()))
                self.assertFalse((self.state/'last').exists())

    def test_missing_checksum(self):
        (self.assets/'manifest.sha256').unlink()
        with self.assertRaises(FileNotFoundError):
            self.install()
        self.assertFalse(any(self.store.iterdir()))

    def test_local_integrity(self):
        self.install()
        self.assertFalse(list(self.assets.glob('*.sig')))
        binary=self.store/'HCR'
        binary.write_bytes(binary.read_bytes()+b'changed')
        with self.assertRaisesRegex(ValueError, 'DIVERGENTES'):
            up.art.check('HCR')

    def test_second_file_corrupt(self):
        (self.assets/('BHTTP-'+up.SUFFIX[up.ARCH])).write_bytes(b'changed')
        with self.assertRaises(ValueError):
            self.install()
        self.assertFalse(any(self.store.iterdir()))

    def test_no_downgrade(self):
        (self.state/'sequence').write_text('13')
        with self.assertRaises(ValueError):
            self.install()

    def test_legacy_upgrade(self):
        receipt=self.root/up.maintain.RECEIPT
        entries=json.loads(receipt.read_text())
        for name in up.APP-up.OLD:
            (self.root/name).unlink()
            entries.pop(name)
        receipt.write_text(json.dumps(entries))
        data=self.root/'etc/adm-lite/userDIR/ana'
        data.write_text('preservado')
        self.install('1')
        self.assertEqual(set(up.local_app()),up.APP)
        up.restore(self.state/'last',True)
        self.assertEqual(set(up.local_app()),up.OLD)
        self.assertEqual(data.read_text(),'preservado')

    def test_preserve_local_changes(self):
        (self.root/'etc/adm-lite/menu').write_text('local')
        with self.assertRaises(ValueError):
            self.install('1')

    def test_wrong_path(self):
        doc=json.loads((self.assets/'script.json').read_text())
        doc['../fora']='YQ=='
        with self.assertRaises(ValueError):
            up.script(json.dumps(doc))

    def test_restart_failure(self):
        self.install()
        name=up.STORE+'HCR'
        old=(self.root/name).read_bytes()
        data=old+b'new'
        meta=json.loads((self.store/'HCR.json').read_text())
        meta['sha256']=up.sha(data)
        raw=json.dumps(meta).encode()
        changes={name:data,name+'.json':raw}
        with patch.object(up,'running',return_value=['HCR']), patch.object(up,'restart',side_effect=[ValueError('stop'),None]) as restart:
            with self.assertRaises(ValueError):
                up.apply(changes,'turbogh-13')
            self.assertEqual(restart.call_count,2)
        self.assertEqual((self.root/name).read_bytes(),old)
        up.art.check('HCR')
        self.assertFalse((self.state/'pending').exists())

    def test_recovery(self):
        self.install()
        (self.state/'last').rename(self.state/'pending')
        up.restore(self.state/'pending')
        self.assertFalse(any(self.store.iterdir()))

    def test_restore_modified(self):
        self.install()
        (self.store/'BHTTP').write_bytes(b'local')
        with self.assertRaises(ValueError):
            up.restore(self.state/'last',True)
        self.assertTrue((self.store/'HCR').exists())

    def test_same_version_preserves_last(self):
        self.install()
        record=(self.state/'last/journal').read_bytes()
        self.install()
        self.assertEqual(record,(self.state/'last/journal').read_bytes())


if __name__=='__main__':
    unittest.main()
