"""Exercita o BadVPN publicado na opção 05→22, sem rede externa."""
import os
from pathlib import Path
import re
import socket
import struct
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]


def socket4(kind):
    s = socket.socket(socket.AF_INET, kind)
    s.bind(('127.0.0.1', 0))
    s.settimeout(3)
    return s

def readexact(s, n):
    data = bytearray()
    while len(data) < n:
        block = s.recv(n-len(data))
        if not block:
            raise EOFError('UDPGW closed before reply')
        data.extend(block)
    return bytes(data)

def smoke(binary):
    unit = (ROOT / 'core' / 'menu-badvpn').read_text(encoding='utf-8')
    pattern = r'^ExecStart=/usr/local/lib/turbogh/badvpn-udpgw (--listen-addr) (127\.0\.0\.1):\$port$'
    match = re.search(pattern, unit, re.MULTILINE)
    assert match, 'a unidade não define o endereço local esperado'
    with socket4(socket.SOCK_STREAM) as reservation:
        addr = reservation.getsockname()
    with socket4(socket.SOCK_DGRAM) as udp, tempfile.TemporaryFile() as out:
        p = subprocess.Popen([binary, match[1], f'{match[2]}:{addr[1]}'], stdout=out, stderr=out)
        try:
            for i in range(30):
                if p.poll() is not None:
                    raise RuntimeError(f'exited: {p.returncode}')
                try:
                    client = socket.create_connection(addr, 1)
                    break
                except ConnectionRefusedError:
                    time.sleep(.05)
            else:
                raise TimeoutError('UDPGW listener did not become ready')
            with client:
                client.settimeout(3)
                dest = udp.getsockname()
                for conid, payload in [(257, os.urandom(32)), (258, os.urandom(1200))]:
                    header = struct.pack('<BH', 0, conid) + socket.inet_aton(dest[0]) + struct.pack('!H', dest[1])
                    request = header + payload
                    client.sendall(struct.pack('<H', len(request))+request)
                    got, sender = udp.recvfrom(2048)
                    assert got == payload, 'UDP uplink differs'
                    udp.sendto(got[::-1], sender)
                    n, = struct.unpack('<H', readexact(client, 2))
                    assert n == len(request), 'framed reply length differs'
                    reply = readexact(client, n)
                    assert reply[1:9] == header[1:9] and reply[9:] == payload[::-1], 'UDP downlink differs'
            print(f'{binary}: 32 B and 1200 B UDP round trips via localhost', flush=True)
        except BaseException:
            out.seek(0)
            print(out.read().decode(errors='replace'), file=sys.stderr)
            raise
        finally:
            if p.poll() is None:
                p.terminate()
                try:
                    p.wait(timeout=2)
                except subprocess.TimeoutExpired:
                    p.kill()
                    p.wait()
if __name__ == '__main__':
    if not __debug__ or os.geteuid() == 0 or len(sys.argv) != 2:
        sys.exit('informe o executável e rode sem otimização e sem privilégios')
    smoke(sys.argv[1])

