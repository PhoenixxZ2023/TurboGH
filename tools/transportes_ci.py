"""Exercita os comandos renderizados nos menus 05→05 e 05→17 em loopback."""
import argparse
from contextlib import contextmanager
import hashlib
import lzma
import os
from pathlib import Path
import shlex
import socket
import ssl
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'core'))
import modulos
from stage_modules import DIGESTS

HOST = '127.0.0.1'


def exact(sock, size):
    data = bytearray()
    while len(data) < size:
        chunk = sock.recv(size - len(data))
        if not chunk:
            raise EOFError('conexão encerrada')
        data.extend(chunk)
    return bytes(data)


@contextmanager
def transport(kind, target, binary=None):
    with socket.socket() as reserved:
        reserved.bind((HOST, 0))
        listen = reserved.getsockname()[1]
    unit = modulos.render(kind, HOST, listen, target)
    assert 'DynamicUser=yes\n' in unit and 'NoNewPrivileges=yes\n' in unit
    cmd = shlex.split(next(line[10:] for line in unit.splitlines()
                           if line.startswith('ExecStart=')))
    if binary is not None:
        assert cmd[0] == '/usr/local/lib/turbogh/BHTTP'
        cmd[0] = str(binary)
        prefix = '${CREDENTIALS_DIRECTORY}/'
        cmd = [str(modulos.CONFIG / ('xhttp.crt' if arg == prefix + 'cert' else 'xhttp.key'))
               if arg.startswith(prefix) else arg for arg in cmd]
    with subprocess.Popen(cmd) as proc:
        try:
            for _ in range(100):
                assert proc.poll() is None, f'{kind} encerrou na inicialização'
                try:
                    socket.create_connection((HOST, listen), timeout=1).close()
                    break
                except ConnectionRefusedError:
                    time.sleep(.05)
            else:
                raise TimeoutError(kind)
            yield listen
        finally:
            proc.terminate()
            try:
                proc.wait(timeout=3)
            except subprocess.TimeoutExpired:
                proc.kill()


def xhttp(arch, tmp):
    binary = tmp / 'BHTTP'
    data = lzma.decompress((ROOT / 'prebuilt' / arch / 'BHTTP.xz').read_bytes())
    assert hashlib.sha256(data).hexdigest() == DIGESTS[arch]['BHTTP']
    binary.write_bytes(data)
    binary.chmod(0o700)
    modulos.CONFIG = tmp
    modulos.local_tls()
    with socket.socket() as target:
        target.bind((HOST, 0))
        target.listen()
        with transport('xhttp', target.getsockname()[1], binary) as listen:
            trusted = ssl.create_default_context(cafile=str(tmp / 'xhttp.crt'))
            trusted.minimum_version = ssl.TLSVersion.TLSv1_3
            trusted.set_alpn_protocols(['h2'])
            with socket.create_connection((HOST, listen), timeout=4) as conn:
                with trusted.wrap_socket(conn, server_hostname=HOST) as tls:
                    assert tls.version() == 'TLSv1.3'
                    assert tls.selected_alpn_protocol() == 'h2'
                    tls.sendall(b'PRI * HTTP/2.0\r\n\r\nSM\r\n\r\n' + b'\0\0\0\4\0\0\0\0\0')
                    header = exact(tls, 9)
                    assert header[3:] == b'\4\0\0\0\0\0', header
                    assert int.from_bytes(header[:3], 'big') % 6 == 0
                    exact(tls, int.from_bytes(header[:3], 'big'))
            with socket.create_connection((HOST, listen), timeout=4) as conn:
                try:
                    trusted.wrap_socket(conn, server_hostname='invalid.example').close()
                except ssl.SSLCertVerificationError:
                    pass
                else:
                    raise AssertionError('nome fora do certificado foi aceito')
    print('SSH_XHTTP • TLS 1.3, certificado, ALPN h2 e SETTINGS verificados')


def websocket():
    import websocket
    with socket.socket() as target:
        target.bind((HOST, 0))
        target.listen()
        target.settimeout(4)
        with transport('websocket', target.getsockname()[1]) as listen:
            ws = websocket.create_connection(f'ws://{HOST}:{listen}/', timeout=4,
                                             http_no_proxy=[HOST])
            try:
                with target.accept()[0] as peer:
                    peer.settimeout(4)
                    banner = b'SSH-2.0-ensaio-turbogh\r\n'
                    peer.sendall(banner)
                    received = bytearray()
                    while len(received) < len(banner):
                        frame = ws.recv()
                        assert isinstance(frame, bytes) and frame
                        received.extend(frame)
                    assert received == banner
                    for _ in range(4):
                        outgoing = os.urandom(16384)
                        ws.send_binary(outgoing)
                        assert exact(peer, len(outgoing)) == outgoing
                        incoming = os.urandom(16384)
                        peer.sendall(incoming)
                        received.clear()
                        while len(received) < len(incoming):
                            frame = ws.recv()
                            assert isinstance(frame, bytes) and frame
                            received.extend(frame)
                        assert received == incoming
            finally:
                ws.close(timeout=1)
    print('WebSocket • upgrade, banner e 64 KiB em cada sentido verificados')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('arch', choices=('amd64', 'arm64'))
    parser.add_argument('--somente-xhttp', action='store_true')
    args = parser.parse_args()
    if not __debug__ or os.geteuid() == 0:
        sys.exit('use Python sem otimização e usuário sem privilégios')
    with tempfile.TemporaryDirectory(prefix='turbogh-transportes-') as tmp:
        xhttp(args.arch, Path(tmp))
    if not args.somente_xhttp:
        websocket()
