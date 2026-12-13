#!/bin/bash
# Diagnóstico somente leitura. Não interfere em processos, cron ou rede.
printf '\033[1mMEMÓRIA DA VPS\033[0m\n'
free -h
