# TURBOGH • ATUALIZAÇÕES ASSINADAS

**A primeira publicação depende da configuração do proprietário.** O fluxo de trabalho gera arquivos de distribuição separados dos binários históricos presentes no repositório. A VPS recebe os arquivos pelo [GitHub Releases](https://github.com/PhoenixxZ2023/TurboGH/releases). Ela não precisa de FTP, Go, Rust, chave de assinatura privada ou token de publicação.

## 1. PREPARAR A PUBLICAÇÃO

Use uma chave OpenPGP de assinatura dedicada ao projeto. Guarde a chave privada fora do repositório e mantenha uma cópia segura. Em [Settings → Environments](https://github.com/PhoenixxZ2023/TurboGH/settings/environments), crie o ambiente `producao`, restrinja as implantações à branch `main` e configure aprovação de publicação conforme sua equipe. Cadastre os seguintes valores.

| Local | Nome | Valor |
| --- | --- | --- |
| Segredo do ambiente producao | `TURBOGH_SIGNING_KEY` | Chave privada OpenPGP protegida por senha, em formato ASCII blindado |
| Segredo do ambiente producao | `TURBOGH_SIGNING_PASSWORD` | Senha dessa chave |
| Variável do ambiente producao | `SIGNER_FINGERPRINT` | Impressão digital completa da chave OpenPGP v4, 40 caracteres hexadecimais maiúsculos sem espaços |
| Variável do repositório | `HCR_LICENSE` | Referência pública à licença ou autorização para redistribuir HCR |
| Variável do repositório | `BTUN_LICENSE` | Referência pública à autorização para redistribuir BHTTP e BTUN |
| Segredo do repositório | `BTUN_SOURCE_URL` | URL HTTPS temporária de leitura do ZIP original BTUN 1.0.44, apenas no perfil completo |

As duas referências de licença vão para os manifestos públicos. Não inclua informações confidenciais nelas. O ZIP precisa corresponder ao SHA-256 fixado no fluxo. O projeto não inclui a fonte privada. Para trocar a versão, revise também os hashes por arquivo em `tools/fontes.json`. O fluxo de compilação usa o código HCR2026 e badvpn-promax em revisões fixadas. A alteração de uma fonte requer revisão do código e dos hashes.

### CADASTRO AUTOMÁTICO INICIAL

Em um computador Linux ou WSL de confiança, com Python 3, GnuPG 2 e GitHub CLI atual, abra a pasta do projeto. Confirme que o ambiente `producao` está restrito a uma única regra de branch `main`. Entre com a conta administradora do repositório se necessário.

```bash
gh auth login --hostname github.com --web
python3 tools/configurar_assinatura.py
```

O programa cria uma chave Ed25519 de assinatura com validade de dois anos. Guarde a senha em um gerenciador e faça backup seguro de `~/TurboGH-assinatura` fora do projeto. Planeje a renovação antes do vencimento. O programa envia a senha e a chave protegida aos segredos do ambiente e registra a impressão digital. Confira a impressão digital com o arquivo local. **Somente turbogh-public.gpg vai para a VPS.** Em caso de falha parcial, preserve a pasta e complete os campos ausentes no GitHub com a mesma chave e senha. O programa recusa sobrescrever um cadastro encontrado e não publica versões.

## 2. GERAR UMA VERSÃO

Depois da integração na main, abra [Actions → Publicar TurboGH](https://github.com/PhoenixxZ2023/TurboGH/actions/workflows/release.yml), clique em **Run workflow**, selecione **main** e escolha um perfil.

| Perfil | Conteúdo da publicação |
| --- | --- |
| **base** | Menu e BadVPN |
| **hcr** | Menu, BadVPN e HCR |
| **completa** | Menu, BadVPN, HCR, BHTTP e BTUN |

Os dois trabalhos de compilação são nativos, em Linux AMD64 e ARM64. O trabalho de assinatura começa após os dois terminarem. A chave privada fica restrita ao trabalho de publicação. O GitHub cria uma versão numerada `turbogh-N` e envia os arquivos, os metadados por arquitetura, as assinaturas e o manifesto geral. A numeração identifica publicações deste fluxo. Preserve a sequência ao mudar o arquivo de workflow. Não marque como latest uma versão de outro formato neste repositório.

## 3. CONFIGURAR A VPS UMA VEZ

Na estação de confiança, confira a impressão digital do responsável por um canal independente. Exporte **somente a chave pública** conferida. Na VPS, instale esse arquivo com o nome `/etc/turbogh/trusted.gpg` em formato binário. Uma forma de fazer a configuração com a chave pública já importada e verificada no chaveiro do administrador é a seguinte.

```bash
gpg --fingerprint "$SIGNER_FINGERPRINT"
gpg --export "${SIGNER_FINGERPRINT:?informe a impressão digital verificada}" > turbogh-public.gpg
test -s turbogh-public.gpg && sudo install -d -m 0755 /etc/turbogh &&
  sudo install -o root -g root -m 0644 turbogh-public.gpg /etc/turbogh/trusted.gpg
```

O verificador usa gpgv ou sqv e Python 3.9+. Para um serviço ativo também requer systemd e ss. O primeiro uso da versão já instalada pelo PR #2 exige o novo atualizador. Na raiz de uma cópia completa e conferida da nova versão, execute `sudo bash update.sh 1` depois da primeira publicação. Ele aceita a lista de arquivos da instalação anterior e confere os hashes locais antes da troca. Instalações antigas sem `installed.json` precisam de migração separada. Não execute como root em diretório de terceiros.

## 4. USAR A OPÇÃO 06

| Opção | Operação |
| --- | --- |
| **01** | Atualizar os arquivos gerenciados do menu |
| **02** | Atualizar todos os binários presentes na publicação atual |
| **03 / 04** | Atualizar HCR ou BHTTP |
| **05** | Atualizar o arquivo BTUN. O serviço completo continua suspenso |
| **06** | Atualizar BadVPN |
| **07** | Conferir a instalação, assinaturas e SHA-256 dos binários locais |
| **08** | Restaurar a última alteração concluída |
| **09** | Remover apenas os arquivos gerenciados do menu |

O download usa a arquitetura da VPS. A assinatura do manifesto, as assinaturas individuais, o formato ELF e os hashes são conferidos antes da confirmação. Digite **ATUALIZAR** para aplicar. Uma versão com número inferior é recusada. Não há remoção de módulos omitidos da publicação. Apenas serviços próprios que já estavam ativos são reiniciados. O atualizador verifica o PID e a porta de escuta. A configuração de contas, portas e certificados permanece fora do pacote.

Cada troca concluída substitui o único backup em `/etc/adm-lite/updates/last`. Em falha, o atualizador tenta reverter os arquivos e reiniciar os serviços anteriores. Se houver uma troca interrompida, a próxima chamada do atualizador tenta recuperar o estado antes de prosseguir. Não apague a pasta de atualizações durante a recuperação. Se a restauração falhar, use o console da VPS para examinar os serviços. Não se trata de um snapshot da máquina. A opção 08 exige **RESTAURAR** e recusa sobrescrever mudanças locais posteriores. Para desfazer a primeira instalação de um binário em uso, pare o serviço primeiro.

## LIMITES DOS TESTES

Os testes locais incluem pacotes de laboratório, restauração, falhas de reinício simuladas, rejeição de adulteração e seleção de arquitetura. O BTUN foi compilado e testado internamente com PAM em x86_64. Falta validar o serviço com TUN real. A publicação oficial, a compilação Rust do BadVPN, os testes nativos em ARM64 e a atualização em uma VPS descartável precisam ser confirmados antes do uso em produção.
