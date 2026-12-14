# TURBOGH • GERENCIADOR DE VPS

**[PHOENIXXZ2023 / TURBOGH](https://github.com/PhoenixxZ2023/TurboGH) • PORTUGUÊS DO BRASIL**

> **RECUPERAÇÃO PARCIAL DO PAINEL ORIGINAL. NÃO ATUALIZE UMA VPS EM PRODUÇÃO.**

![Exemplo do painel principal com dados ilustrativos](docs/painel.svg)

**[VER O MENU DE PROTOCOLOS](docs/protocolos.svg)**

## INSTALAÇÃO COM WGET OU CURL • UBUNTU 22.04

**EM UMA VPS NOVA DE TESTE, ENTRE COMO ROOT E ESCOLHA UM COMANDO. USE UMA PASTA DE CONFIANÇA SEM OUTRO `install.sh`, POIS O DOWNLOAD SUBSTITUI ESSE ARQUIVO.**

### WGET

```bash
wget -O install.sh https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/install.sh && bash install.sh
```

### CURL

```bash
curl -fsSL https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/install.sh -o install.sh && bash install.sh
```

**O INSTALADOR BAIXA OS ARQUIVOS DO MENU, CONFERE O SHA-256 E INSTALA SEM PEDIR CONFIRMAÇÃO. PARA APENAS VERIFICAR, TROQUE O ÚLTIMO COMANDO POR `bash install.sh --check`.**

**APÓS A INSTALAÇÃO, DIGITE `menu` PARA ABRIR O PAINEL. A INSTALAÇÃO INICIAL MANTÉM OS SERVIÇOS OPCIONAIS DESATIVADOS.**

**PARA BAIXAR O BADVPN, USE A OPÇÃO 06 DO MENU E DEPOIS 06 NO SUBMENU. CONFIRME COM ENTER OU S. A OPÇÃO 07 DO SUBMENU CONFERE A INTEGRIDADE. CONSULTE AS [VERSÕES PUBLICADAS](https://github.com/PhoenixxZ2023/TurboGH/releases).**

**TELAS E CONFIRMAÇÕES** • O painel e os submenus usam molduras que se ajustam à largura do terminal. A lista de protocolos usa duas colunas quando há espaço. Cada ação abre uma tela na mesma sessão SSH. Em **[S/n]**, Enter aceita. Em **[s/N]**, Enter cancela. Para excluir ou restaurar, escolha **S**.

**SENHA SSH VISÍVEL** • Na criação e na troca, digite uma vez e pressione Enter. Evite compartilhar ou gravar a tela. O cadastro do painel não salva a senha.

## ATUALIZAR O PAINEL SEM REINSTALAR

**SAIA DO MENU. EM UMA PASTA VAZIA E DE CONFIANÇA, EXECUTE COMO ROOT.**

```bash
wget -O painel.sh https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/install.sh && bash painel.sh --upgrade && menu
```

**APÓS ATUALIZAR** • Se já usava SSH_XHTTP, HCR com TLS, Proxy Python, SlowDNS ou Telegram, abra **05 → 39 → 40**. A opção identifica os caminhos antigos de credenciais do systemd. Confira a lista e digite **S** para aplicar a correção. O gestor recarrega as unidades e não reinicia seus serviços. Reinicie cada serviço corrigido quando puder interromper as conexões.

**USE EM INSTALAÇÕES COM MANIFESTO VÁLIDO E VERSÃO RECONHECIDA, INCLUSIVE O PAINEL COM MOLDURAS.** A troca preserva os cadastros e substitui o último backup do atualizador. Para desfazer, acesse **06 → 08** antes de fazer outra atualização. Arquivos alterados localmente bloqueiam a troca.

## VERIFICAÇÃO LOCAL COM GIT

**USE UMA CÓPIA COMPLETA DE UMA REVISÃO CONFERIDA. VERIFIQUE O IDENTIFICADOR DO COMMIT NO GITHUB ANTES DE EXECUTAR QUALQUER ARQUIVO.**

```bash
git clone --branch main https://github.com/PhoenixxZ2023/TurboGH.git
cd TurboGH
git rev-parse HEAD
python3 tools/verify_all.py
python3 tools/test_release.py
python3 tools/test_updates.py
```

**A VERIFICAÇÃO REQUER BASH, PYTHON 3.9 OU SUPERIOR E JQ PARA O TESTE DE JSON. O MANIFESTO LOCAL DETECTA DIVERGÊNCIAS DE CONTEÚDO. A AUTENTICIDADE DA REVISÃO DEPENDE DA ORIGEM DO CÓDIGO.**

## INSTALAÇÃO LOCAL DE TESTE

**EM DEBIAN OU UBUNTU COM** `/bin` **UNIFICADO A** `/usr/bin`**, USE UMA CÓPIA SOB CONTROLE DO ADMINISTRADOR.**

```bash
bash install.sh --check
sudo bash install.sh
```

**USE `--check` PARA APENAS VERIFICAR. SEM ARGUMENTOS, A INSTALAÇÃO É AUTOMÁTICA. O INSTALADOR RECUSA DIRETÓRIOS E COMANDOS EXISTENTES. ELE NÃO MIGRA DADOS.**

## MENU

**ABRA COMO ROOT COM** `menu`**,** `adm` **OU** `cgh`**.**

| OPÇÃO | FUNÇÃO |
| --- | --- |
| **01** | **CONTAS SSH, DIAS ADICIONAIS, VALIDADE E EXPORTAÇÃO DE METADADOS** |
| **02** | **MEMÓRIA, SWAP, PROCESSOS, DISCO, TRÁFEGO E CACHE DO APT** |
| **03** | **CONTADOR DE USUÁRIOS ONLINE** |
| **04** | **ESTADO, LOGS E INICIALIZAÇÃO DE SERVIÇOS** |
| **05** | **CONEXÕES E PROTOCOLOS** |
| **06** | **ATUALIZAR, VERIFICAR, RESTAURAR OU REMOVER** |

**ATUALIZAÇÃO DO PAINEL** • Use o comando com `--upgrade` acima. A opção **06 → 01** consulta as publicações e recusa pacotes anteriores à unificação das conexões. A opção **06 → 02** atualiza os binários. Pare SSH_XHTTP antes de substituir BHTTP e pare BTUN antes de atualizar o respectivo binário. Cada atualização substitui o último backup.

| ACESSO | MÓDULO |
| --- | --- |
| **01 → 11** | **TELEGRAM** • Bot exclusivo, sem webhook. Somente o administrador pode consultar `/status` no privado. |
| **05 → 05** | **SSH_XHTTP** • TLS local em 127.0.0.1, porta padrão 8443. Usa o executável BHTTP sem abrir a porta do BHTTP. |
| **05 → 07** | **PROXY PYTHON** • TCP para SSH local, porta padrão 8081. |
| **05 → 09** | **XRAY** • Controla `xray.service` já instalado. Opções 07 e 08 mostram portas e logs. |
| **05 → 10** | **SHADOWSOCKS** • Pacote `shadowsocks-libev` do APT. |
| **05 → 11** | **HYSTERIA UDP** • Controla `hysteria-server.service` já instalado. Opções 07 e 08 mostram portas e logs. |
| **05 → 13** | **BTUN** • Serviço local AMD64. Use 07 para o teste isolado e 11 para preparar a TUN até a próxima reinicialização. Veja [PAM dedicado ao BTUN](#pam-dedicado-ao-btun). |
| **05 → 14** | **SLOWDNS** • UDP 5300. Gera chaves na VPS. A opção 07 mostra a chave pública. |
| **05 → 17** | **WEBSOCKET** • Websockify para SSH local, porta padrão 8080. |
| **05 → 22** | **BADVPN** • UDPGW local. |
| **05 → 36 / 37** | **BHTTP / HCR** • AMD64 e ARM64. |
| **05 → 39** | **FERRAMENTAS E DIAGNÓSTICOS** • Portas, DNS, firewall, certificado, integridade e manutenção. |

O Proxy Python, o WebSocket e o SlowDNS escutam em 127.0.0.1 por padrão. O acesso externo depende da interface e das regras de rede escolhidas pelo administrador. O SlowDNS também exige delegação NS e entrega de consultas DNS à porta configurada. O instalador preserva SSH, firewall e DNS do sistema. Remova os serviços que dependem do painel antes de desinstalá-lo.

A opção 05 permite consultar serviços e instalar pacotes disponíveis no APT, incluindo OpenVPN, Stunnel, Squid, SSLH, Dante, V2Ray, Nginx, Dropbear e Fail2ban. A instalação depende dos repositórios do sistema. Cada pacote pode exigir configuração própria e iniciar serviços. Confira as portas antes de confirmar. A instalação de pacotes pelo APT fica fora da restauração do menu.

**[CONFIGURAR ATUALIZAÇÕES COM SHA-256 E GITHUB RELEASES](docs/atualizacoes.md)**

**[TESTES AUTOMATIZADOS EM AMD64 E ARM64](https://github.com/PhoenixxZ2023/TurboGH/actions/runs/49239236504)**

**[COMPILAÇÃO E TESTES DE HCR E BHTTP](docs/modulos.md)**

**SSH_XHTTP E BTUN ESCUTAM APENAS EM 127.0.0.1.** Confira os [pré-requisitos dos serviços locais](docs/modulos.md). A instalação do painel não cria interfaces nem configura o PAM, o roteamento ou o firewall.

**A REMOÇÃO MANTÉM CONTAS, DADOS, DIRETÓRIOS E SERVIÇOS. PARA MANTER A PROTEÇÃO CONTRA SOBRESCRITA, A REINSTALAÇÃO NO MESMO LOCAL EXIGE REVISÃO MANUAL.**

**O MENU HISTÓRICO, AUTOMAÇÕES ANTIGAS, HYSTERIA E DEMAIS PLUGINS FORA DO MANIFESTO NÃO SÃO INSTALADOS. NÃO EXECUTE OS ARQUIVOS HISTÓRICOS DIRETAMENTE.**

**[ACOMPANHE OS 28 ITENS DA AUDITORIA E AS PENDÊNCIAS](docs/auditoria.md).**

## CRÉDITOS

**PROJETO DERIVADO DE CHUMOGH, ADMCGH E LATAM. CONSULTE A [LICENÇA MIT](LICENSE).**

## **PAM DEDICADO AO BTUN**

**OPCIONAL • UBUNTU 22.04 COM SYSTEMD** — Após instalar o painel, execute o bloco abaixo como root antes de preparar a TUN. O pacote `pamtester` precisa estar disponível no APT. Use uma VPS descartável na primeira validação.

```bash
(
  set -eu
  arquivo=$(mktemp)
  trap 'rm -f -- "$arquivo"' EXIT
  curl -fsSL https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/32e06d8e9a76fd34e593d94d74b65afa2aa1b064/tools/pam_btun.py -o "$arquivo"
  printf '%s  %s\n' '801f73d4304600019e944213be4edbdc9143e29d7439b9e90988ee4925328777' "$arquivo" | sha256sum -c -
  apt-get update
  apt-get install -y --no-install-recommends pamtester
  /usr/bin/python3 -I -B "$arquivo" instalar
  systemctl is-active turbogh-btun-pam.socket
)
```

**USO** — Aguarde `active`. Escolha **05 → 13 → 11** para preparar a TUN e volte ao submenu **05 → 13**. O BTUN continua local. O instalador preserva configurações diferentes e cria a conta de serviço `turbogh-btun` se necessário. O socket inicia com o sistema. A interface TUN precisa ser preparada novamente após reiniciar. Os dois painéis usam a mesma faixa de rede para a TUN. Teste um por vez em VPS separadas.

**AUTENTICAÇÃO** — Use a senha Linux da conta criada pelo próprio painel, com grupo privado e sem grupos extras. O perfil `/etc/pam.d/turbogh-btun` encaminha a verificação por socket Unix exclusivo para um processo local temporário, executado como root. Ele valida o cadastro e exige autenticação e aprovação da conta pelo PAM local (`pam_unix`). Não há chave compartilhada, token HMAC ou alteração em `/etc/pam.d/sshd`. A senha deve ter de 1 a 511 bytes, sem quebra de linha. Bloquear uma conta impede novas autenticações. As sessões abertas continuam ativas.

**DESATIVAR** — Pare primeiro o BTUN no painel. Execute `systemctl disable --now turbogh-btun-pam.socket` para bloquear novas verificações. Os perfis continuam instalados. Para reativar, execute `systemctl enable --now turbogh-btun-pam.socket`. A remoção do painel não remove este complemento.
