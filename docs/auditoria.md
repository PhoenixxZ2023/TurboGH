# TURBOGH • REVISÃO DA AUDITORIA

**BASE AUDITADA** `45c336c98ceb09a879accc3d9d6400b0581f3ec1`

**A distribuição de teste instala só os itens de** `tools/release.json` **e os lançadores locais. O código histórico continua disponível para revisão em** `src/`**. Os controles abaixo não corrigem automaticamente instalações anteriores.**

| Item | Tratamento na revisão | Validação ou pendência |
| --- | --- | --- |
| TG-01 | Par compartilhado removido. SlowDNS fora da instalação. Geração local recusa chaves antigas. | Rotacionar o par em cada servidor afetado e redistribuir a pública. O histórico ainda contém o segredo. |
| TG-02 | Exportação TSV privada de usuário, limite quando disponível e data. | Teste de conteúdo e modo 0600. Retirar backups web antigos e trocar segredos expostos. A exportação não restaura contas. |
| TG-03 | O instalador e os três gerenciadores ativos preservam o firewall. | Conferir as regras do provedor antes de expor serviços. |
| TG-04 | Instalação por cópia local. Nenhum download no menu distribuído. | Conferir a revisão por canal confiável. O manifesto não é uma assinatura. |
| TG-05 | PAM preservado. | Conferir autenticação em VPS isolada. |
| TG-06 | Removida a opção de sobrescrever SSH e habilitar senha root. | Confirmar acesso por chave em segunda sessão. |
| TG-07 | Senhas tratadas por passwd. Contas antigas não são importadas. | Remover dados legados somente após rotação e revisão de dependências. |
| TG-08 | Diretórios exclusivos, umask 077 e criação sem sobrescrita. | Testes de permissões, colisão e rollback. |
| TG-09 | Cron preservado. | Teste com arquivo preexistente. |
| TG-10 | Autoboot legado retirado. Serviços opcionais usam systemd. | Reinício real pendente. |
| TG-11 | Limpeza limitada aos arquivos criados na operação. | Arquivos alheios preservados no teste. |
| TG-12 | Otimização destrutiva substituída por consulta de memória. | Scripts de proxy históricos não distribuídos. |
| TG-13 | Sem ajustes automáticos de rede, DNS ou IPv6. | Comparar rotas e resolução em VPS de teste. |
| TG-14 | Publicação automática do site retirada. | Nginx existente preservado. |
| TG-15 | Remoção limitada ao manifesto com hashes e lista permitida. | Arquivo alterado bloqueia remoção. Dados e serviços permanecem. |
| TG-16 | Operações usam o nome e conferem UID, shell e identificação. | Teste com duas contas simuladas. Troca de senha preserva validade. |
| TG-17 | BTUN propõe 7301. Consulta de ocupação antes da gravação. | Testar coexistência com BadVPN real. |
| TG-18 | TCP e UDP independentes. Sem exclusão de regras. | Testar troca com tráfego e retorno após falha. |
| TG-19 | Unidades distribuídas usam DynamicUser. Hysteria continua excluído. | Confirmar compatibilidade e acesso às credenciais TLS em systemd. |
| TG-20 | ARM64 sem artefato aprovado é recusado para os três protocolos. | Distribuição ARM64 ainda pendente. |
| TG-21 | Um gerenciador por protocolo. Confere PID e escuta. Tenta restaurar unidade e configuração em falha. | Simulações de serviço e retorno. Falta teste real. |
| TG-22 | Modelo JSON válido e alterações via jq em temporário. | Teste de falha preserva conteúdo inicial. Hysteria segue fora do pacote. |
| TG-23 | Quatro fontes ajustadas para Python 3. | Compilação verificada. Geradores antigos e tráfego não homologados. |
| TG-24 | Bloqueio sem assinatura e metadados verificáveis. | Faltam binários autenticados e chaveiro externo. |
| TG-25 | Declarações Bash ajustadas. Servidor HTTP legado renomeado para .sh. | Verificação sintática. |
| TG-26 | Verificador considera os componentes da distribuição local. | Compara hashes e nomes com capitalização correta. |
| TG-27 | Documentação e menu ativo em português. | Textos históricos e saídas do sistema podem aparecer em outros idiomas. |
| TG-28 | Lançadores apontam para os módulos locais únicos. | Dependências externas antigas fora da distribuição continuam pendentes de revisão. |

## ARTEFATOS OPCIONAIS

**Não há chaveiro nem versões assinadas fornecidas nesta revisão.** O bloqueio de instalação é intencional. Apenas o administrador deve provisionar um chaveiro confiável em `/etc/turbogh/trusted.gpg`. A validação usa gpgv. Para cada nome HCR, BHTTP ou BTUN, o diretório `/usr/local/lib/turbogh` deve conter o executável, o documento correspondente com extensão `.json` e sua assinatura destacada `.json.sig`. O documento deve identificar name, arch, version, source, license e sha256. A verificação exige ELF x86_64. Uma assinatura local improvisada não comprova procedência.

**Requisitos dos módulos opcionais** incluem ss, systemd e OpenSSL para TLS. Os serviços escutam em todas as interfaces IPv4. Defina previamente o acesso no firewall. Teste com console de recuperação e sem outros painéis. A redução de privilégios pode exigir adaptações nos binários.

## CRITÉRIO PARA INTEGRAÇÃO

**Manter como rascunho** até validar funcionalidades essenciais com o proprietário, testar instalação em VPS descartável, verificar serviços após reinício e conferir as dependências. Não existe migração automática ou equivalência plena com o menu legado.
