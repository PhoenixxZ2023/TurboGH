"""Exercícios offline do publicador e do atualizador em árvore descartável."""
import hashlib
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
        for obj,key,value in [(up,'ROOT',self.root),(up,'ARCH','x86_64'),(up,'STATE',self.state),
                (up,'download',self.fetch),(up.art,'STORE',self.store),
                (up.art,'trusted',lambda p:None),(up.art,'signature',self.verify)]:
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
        publish.package(self.tmp/'inputs',self.assets,'turbogh-12',self.modules,self.sign)

    @staticmethod
    def sign(doc,sig):
        sig.write_bytes(hashlib.sha512(doc.read_bytes()).digest())

    @staticmethod
    def verify(key,sig,doc):
        if sig.read_bytes()!=hashlib.sha512(doc.read_bytes()).digest():
            raise ValueError('ASSINATURA INVÁLIDA')

    def fetch(self,url,limit):
        return (self.assets/url.rsplit('/',1)[1]).read_bytes()

    def install(self,choice='2'):
        tag,files=up.prepare(choice)
        up.apply(files,tag)

    def test_all_and_restore(self):
        self.install()
        for name in self.modules:
            self.assertEqual((self.store/name).stat().st_mode&0o777,0o755)
        up.restore(self.state/'last',True)
        self.assertFalse(any(self.store.iterdir()))

    def test_selector(self):
        self.install('3')
        self.assertTrue((self.store/'HCR').exists())
        self.assertFalse((self.store/'BHTTP').exists())
        with self.assertRaises(ValueError):
            self.install('5')

    def test_arm64(self):
        with patch.object(up,'ARCH','aarch64'):
            tag,files=up.prepare('4')
        self.assertEqual(files[up.STORE+'BHTTP'][18:20],b'\xb7\x00')

    def test_wrong_arch(self):
        with patch.object(up,'ARCH','other'), self.assertRaises(ValueError):
            self.install()

    def test_modified_signature(self):
        (self.assets/'manifest.sig').write_bytes(b'bad')
        with self.assertRaises(ValueError):
            self.install()
        self.assertFalse(any(self.store.iterdir()))

    def test_second_file_corrupt(self):
        (self.assets/'BHTTP-amd64').write_bytes(b'changed')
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
        changes={name:data,name+'.json':raw,name+'.json.sig':hashlib.sha512(raw).digest()}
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
