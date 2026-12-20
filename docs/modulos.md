# TURBOGH • MÓDULOS EM VALIDAÇÃO

A instalação inicial deixa os serviços opcionais desligados. A atualização com `--upgrade` exige um painel reconhecido com manifesto íntegro.

## HCR COMPAT1

O módulo HCR com sufixo `-compat1` aceita a abertura estendida do HCR 2.0 e a abertura compacta de Forjado e Game no mesmo serviço. A forma de confirmar os envios é escolhida por sessão. A negociação estendida respeita o menor limite de quadro entre cliente e servidor. Não exige alteração do aplicativo.

Quando a versão estiver publicada, use **06 → 03** para atualizar somente o HCR e **06 → 07** para conferir sua integridade. Uma reinicialização pode interromper conexões. Confira o serviço em **05 → 37**. Em caso de problema, **06 → 08** restaura a última alteração registrada pelo atualizador.

O servidor continua exigindo o token da sessão. O login e a chave de host continuam sob responsabilidade do SSH. Mantenha o transporte e o certificado configurados no perfil. A atualização não abre novas portas nem altera o firewall.

O compilador valida as fontes fixadas do HCR2026 e aplica `tools/hcr-compat.patch` em uma cópia temporária. Ele confere o SHA-256 do resultado, executa os testes de ambos os formatos e registra os hashes nos metadados. Não é necessário editar o repositório de origem.

## RECURSOS RECUPERADOS

- **USUÁRIOS ONLINE** mostra nomes, sessões por usuário e totais. Conta sessões identificáveis de contas gerenciadas pelo TurboGH pelos processos do OpenSSH, inclusive sem terminal. Dropbear e formatos de processo desconhecidos podem ficar de fora.
- **ACRESCENTAR DIAS** preserva a validade restante. Para uma conta vencida, começa na data atual. A opção de renovar a partir de hoje continua disponível.
- **PROTOCOLOS** inclui consulta do OpenSSH, Dropbear, certificado do HCR, Fail2ban, recursos da VPS, portas e firewall. Os diagnósticos precisam dos respectivos utilitários locais. A opção 31 exige confirmação e verifica o serviço, o SHA-256 e a escuta. A opção 38 verifica os arquivos sem iniciar serviços.
- **BADVPN LOCAL** usa uma unidade própria chamada `turbogh-udpgw` e escuta em `127.0.0.1`. A porta TCP inicial é 7300. Se outra aplicação já estiver usando essa porta, consulte a configuração antes de escolher outra. O cliente precisa apontar para a mesma porta.
## SERVIÇOS LOCAIS DO MENU 05

**05 • SSH_XHTTP** usa TLS e HTTP/2 no binário BHTTP, em unidade separada `turbogh-xhttp`. O serviço escuta apenas em 127.0.0.1. A primeira configuração gera um certificado autoassinado local válido por 365 dias em `/etc/ADMcgh/modulos/xhttp.crt` e uma chave privada em `xhttp.key`. O menu verifica o par e a validade antes de iniciar. A remoção preserva o par. A opção não instala o binário legado XHTTP_S nem configura transportes do Xray.

**13 • BTUN** usa a unidade `turbogh-btun` e escuta em 127.0.0.1 nas portas TCP e UDP escolhidas. A configuração padrão usa 7301. Exige AMD64, dispositivo TUN, conta de serviço sem privilégios `turbogh-btun`, interface TUN persistente `tgbtun0` ativa com endereço 10.77.0.1/16 e pertencente a essa conta, além de perfil PAM dedicado em `/etc/pam.d/turbogh-btun` compatível com o processo sem privilégios. O gestor recusa iniciar a configuração se faltarem esses pré-requisitos. A validação dos arquivos não garante autenticação ou roteamento. O teste isolado da opção 07 termina sem manter o serviço ativo.

**05 → 13 → 11 • PREPARAR TUN LOCAL**

O gestor exige o dispositivo `/dev/net/tun` e o perfil PAM dedicado previamente configurado. Ele confere a arquitetura, as permissões do perfil e as rotas IPv4. Se a rede já estiver ocupada, a operação é cancelada. Uma interface existente é verificada e preservada.

Ao confirmar com **S**, o gestor cria a conta de sistema sem shell se ela estiver ausente e prepara a interface `tgbtun0`. A operação atribui o endereço 10.77.0.1/16 e não ativa encaminhamento ou NAT. Uma falha de configuração aciona a tentativa de remover a interface recém-criada. A conta permanece. A interface criada pelo menu dura até a reinicialização da VPS.

Use **01** para configurar o serviço. A primeira instalação deixa o início automático do BTUN desligado. Depois de reiniciar a VPS, repita **11** e inicie com **03**. Use **08** somente se o sistema já recriar a interface no boot. O teste **07** usa uma rede isolada e não comprova autenticação de um usuário.

**05 → 39 → 40 • REPARAR UNIDADES**

O Ubuntu 22.04 exige a variável `$CREDENTIALS_DIRECTORY` nos comandos dos serviços afetados. A opção revisa SSH_XHTTP, Proxy Python, Telegram, SlowDNS e HCR. Apenas unidades locais reconhecidas, sem substituições externas detectadas e com os caminhos antigos, entram na lista. A operação preserva os arquivos de credenciais e tenta desfazer as alterações se o systemd recusar uma unidade. A restauração do painel em **06 → 08** não reverte configurações de serviços.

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

A sequência de 65 testes passou no Ubuntu 22.04 AMD64 e Ubuntu 24.04 ARM64. O systemd recebeu uma credencial pública em um serviço temporário de cada ambiente. O teste local do SSH_XHTTP em AMD64 confirmou TLS 1.3, negociação HTTP/2 e o quadro SETTINGS. A simulação de atualização e restauração usou o painel 1f99b97 e um cadastro fictício.

### Validação da versão turbogh-12

- **BHTTP v1 e v2:** [os testes do GitHub Actions](https://github.com/PhoenixxZ2023/TurboGH/actions/runs/50519297941) transferiram dados em laboratório em AMD64 e ARM64.
- **BTUN:** [o teste em AMD64](https://github.com/PhoenixxZ2023/TurboGH/actions/runs/50519297995) validou autenticação PAM e tráfego pela interface TUN em ambiente isolado. O BTUN publicado é somente AMD64.
- **Instalador e arquivos:** a [publicação](https://github.com/PhoenixxZ2023/TurboGH/actions/runs/50519452309) validou a integridade dos arquivos da [release turbogh-12](https://github.com/PhoenixxZ2023/TurboGH/releases/tag/turbogh-12). O instalador baixado pelo endereço documentado também passou com `--check`.

Ainda faltam testes do cliente Android pela rede externa e a validação na VPS de destino. Esses resultados não certificam uma instalação em produção.
