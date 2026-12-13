# INSTALAÇÃO DO TURBOGH

**USE UMA VPS NOVA DE TESTE.** Siga um dos [comandos com Wget ou curl](../README.md#instalação-com-wget-ou-curl--ubuntu-2204) como root. Execute em uma pasta de confiança. O download sobrescreve `install.sh`.

Quando executado sozinho, o instalador usa curl ou Wget para obter apenas os arquivos do menu em um diretório temporário. O script fixa a revisão de origem e os hashes do instalador Python e do manifesto. Os arquivos do menu precisam corresponder ao manifesto. A instalação exige Python 3.9 ou superior. No Ubuntu 22.04, se faltar o comando `python3`, a instalação solicita o pacote ao APT automaticamente. A opção `--check` não instala pacotes.

Uma cópia completa continua usando os arquivos locais. Ao publicar alterações no menu, atualize a revisão e os dois hashes em `install.sh` para apontar para o commit já publicado com os novos arquivos.

**A instalação começa sem confirmação.** Na pasta do projeto, `bash install.sh --check` apenas confere os arquivos e `bash install.sh` instala o menu. Os atalhos `setup` e `setup.sh` seguem o mesmo comportamento.

O instalador recusa destinos ocupados e mantém os serviços opcionais desativados. As confirmações de atualização, restauração e remoção permanecem ativas.

## VERIFICAÇÃO

```bash
command -v menu cgh adm
bash -n /etc/adm-lite/menu
menu
```

**CONFIRA O MENU, A LISTA DE SERVIÇOS E O ACESSO SSH EM OUTRA SESSÃO ANTES DE FECHAR A PRIMEIRA.**
