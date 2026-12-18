"""Ensaio local de BHTTP. Não usa contas, serviço SSH ou rede externa."""
import hashlib
import os
import socket
import struct
import subprocess
import sys
import time

HOST = '127.0.0.1'


def exact(sock, size):
    result = bytearray()
    while len(result) < size:
        data = sock.recv(size-len(result))
        if not data:
            raise EOFError('CONEXÃO ENCERRADA')
        result.extend(data)
    return bytes(result)


def transform(data, sid, mode, seq, response):
    prefix = sid + struct.pack('!BQB', mode, seq, response)
    stream = b''.join(hashlib.sha256(prefix+i.to_bytes(4,'big')).digest()
                      for i in range((len(data)+31)//32))
    return bytes(a ^ b for a,b in zip(data,stream))


def check(endpoint, target, version, calibration=False):
    sid = os.urandom(16)
    with socket.create_connection(endpoint, timeout=4) as client:
        def exchange(mode, seq, payload=b''):
            client.sendall(struct.pack('!B16sQI', mode,sid,seq,len(payload)) +
                           transform(payload,sid,mode,seq,0))
            status,size = struct.unpack('!BI',exact(client,5))
            assert status == (2 if mode==3 else 0) and size <= 524288
            return exact(client,size)

        if version == 2:
            result = exchange(5,0,struct.pack('!4sBBHI',b'BLN2',2,3,0,1))
            assert transform(result,sid,5,0,1).startswith(b'BOK2')
        else:
            assert exchange(1,0) == b''
        with target.accept()[0] as peer:
            peer.settimeout(4)
            banner = b'SSH-2.0-local\r\n'
            peer.sendall(banner)
            def read(seq):
                body = exchange(3,seq,struct.pack('!IH',16384,1))
                assert int.from_bytes(body[:4],'big') == len(body)-4
                return transform(body[4:],sid,3,seq,1)
            assert read(0) == banner
            assert exchange(4,0) == b''
            if calibration:
                return
            seq = 1
            for index in range(4):
                data = os.urandom(16384)
                receipt = exchange(1,index,data)
                if version == 2:
                    assert receipt == struct.pack('!BQ',1,index)
                assert exact(peer,len(data)) == data
                peer.sendall(data)
                received = bytearray()
                deadline = time.monotonic()+4
                while len(received)<len(data):
                    assert time.monotonic()<deadline
                    received.extend(read(seq))
                    assert exchange(4,seq) == b''
                    seq += 1
                assert received == data
            print('BHTTP',version,'• 64 KiB EM CADA SENTIDO • OK')


def main():
    if not __debug__ or os.getuid()==0:
        sys.exit('USE PYTHON SEM OTIMIZAÇÃO COMO USUÁRIO COMUM')
    with socket.socket() as target:
        target.bind((HOST,0))
        target.listen()
        target.settimeout(4)
        with socket.socket() as tmp:
            tmp.bind((HOST,0))
            endpoint = tmp.getsockname()
        with subprocess.Popen([sys.argv[1],'--listen',f'{HOST}:{endpoint[1]}',
                               '--target',f'{HOST}:{target.getsockname()[1]}']) as server:
            try:
                for _ in range(80):
                    assert server.poll() is None
                    try:
                        socket.create_connection(endpoint,timeout=1).close()
                        break
                    except ConnectionRefusedError:
                        time.sleep(.05)
                check(endpoint,target,1)
                check(endpoint,target,2,True)
                check(endpoint,target,2)
            finally:
                server.kill()


if __name__=='__main__':
    main()
