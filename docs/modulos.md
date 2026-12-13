# TURBOGH • MÓDULOS EM VALIDAÇÃO

**O PR mantém a instalação limitada a uma VPS nova de teste.** A instalação base não inicia os serviços.

## RECURSOS RECUPERADOS

- **USUÁRIOS ONLINE** mostra nomes, sessões por usuário e totais. Conta sessões identificáveis de contas gerenciadas pelo TurboGH pelos processos do OpenSSH, inclusive sem terminal. Dropbear e formatos de processo desconhecidos podem ficar de fora.
- **ACRESCENTAR DIAS** preserva a validade restante. Para uma conta vencida, começa na data atual. A opção de renovar a partir de hoje continua disponível.
- **PROTOCOLOS** inclui consulta do OpenSSH, Dropbear, certificado do HCR, Fail2ban, recursos da VPS, portas e firewall. Os diagnósticos precisam dos respectivos utilitários locais. A opção 31 exige confirmação e verifica o serviço, o SHA-256 e a escuta. A opção 38 verifica os arquivos sem iniciar serviços.
- **BADVPN LOCAL** usa uma unidade própria chamada `turbogh-udpgw` e escuta em `127.0.0.1`. A porta TCP inicial é 7300. Se outra aplicação já estiver usando essa porta, consulte a configuração antes de escolher outra. O cliente precisa apontar para a mesma porta.
## SERVIÇOS LOCAIS DO MENU 05

**05 • SSH_XHTTP** usa TLS e HTTP/2 no binário BHTTP, em unidade separada `turbogh-xhttp`. O serviço escuta apenas em 127.0.0.1. A primeira configuração gera um certificado autoassinado local válido por 365 dias em `/etc/ADMcgh/modulos/xhttp.crt` e uma chave privada em `xhttp.key`. O menu verifica o par e a validade antes de iniciar. A remoção preserva o par. A opção não instala o binário legado XHTTP_S nem configura transportes do Xray.

**13 • BTUN** usa a unidade `turbogh-btun` e escuta em 127.0.0.1 nas portas TCP e UDP escolhidas. A configuração padrão usa 7301. Exige AMD64, dispositivo TUN, conta de serviço sem privilégios `turbogh-btun`, interface TUN persistente `tgbtun0` ativa com endereço 10.77.0.1/16 e pertencente a essa conta, além de perfil PAM dedicado em `/etc/pam.d/turbogh-btun` compatível com o processo sem privilégios. O gestor recusa iniciar a configuração se faltarem esses pré-requisitos. A validação dos arquivos não garante autenticação ou roteamento. O teste isolado da opção 07 termina sem manter o serviço ativo.

**09 • XRAY E 11 • HYSTERIA** controlam unidades existentes por meio do systemd. O painel não baixa instaladores externos, não cria contas nesses serviços e não modifica suas configurações.

## CONFERIR E COMPILAR

**Use uma conta sem privilégios e um compilador Go confiável.** Os comandos abaixo partem da raiz do TurboGH. O HCR usa o repositório público do proprietário. O BHTTP usa o arquivo privado original, que não foi publicado no PR.

```bash
git clone https://github.com/PhoenixxZ2023/HCR2026.git ../HCR2026
git -C ../HCR2026 checkout --detach 98769b529d6313c95bfdc7096cde1e866fa1a793
python3 tools/build_protocol.py HCR ../HCR2026/source ../saida --license "${LICENCA_HCR:?informe a licença verificada}"
python3 tools/build_protocol.py BHTTP ../BTUN-1.0.44-servidor-source.zip ../saida --license "${LICENCA_BHTTP:?informe a licença verificada}"
```

O programa usa apenas os arquivos identificados em `tools/fontes.json`, confere os hashes SHA-256, executa os testes nativos e compila sem baixar dependências. Para outra arquitetura, escolha `--arch aarch64` ou `--arch x86_64` e um diretório de saída diferente. A compilação não fornece autorização para distribuição. A licença do TurboGH não é atribuída automaticamente aos outros projetos.

## VERIFICAÇÃO DE INTEGRIDADE

Confira a origem e a licença antes de publicar. Consulte [atualizações com SHA-256](atualizacoes.md) para instalar os módulos pelo menu.

Para cada nome `HCR`, `BHTTP` ou `badvpn-udpgw`, a pasta `/usr/local/lib/turbogh` deve conter o executável e os metadados de mesmo nome com extensão `.json`. Os campos são `name`, `version`, `arch`, `source`, `license` e `sha256`. A pasta e o executável devem permitir acesso pelo usuário dinâmico do serviço. Os arquivos e diretórios precisam pertencer ao root, sem escrita para grupo ou outros. Os serviços exigem systemd e ss. O HCR com TLS requer OpenSSL e suporte a LoadCredential. O BadVPN exige um executável compatível com a opção `--listen-addr` e ainda precisa de validação independente.

## TESTES E LIMITES

**Os testes isolados** cobrem instalação, contas fictícias, validação de portas, geração das unidades, falhas e restauração simulada. As compilações de laboratório com Go 1.22.12 e 1.24.12 passaram nos testes internos de HCR, BHTTP e XHTTP. Em Linux x86_64 houve conexão TCP local a HCR e BHTTP e negociação TLS 1.3 com HCR. O teste de ARM64 conferiu o formato e a arquitetura do executável.

Continuam pendentes tráfego completo com cliente Android e SSH, execução em ARM64, inicialização real por systemd, BadVPN real, convivência com outros painéis e migração de instalações anteriores. O teste local do SSH_XHTTP confirmou a negociação TLS 1.3 e HTTP/2. O login PAM e o tráfego pelo dispositivo TUN ainda precisam de validação em uma VPS compatível.
