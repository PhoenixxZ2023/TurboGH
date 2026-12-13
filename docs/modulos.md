# TURBOGH • MÓDULOS EM VALIDAÇÃO

**O PR mantém a instalação limitada a uma VPS nova de teste.** A instalação base não inicia os serviços nem inclui o chaveiro do administrador.

## RECURSOS RECUPERADOS

- **USUÁRIOS ONLINE** mostra nomes, sessões por usuário e totais. Conta sessões identificáveis de contas gerenciadas pelo TurboGH pelos processos do OpenSSH, inclusive sem terminal. Dropbear e formatos de processo desconhecidos podem ficar de fora.
- **ACRESCENTAR DIAS** preserva a validade restante. Para uma conta vencida, começa na data atual. A opção de renovar a partir de hoje continua disponível.
- **PROTOCOLOS** inclui consulta do OpenSSH, Dropbear, certificado do HCR, Fail2ban, recursos da VPS, portas e firewall. Os diagnósticos precisam dos respectivos utilitários locais. A opção 31 exige confirmação e verifica o serviço, a assinatura e a escuta. A opção 38 verifica os arquivos sem iniciar serviços.
- **BADVPN LOCAL** usa uma unidade própria chamada `turbogh-udpgw` e escuta em `127.0.0.1`. A porta TCP inicial é 7300. Se outra aplicação já estiver usando essa porta, consulte a configuração antes de escolher outra. O cliente precisa apontar para a mesma porta.
- **BTUN COMPLETO** permanece suspenso. O servidor completo depende da interface TUN e do PAM. O BHTTP compilado da versão 1.0.44 usa o componente separado `bilola-server`.

## CONFERIR E COMPILAR

**Use uma conta sem privilégios e um compilador Go confiável.** Os comandos abaixo partem da raiz do TurboGH. O HCR usa o repositório público do proprietário. O BHTTP usa o arquivo privado original, que não foi publicado no PR.

```bash
git clone https://github.com/PhoenixxZ2023/HCR2026.git ../HCR2026
git -C ../HCR2026 checkout --detach 98769b529d6313c95bfdc7096cde1e866fa1a793
python3 tools/build_protocol.py HCR ../HCR2026/source ../saida --license "${LICENCA_HCR:?informe a licença verificada}"
python3 tools/build_protocol.py BHTTP ../BTUN-1.0.44-servidor-source.zip ../saida --license "${LICENCA_BHTTP:?informe a licença verificada}"
```

O programa usa apenas os arquivos identificados em `tools/fontes.json`, confere os hashes SHA-256, executa os testes nativos e compila sem baixar dependências. Para outra arquitetura, escolha `--arch aarch64` ou `--arch x86_64` e um diretório de saída diferente. A compilação não fornece autorização para distribuição. A licença do TurboGH não é atribuída automaticamente aos outros projetos.

## VERIFICAÇÃO DE PROCEDÊNCIA

**Faltam a aprovação externa e o teste em VPS.** Uma compilação local produz o executável e o manifesto JSON. Para uso no menu, o responsável pela distribuição precisa conferir a origem e a licença e assinar o arquivo JSON com uma assinatura OpenPGP destacada. Use somente um chaveiro confiável provisionado separadamente pelo administrador em `/etc/turbogh/trusted.gpg`. Nenhuma chave de teste acompanha o projeto.

Para cada nome `HCR`, `BHTTP` ou `badvpn-udpgw`, a pasta `/usr/local/lib/turbogh` deve conter o executável, o manifesto de mesmo nome com extensão `.json` e a assinatura `.json.sig`. Os campos são `name`, `version`, `arch`, `source`, `license` e `sha256`. A pasta e o executável devem permitir acesso pelo usuário dinâmico do serviço. Os arquivos e diretórios precisam pertencer ao root, sem escrita para grupo ou outros. A verificação usa gpgv ou sqv. Os serviços exigem systemd e ss. O HCR com TLS requer OpenSSL e suporte a LoadCredential. O BadVPN exige um executável compatível com a opção `--listen-addr` e ainda precisa de validação independente.

## TESTES E LIMITES

**27 testes isolados** cobrem instalação, contas fictícias, validação de portas, geração das unidades, falhas e restauração simulada. As compilações de laboratório com Go 1.22.12 e 1.24.12 passaram nos testes internos de HCR, BHTTP e XHTTP. Em Linux x86_64 houve conexão TCP local a HCR e BHTTP e negociação TLS 1.3 com HCR. Uma chave efêmera verificou a assinatura dos manifestos e a rejeição após alteração. O teste de ARM64 conferiu o formato e a arquitetura do executável.

Continuam pendentes tráfego completo com cliente Android e SSH, execução em ARM64, inicialização real por systemd, BadVPN real, convivência com outros painéis e migração de instalações anteriores. O XHTTP foi testado como dependência do código-fonte. Não há um novo serviço XHTTP no menu.
