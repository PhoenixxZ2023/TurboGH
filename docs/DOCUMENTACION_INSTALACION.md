# INSTALAÇÃO DO TURBOGH

**USE UMA VPS NOVA DE TESTE.** Siga um dos [comandos com Wget ou curl](../README.md#instalação-com-wget-ou-curl--ubuntu-2204) como root. O instalador precisa do projeto completo.

**A instalação começa sem confirmação.** Na pasta do projeto, `bash install.sh --check` apenas confere os arquivos e `bash install.sh` instala o menu. Os atalhos `setup` e `setup.sh` seguem o mesmo comportamento.

O instalador recusa destinos ocupados e mantém os serviços opcionais desativados. As confirmações de atualização, restauração e remoção permanecem ativas.

## VERIFICAÇÃO

```bash
command -v menu cgh adm
bash -n /etc/adm-lite/menu
menu
```

**CONFIRA O MENU, A LISTA DE SERVIÇOS E O ACESSO SSH EM OUTRA SESSÃO ANTES DE FECHAR A PRIMEIRA.**
