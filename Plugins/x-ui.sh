#!/bin/bash

red='\033[0;31m'
green='\033[0;32m'
yellow='\033[0;33m'
plain='\033[0m'

if [[ -f /bin/ejecutar/msg ]]; then
    source /bin/ejecutar/msg
elif [[ -f /etc/adm-lite/msg ]]; then
    source /etc/adm-lite/msg
else
    source <(curl -fsSL https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/styles/styles.cpp 2>/dev/null || curl -fsSL https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/styles/msg 2>/dev/null)
fi

command -v msg >/dev/null 2>&1 || msg() {
    case "$1" in
        -bar|-bar2|-bar3|-bar4) echo -e "\033[1;37m=====================================================\033[0m";;
        -verm|-verm2) echo -e "\033[1;31m$2\033[0m";;
        -verd) echo -e "\033[1;32m$2\033[0m";;
        -ama) echo -e "\033[1;33m$2\033[0m";;
        -azu) echo -e "\033[1;34m$2\033[0m";;
        *) echo -e "$*";;
    esac
}
command -v print_center >/dev/null 2>&1 || print_center() {
    if [[ $# -gt 1 ]]; then echo -e "$2"; else echo -e "$1"; fi
}
command -v title >/dev/null 2>&1 || title() {
    clear; echo -e "\033[1;33m=== $1 ===\033[0m"; msg -bar3
}

function chekKEY { return 0; }


# check root
[[ $EUID -ne 0 ]] && echo -e "\033[1m${red}ERRO: ${plain}DEVE UTILIZAR O USUÁRIO root PARA EXECUTAR ESTE SCRIPT!\n\033[0m" && exit 1

# check os
if [[ -f /etc/redhat-release ]]; then
    release="centos"
elif cat /etc/issue | grep -Eqi "debian"; then
    release="debian"
elif cat /etc/issue | grep -Eqi "ubuntu"; then
    release="ubuntu"
elif cat /etc/issue | grep -Eqi "centos|red hat|redhat"; then
    release="centos"
elif cat /proc/version | grep -Eqi "debian"; then
    release="debian"
elif cat /proc/version | grep -Eqi "ubuntu"; then
    release="ubuntu"
elif cat /proc/version | grep -Eqi "centos|red hat|redhat"; then
    release="centos"
else
    echo -e "\033[1m${red} NÃO SE DETECTA A VERSÃO DO SISTEMA, PÓNGASE EM CONTACTO COM O AUTOR DO SCRIPT.${plain}\n\033[0m" && exit 1
fi

os_version=""

# os version
if [[ -f /etc/os-release ]]; then
    os_version=$(awk -F'[= ."]' '/VERSION_ID/{print $3}' /etc/os-release)
fi
if [[ -z "$os_version" && -f /etc/lsb-release ]]; then
    os_version=$(awk -F'[= ."]+' '/DISTRIB_RELEASE/{print $2}' /etc/lsb-release)
fi

if [[ x"${release}" == x"centos" ]]; then
    if [[ ${os_version} -le 6 ]]; then
        echo -e "\033[1m${red}POR FAVOR USE - CENTOS 7 OU SISTEMA SUPERIOR!${plain}\n\033[0m" && exit 1
    fi
elif [[ x"${release}" == x"ubuntu" ]]; then
    if [[ ${os_version} -lt 16 ]]; then
        echo -e "\033[1m${red}USE UBUNTU 16 OU UMA VERSÃO SUPERIOR DO SISTEMA!${plain}\n\033[0m" && exit 1
    fi
elif [[ x"${release}" == x"debian" ]]; then
    if [[ ${os_version} -lt 8 ]]; then
        echo -e "\033[1m${red}USE DEBIAN 8 OU UM SISTEMA DE VERSÃO SUPERIOR!${plain}\n\033[0m" && exit 1
    fi
fi

confirm() {
    if [[ $# > 1 ]]; then
        echo && read -p $'\033[1m'"$1 [S/N] (POR PADRÃO: $2): "$'\033[0m' temp
        if [[ "${temp}" == "" ]]; then
            temp=$2
        fi
    else
        read -p "$1 [s/n]: " temp
    fi
    case "${temp,,}" in
        s|si|sí|y|yes) return 0 ;;
        *) return 1 ;;
    esac
}



confirm_restart() {
    confirm "Ya sea para reiniciar el panel, reiniciar el panel también reiniciará xray" "y"
    if [[ $? == 0 ]]; then
        restart
    else
        show_menu
    fi
}

before_show_menu() {
    echo && echo -n -e "\033[1m${yellow}PRESSIONE ENTER PARA VOLTAR AO MENU PRINCIPAL: ${plain}\033[0m" && read temp
    show_menu
}

install() {
    bash <(curl -Ls https://raw.githubusercontent.com/vaxilu/x-ui/master/install.sh)
	curl -o /usr/bin/x-ui -sSL https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/Plugins/x-ui.sh
	chmod +x /usr/bin/x-ui
    if [[ $? == 0 ]]; then
        if [[ $# == 0 ]]; then
            start
        else
            start 0
        fi
    fi
}

update() {
   confirm "Esta función reinstalará a la fuerza la última versión actual y los datos no se perderán. ¿Desea continuar?" "n"
    if [[ $? != 0 ]]; then
        echo -e "\033[1m${red}CANCELADO${plain}\033[0m"
        if [[ $# == 0 ]]; then
            before_show_menu
        fi
        return 0
    fi
    bash <(curl -Ls https://raw.githubusercontent.com/vaxilu/x-ui/master/install.sh)
	curl -o /usr/bin/x-ui -sSL https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/Plugins/x-ui.sh
	chmod +x /usr/bin/x-ui
    if [[ $? == 0 ]]; then
        echo -e "\033[1m${green}A ATUALIZAÇÃO ESTA COMPLETA E O PAINEL FOI REINICIADO AUTOMÁTICAMENTE${plain}\033[0m"
        exit 0
    fi
}

uninstall() {
    confirm "¿Esta seguro de que desea desinstalar el panel, xray también lo desinstalara? " "n"
    if [[ $? != 0 ]]; then
        if [[ $# == 0 ]]; then
            show_menu
        fi
        return 0
    fi
    systemctl stop x-ui
    systemctl disable x-ui
    rm /etc/systemd/system/x-ui.service -f
    systemctl daemon-reload
    systemctl reset-failed
    rm /etc/x-ui/ -rf
    rm /usr/local/x-ui/ -rf
	rm /usr/bin/x-ui -f
    echo ""
    echo -e "DESINSTALAÇÃO CONCLUÍDA. EXECUTE ${green}rm /usr/bin/x-ui -f${plain} PARA CONCLUIR"
    echo ""
	rm -f $(which x-ui)
    if [[ $# == 0 ]]; then
        before_show_menu
    fi
}

reset_user() {
    confirm "¿Está seguro de que desea restablecer el nombre de usuario y la contraseña a admin " "n"
    if [[ $? != 0 ]]; then
        if [[ $# == 0 ]]; then
            show_menu
        fi
        return 0
    fi
    /usr/local/x-ui/x-ui setting -username admin -password admin
    echo -e "\033[1mO NOME DE USUÁRIO E A SENHA FORAM REDEFINIDO A ${green}ADMIN${plain}, REINICIE O PAINEL AGORA\033[0m"
    confirm_restart
}

reset_config() {
    confirm "¿Está seguro de que desea restablecer todas las configuraciones del panel? No se perderán los datos de la cuenta, ni se cambiará el nombre de usuario ni la contraseña" "n"
    if [[ $? != 0 ]]; then
        if [[ $# == 0 ]]; then
            show_menu
        fi
        return 0
    fi
    /usr/local/x-ui/x-ui setting -reset
    echo -e "\033[1mTODOS OS PAINÉIS FORAM REDEFINIDO AOS VALORES PADRÃO, AGORA REINICIE OS PAINÉIS E USE OS VALORES PADRÃO. ${green}65432${plain}PAINEL DE ACESSO AO PORTA\033[0m"
    confirm_restart
}

set_port() {
    echo && echo -n -e "\033[1mDIGITE O NÚMERO DE PORTA [1-65535]: \033[0m" && read port
    if [[ -z "${port}" ]]; then
        echo -e "\033[1m${yellow}CANCELADO${plain}\033[0m"
        before_show_menu
    else
        /usr/local/x-ui/x-ui setting -port ${port}
        echo -e "\033[1mDEPOIS DE CONFIGURAR A PORTA, REINICIE O PAINEL E USE A PORTA RECIÉN CONFIGURADO${green} ${port} ${plain}PAINEL DE ACESSO\033[0m"
        confirm_restart
    fi
}

start() {
    check_status
    if [[ $? == 0 ]]; then
        echo ""
        echo -e "\033[1m${green}PAINEL INICIADO COM SUCESSO\n SELECIONE REINICIAR SIM DESEJA REINICIAR${plain}\033[0m"
    else
        systemctl start x-ui
        sleep 2
        check_status
        if [[ $? == 0 ]]; then
            echo -e "\033[1m${green}X-UI COMEÇOU COM SUCESSO${plain}\033[0m"
        else
            echo -e "\033[1m${red}O PAINEL NÃO CONSEGUIU INICIAR. PODE DEBERSE A QUE TARDÓ MAIS DE DOIS SEGUNDOS EM INICIAR. VERIFIQUE A INFORMAÇÃO DE REGISTRO MAIS TARDE.${plain}\033[0m"
        fi
    fi

    if [[ $# == 0 ]]; then
        before_show_menu
    fi
}

stop() {
    check_status
    if [[ $? == 1 ]]; then
        echo ""
        echo -e "\033[1m${green}JÁ ESTA PARADO${plain}\033[0m"
    else
        systemctl stop x-ui
        sleep 2
        check_status
        if [[ $? == 1 ]]; then
            echo -e "\033[1m${green}X-UI / XRAY PARADO COM SUCESSO${plain}\033[0m"
        else
            echo -e "\033[1m${red}NÃO FOI POSSÍVEL PARAR${plain}\033[0m"
        fi
    fi

    if [[ $# == 0 ]]; then
        before_show_menu
    fi
}

restart() {
    systemctl restart x-ui
    sleep 2
    check_status
    if [[ $? == 0 ]]; then
        echo -e "\033[1m${green}X-UI E XRAY REINCIADO COM SUCESSO${plain}\033[0m"
    else
        echo -e "\033[1m${red}FALHA AO REINICIAR X-UI${plain}\033[0m"
    fi
    if [[ $# == 0 ]]; then
        before_show_menu
    fi
}

status() {
    systemctl status x-ui -l
    if [[ $# == 0 ]]; then
        before_show_menu
    fi
}

enable() {
    systemctl enable x-ui
    if [[ $? == 0 ]]; then
        echo -e "\033[1m${green}INICIALIZAÇÃO AUTOMÁTICA DE X-UI ATIVADO${plain}\033[0m"
    else
        echo -e "\033[1m${red}X-UI ERRO AO ATIVAR INÍCIO AUTOMÁTICO${plain}\033[0m"
    fi

    if [[ $# == 0 ]]; then
        before_show_menu
    fi
}

disable() {
    systemctl disable x-ui
    if [[ $? == 0 ]]; then
        echo -e "\033[1m${green}INICIALIZAÇÃO AUTOMÁTICA DE X-UI DESATIVADO${plain}\033[0m"
    else
        echo -e "\033[1m${red}ERRO AO DESCATIVAR INICIALIZAÇÃO AUTOMÁTICA${plain}\033[0m"
    fi

    if [[ $# == 0 ]]; then
        before_show_menu
    fi
}

show_log() {
    journalctl -u x-ui.service -e --no-pager -f
    if [[ $# == 0 ]]; then
        before_show_menu
    fi
}

migrate_v2_ui() {
    /usr/local/x-ui/x-ui v2-ui

    before_show_menu
}

install_bbr() {
    # temporary workaround for installing bbr
    bash <(curl -L -s https://raw.githubusercontent.com/teddysun/across/master/bbr.sh)
    echo ""
    before_show_menu
}

update_shell() {
    wget -O /usr/bin/x-ui -N --no-check-certificate https://github.com/vaxilu/x-ui/raw/master/x-ui.sh
    if [[ $? != 0 ]]; then
        echo ""
        echo -e "\033[1m${red}ERRO AO ENLAZAR COM GITHUB${plain}\033[0m"
        before_show_menu
    else
        chmod +x /usr/bin/x-ui
        echo -e "\033[1m${green}A SEQUÊNCIA DE COMANDOS DE ATUALIZAÇÃO SE REALIZÓ COM SUCESSO.\n VOLTE A EXECUTAR A SEQUÊNCIA DE COMANDOS.${plain}\033[0m" && exit 0
    fi
}

# 0: running, 1: not running, 2: not installed
check_status() {
    if [[ ! -f /etc/systemd/system/x-ui.service ]]; then
        return 2
    fi
    temp=$(systemctl status x-ui | grep Active | awk '{print $3}' | cut -d "(" -f2 | cut -d ")" -f1)
    if [[ x"${temp}" == x"running" ]]; then
        return 0
    else
        return 1
    fi
}

check_enabled() {
    temp=$(systemctl is-enabled x-ui)
    if [[ x"${temp}" == x"enabled" ]]; then
        return 0
    else
        return 1;
    fi
}

check_uninstall() {
    check_status
    if [[ $? != 2 ]]; then
        echo ""
        echo -e "\033[1m${red}O PAINEL FOI INSTALADO, NÃO REPITA A INSTALAÇÃO${plain}\033[0m"
        if [[ $# == 0 ]]; then
            before_show_menu
        fi
        return 1
    else
        return 0
    fi
}

check_install() {
    check_status
    if [[ $? == 2 ]]; then
        echo ""
        echo -e "\033[1m${red}PRIMEIRO INSTALE O PAINEL ${plain}\033[0m"
        if [[ $# == 0 ]]; then
            before_show_menu
        fi
        return 1
    else
        return 0
    fi
}

show_status() {
    check_status
    case $? in
        0)
            echo -e "\033[1mESTADO DO PAINEL: ${green} EXECUTANDO ${plain}\033[0m"
            show_enable_status
            ;;
        1)
            echo -e "\033[1mESTADO DO PAINEL: ${yellow}NÃO EXECUTADO ${plain}\033[0m"
            show_enable_status
            ;;
        2)
            echo -e "\033[1mESTADO DO PAINEL: ${red}NÃO INSTALAO${plain}\033[0m"
    esac
    show_xray_status
}

show_enable_status() {
    check_enabled
    if [[ $? == 0 ]]; then
        echo -e "\033[1mINICIALIZAÇÃO AUTOMÁTICA: ${green}SIM${plain}\033[0m"
    else
        echo -e "\033[1mINICIALIZAÇÃO AUTOMÁTICA: ${red}NÃO${plain}\033[0m"
    fi
}

check_xray_status() {
    count=$(ps -ef | grep "xray-linux" | grep -v "grep" | wc -l)
    if [[ count -ne 0 ]]; then
        return 0
    else
        return 1
    fi
}

show_xray_status() {
    check_xray_status
    if [[ $? == 0 ]]; then
        echo -e "\033[1mXRAY ESTADO: ${green}EXECUTANDO${plain}\033[0m"
    else
        echo -e "\033[1mXRAY ESTADO: ${red}NÃO EXECUTADO${plain}\033[0m"
    fi
}

show_usage() {
    title "OPÇÕES DISPONÍVEIS DE X-UI WEB (TRADUÇÃO ADMCGH 2024)"
    msg -bar3
    echo $'\033[1m'"X-UI              - MENU DE GERENCIAMENTO DE TELA (MAIS FUNÇÕES)"$'\033[0m'
    echo $'\033[1m'"X-UI              - MENU DE GERENCIAMENTO DE TELA (MAIS FUNÇÕES)"$'\033[0m'
    echo $'\033[1m'"X-UI START        - INICIE O PAINEL X-UI"$'\033[0m'
    echo $'\033[1m'"X-UI STOP         - PARAR O PAINEL X-UI"$'\033[0m'
    echo $'\033[1m'"X-UI REINICIAR      - REINICIE O PAINEL X-UI"$'\033[0m'
    echo $'\033[1m'"X-UI STATUS       - VER O ESTADO DE X-UI"$'\033[0m'
    echo $'\033[1m'"X-UI ATIVAR       - EXECUTAR AUTOMATICAMENTE AO INICIALIZAÇÃO"$'\033[0m'
    echo $'\033[1m'"X-UI DISABLE      - DESATIVAR EXECUTAR AUTOMATICAMENTE AO INICIALIZAÇÃO "$'\033[0m'
    echo $'\033[1m'"X-UI LOG          - VER REGISTRO X-UI"$'\033[0m'
    echo $'\033[1m'"X-UI ATUALIZAÇÃO       - ATUALIZAR O PAINEL X-UI"$'\033[0m'
    echo $'\033[1m'"X-UI INSTALAR      - INSTALAR O PAINEL X-UI"$'\033[0m'
    echo $'\033[1m'"X-UI UNINSTALL    - DESINSTALAR O PAINEL X-UI"$'\033[0m'
    msg -bar3
}

show_menu() {
msg -bar3
print_center -verm2 'MENU PRINCIPAL DE X-UI WEB (ADMGH)'
echo -e "\033[1;35m [${cor[2]}01\033[1;35m]\033[1;33m ${flech}${cor[3]}INSTALAR X-UI WEB\033[0m"
echo -e "\033[1;35m [${cor[2]}02\033[1;35m]\033[1;33m ${flech}${cor[3]}ATUALIZAR X-UI WEB (BORRA ESTA TRADUÇÃO)\033[0m"
echo -e "\033[1;35m [${cor[2]}03\033[1;35m]\033[1;33m ${flech}${cor[3]}DESINSTALAR X-UI WEB\033[0m"
msg -bar3
echo -e "\033[1;35m [${cor[2]}04\033[1;35m]\033[1;33m ${flech}${cor[3]}REDEFINIR USUÁRIO E SENHA DE ACESSO\033[0m"
echo -e "\033[1;35m [${cor[2]}05\033[1;35m]\033[1;33m ${flech}${cor[3]}REDEFINIR CONFIG DO PAINEL\033[0m"
echo -e "\033[1;35m [${cor[2]}06\033[1;35m]\033[1;33m ${flech}${cor[3]}ALTERAR PORTA DO PAINEL\033[0m"
msg -bar3
echo -e "\033[1;35m [${cor[2]}07\033[1;35m]\033[1;33m ${flech}${cor[3]}INICIAR SERVIÇO X-UI\033[0m"
echo -e "\033[1;35m [${cor[2]}08\033[1;35m]\033[1;33m ${flech}${cor[3]}PARAR SERVIÇO X-UI\033[0m"
echo -e "\033[1;35m [${cor[2]}09\033[1;35m]\033[1;33m ${flech}${cor[3]}REINICIAR SERVIÇO X-UI\033[0m"
echo -e "\033[1;35m [${cor[2]}10\033[1;35m]\033[1;33m ${flech}${cor[3]}VER ESTADO DO SERVIÇO\033[0m"
echo -e "\033[1;35m [${cor[2]}11\033[1;35m]\033[1;33m ${flech}${cor[3]}VER REGISTRO X-UI\033[0m"
msg -bar3
echo -e "\033[1;35m [${cor[2]}12\033[1;35m]\033[1;33m ${flech}${cor[3]}ATIVAR REINÍCIO AUTOMÁTICO\033[0m"
echo -e "\033[1;35m [${cor[2]}13\033[1;35m]\033[1;33m ${flech}${cor[3]}DESATIVAR REINÍCIO AUTOMÁTICO\033[0m"
echo -e "\033[1;35m [${cor[2]}14\033[1;35m]\033[1;33m ${flech}${cor[3]}INSTALAÇÃO DE BBR (NÃO RECOMENDADO)\033[0m"
msg -bar3
echo -e "\033[1;35m [${cor[2]}0\033[1;35m]\033[1;33m ${flech}${cor[3]} SAIR\033[0m"
msg -bar3
show_status
echo && read -p $'\033[1m'"DIGITE DO [0-14]: "$'\033[0m' num
    [[ "${num}" =~ ^0[0-9]$ ]] && num="${num#0}"
    case "${num}" in
        0) exit 0
        ;;
        1) check_uninstall && install
        ;;
        2) check_install && update
        ;;
        3) check_install && uninstall
        ;;
        4) check_install && reset_user
        ;;
        5) check_install && reset_config
        ;;
        6) check_install && set_port
        ;;
        7) check_install && start
        ;;
        8) check_install && stop
        ;;
        9) check_install && restart
        ;;
        10) check_install && status
        ;;
        11) check_install && show_log
        ;;
        12) check_install && enable
        ;;
        13) check_install && disable
        ;;
        14) install_bbr
        ;;
        *) echo -e "\033[1m${red}OPÇÕES ENTRE [0-14]${plain}\033[0m"
        ;;
    esac
}


if [[ $# > 0 ]]; then
    case $1 in
        "start") check_install 0 && start 0
        ;;
        "stop") check_install 0 && stop 0
        ;;
        "restart") check_install 0 && restart 0
        ;;
        "status") check_install 0 && status 0
        ;;
        "enable") check_install 0 && enable 0
        ;;
        "disable") check_install 0 && disable 0
        ;;
        "log") check_install 0 && show_log 0
        ;;
        "v2-ui") check_install 0 && migrate_v2_ui 0
        ;;
        "update") check_install 0 && update 0
        ;;
        "install") check_uninstall 0 && install 0
        ;;
        "uninstall") check_install 0 && uninstall 0
        ;;
        *) show_usage
    esac
else
    show_menu
fi
