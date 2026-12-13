# TURBOGH • ATUALIZAÇÕES COM SHA-256

**O perfil base dispensa chaves GPG e segredos de assinatura.** A VPS baixa os arquivos do [GitHub Releases](https://github.com/PhoenixxZ2023/TurboGH/releases) por HTTPS. Não precisa de FTP, compiladores ou login no GitHub para versões públicas.

**Limite de segurança** — O SHA-256 confere a integridade dos arquivos em relação à publicação. Quem puder substituir os arquivos e os hashes no GitHub poderá distribuir uma versão adulterada. Proteja a conta e a branch principal. Revise as mudanças no fluxo de publicação.

## 1. PREPARAR A PUBLICAÇÃO

Em [Settings → Environments](https://github.com/PhoenixxZ2023/TurboGH/settings/environments), mantenha o ambiente `producao` restrito à branch `main`. Apenas os perfis adicionais exigem os campos abaixo.

| Local | Nome | Valor |
| --- | --- | --- |
| Variável do repositório | `HCR_LICENSE` | Referência pública à licença ou autorização para redistribuir HCR |
| Variável do repositório | `BTUN_LICENSE` | Referência pública à autorização para redistribuir BHTTP e BTUN |
| Segredo do repositório | `BTUN_SOURCE_URL` | URL HTTPS temporária de leitura do ZIP original BTUN 1.0.44, apenas no perfil completo |

As duas referências de licença vão para os manifestos públicos. Não inclua informações confidenciais nelas. O ZIP precisa corresponder ao SHA-256 fixado no fluxo. O projeto não inclui a fonte privada. Para trocar a versão, revise também os hashes por arquivo em `tools/fontes.json`. O fluxo de compilação usa o código HCR2026 e badvpn-promax em revisões fixadas. A alteração de uma fonte requer revisão do código e dos hashes.

## 2. GERAR UMA VERSÃO

Depois da integração na main, abra [Actions → Publicar TurboGH](https://github.com/PhoenixxZ2023/TurboGH/actions/workflows/release.yml), clique em **Run workflow**, selecione **main** e escolha um perfil.

| Perfil | Conteúdo da publicação |
| --- | --- |
| **base** | Menu e BadVPN |
| **hcr** | Menu, BadVPN e HCR |
| **completa** | Menu, BadVPN, HCR, BHTTP e BTUN |

Os dois trabalhos de compilação são nativos, em Linux AMD64 e ARM64. Quando ambas terminam, o fluxo publica a versão `turbogh-N` com os arquivos, os metadados, o manifesto `manifest.json` e seu resumo `manifest.sha256`. Preserve a sequência ao mudar o workflow. Reserve a versão mais recente do repositório para esse formato.

## 3. CONFIGURAR A VPS

O verificador usa Python 3.9+. Para um serviço ativo também requer systemd e ss. O primeiro uso da versão já instalada pelo PR #2 exige o novo atualizador. Na raiz de uma cópia completa e conferida da nova versão, execute `sudo bash update.sh 1` depois da primeira publicação. Ele aceita a lista de arquivos da instalação anterior e confere os hashes locais antes da troca. Instalações antigas sem `installed.json` precisam de migração separada. Não execute como root em diretório de terceiros.

## 4. USAR A OPÇÃO 06

| Opção | Operação |
| --- | --- |
| **01** | Atualizar os arquivos gerenciados do menu |
| **02** | Atualizar todos os binários presentes na publicação atual |
| **03 / 04** | Atualizar HCR ou BHTTP |
| **05** | Atualizar o arquivo BTUN. O serviço completo continua suspenso |
| **06** | Atualizar BadVPN |
| **07** | Conferir a instalação e o SHA-256 dos binários locais |
| **08** | Restaurar a última alteração concluída |
| **09** | Remover apenas os arquivos gerenciados do menu |

O download usa a arquitetura da VPS. O SHA-256 do manifesto, os hashes dos arquivos e o formato ELF dos binários são conferidos antes da confirmação. Digite **ATUALIZAR** para aplicar. Uma versão com número inferior é recusada. Não há remoção de módulos omitidos da publicação. Apenas serviços próprios que já estavam ativos são reiniciados. O atualizador verifica o PID e a porta de escuta. A configuração de contas, portas e certificados permanece fora do pacote.

Cada troca concluída substitui o único backup em `/etc/adm-lite/updates/last`. Em falha, o atualizador tenta reverter os arquivos e reiniciar os serviços anteriores. Se houver uma troca interrompida, a próxima chamada do atualizador tenta recuperar o estado antes de prosseguir. Não apague a pasta de atualizações durante a recuperação. Se a restauração falhar, use o console da VPS para examinar os serviços. Não se trata de um snapshot da máquina. A opção 08 exige **RESTAURAR** e recusa sobrescrever mudanças locais posteriores. Para desfazer a primeira instalação de um binário em uso, pare o serviço primeiro.

## LIMITES DOS TESTES

Os testes locais incluem pacotes de laboratório, restauração, falhas de reinício simuladas, rejeição de adulteração e seleção de arquitetura. O BTUN foi compilado e testado internamente com PAM em x86_64. Falta validar o serviço com TUN real. A publicação oficial, a compilação Rust do BadVPN, os testes nativos em ARM64 e a atualização em uma VPS descartável precisam ser confirmados antes do uso em produção.
