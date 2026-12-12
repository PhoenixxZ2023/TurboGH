#!/usr/bin/env python3
import os
import sys
import time
import subprocess
from platform import system

# ================= Dependencias =================
USE_RICH = False
USE_REQUESTS = False

try:
    import requests
    USE_REQUESTS = True
except ImportERRO:
    import urllib.request as urllib

try:
    from rich.console import Console
    from rich.table import Table
    from rich.prompt import Prompt
    USE_RICH = True
    console = Console()
except ImportERRO:
    # Colores básicos con ANSI
    class FakeConsole:
        def print(self, text, style=None):
            print(text)
        def rule(self, text=""):
            print("="*40, text, "="*40)
    console = FakeConsole()

# ================= Utilidades =================
def clear():
    if system() == 'Linux':
        os.system("clear")
    elif system() == 'Windows':
        os.system("cls")
        os.system("color a")

def slowprint(s, delay=0.03):
    for c in s + '\n':
        sys.stdout.write(c)
        sys.stdout.flush()
        time.sleep(delay)

# ================= Banner =================
banner = """
\033[96m
████████╗ ██████╗  ██████╗ ██╗     ███╗   ███╗ █████╗ ███████╗████████╗███████╗██████╗ 
╚══██╔══╝██╔═══██╗██╔═══██╗██║     ████╗ ████║██╔══██╗██╔════╝╚══██╔══╝██╔════╝██╔══██╗
   ██║   ██║   ██║██║   ██║██║     ██╔████╔██║███████║███████╗   ██║   █████╗  ██████╔╝
   ██║   ██║   ██║██║   ██║██║     ██║╚██╔╝██║██╔══██║╚════██║   ██║   ██╔══╝  ██╔═══╝ 
   ██║   ╚██████╔╝╚██████╔╝███████╗██║ ╚═╝ ██║██║  ██║███████║   ██║   ███████╗██║     
   ╚═╝    ╚═════╝  ╚═════╝ ╚══════╝╚═╝     ╚═╝╚═╝  ╚═╝╚══════╝   ╚═╝   ╚══════╝╚═╝     
\033[0m
=============== TOOLMASTER ===============
============== POR @CHUMOGH | https://github.com/PhoenixxZ2023/TurboGH ==============
"""

# ================= Opciones =================
tools = {
    "1": ("CONSULTA DNS", "dnslookup"),
    "2": ("CONSULTA WHOIS", "whois"),
    "3": ("CONSULTA REVERSA DE IP", "reverseiplookup"),
    "4": ("LOCALIZAÇÃO DO IP", "geoip"),
    "5": ("SUB-REDE", "subnetcalc"),
    "6": ("VERIFICAÇÃO DE PORTAS", "nmap"),
    "7": ("EXTRAIR LINKS", "pagelinks"),
    "8": ("TRANSFERÊNCIA DE ZONA", "zonetransfer"),
    "9": ("CABEÇALHOS HTTP", "httpheaders"),
    "10": ("BUSCAR HOST", "hostsearch"),
    "11": ("INFORMAÇÕES", None),
    "0": ("SAIR", None),
}

API_URL = "http://api.hackertarget.com/"

# ================= Menú =================
def menu():
    if USE_RICH:
        table = Table(title="MENU DE OPÇÕES", show_header=True, header_style="bold cyan")
        table.add_column("Nº", justify="center", style="bold yellow")
        table.add_column("FERRAMENTA", justify="left", style="bold green")
        for k, v in tools.items():
            table.add_row(k, v[0])
        console.print(table)
    else:
        print("\n\033[1m===== MENU DE OPÇÕES =====\033[0m")
        for k, v in tools.items():
            print(f"\033[1m {k}) {v[0]}\033[0m")

# ================= API Query =================
def consulta_api(endpoint, target):
    url = f"{API_URL}{endpoint}/?q={target}"
    #console.print(f"\n[Consulta a]: {url}\n")

    try:
        if USE_REQUESTS:
            r = requests.get(url, timeout=10)
            if r.status_code == 200:
                console.rule(" RESULTADO ")
                console.print(r.text)
                console.rule(" FIM DO RESULTADO ")
            else:
                console.print(f"[ERROR {r.status_code}] NÃO FOI POSSÍVEL CONCLUIR A CONSULTA")
        else:
            with urllib.urlopen(url) as response:
                data = response.read().decode()
                console.rule(" RESULTADO ")
                console.print(data)
                console.rule(" FIM DO RESULTADO ")
    except Exception as e:
        console.print(f"[x] ERRO: {e}")

# ================= Lógica principal =================
def main():
    clear()
    console.print(banner)
    while True:
        menu()
        if USE_RICH:
            choice = Prompt.ask("[bold cyan]ESCOLHA UMA OPÇÃO[/bold cyan]", choices=list(tools.keys()))
        else:
            choice = input("ESCOLHA UMA OPÇÃO: ").strip()
            if choice not in tools:
                print("OPÇÃO INVÁLIDA")
                continue

        if choice == "0":
            console.print("SAINDO... ATÉ LOGO!")
            sys.exit(0)
        elif choice == "11":
            slowprint("TOOLMASTER POR @CHUMOGH", 0.05)
            slowprint("PROJETO: https://github.com/PhoenixxZ2023/TurboGH", 0.05)
        else:
            target = input(f"DIGITE O DOMÍNIO/IP PARA {tools[choice][0]}: ").strip()
            consulta_api(tools[choice][1], target)
        print("\n------------------------------------------\n")

if __name__ == "__main__":
    main()
