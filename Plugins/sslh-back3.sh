#!/bin/bash

[[ -e /bin/ejecutar/msg ]] && source /bin/ejecutar/msg

#DIRECTORIOS mkdir-touch

dir_base () {
[[ -e $dir_ports ]] || {
	touch $dir_ports
	chmod 777 $dir_ports
}
[[ -d $dir_bases/ports-sslh ]] || {
	mkdir $dir_bases/ports-sslh
}
[[ -e $DIR_INFO ]] || {
	     echo > $DIR_INFO
		 chmod 777 $DIR_INFO
}
}
back_menu(){
     msg -bar3
     read -p "$(echo -e "${morado}Enter Para Continuar${cierre}")" enter
     menu_sslh
}
t_port () {
t_node=$(lsof -V -i tcp -P -n | grep -v "ESTABLISHED" |grep -v "COMMAND" | grep "LISTEN")
while read port_t; do
test1=$(echo $port_t | awk '{print $1}') && test2=$(echo $port_t | awk '{print $9}' | awk -F ":" '{print $2}')
[[ "$(echo -e $nodet|grep "$test1 $test2")" ]] || nodet+="$test1 $test2\n"
done <<< "$t_node"
i=1
echo -e "$nodet"
}
#REGLAS SSLH
reglas_sslh () {
local _ps=$(ps x)
local _netCAT="$(netstat -tunlp)"
local _config="--ssh 127.0.0.1:$(echo -e "${_netCAT}" | awk '/ssh/ && /0.0.0.0:/ {print substr($4, 9)}') "
[[ ! -z $(echo -e "${_ps}" | grep stunnel) ]] && _config+="--ssl 127.0.0.1:$(echo -e "${_netCAT}" | awk '/stunnel*/ && /0.0.0.0:/ {print substr($4, 9)}' | head -1) "
[[ ! -z $(echo -e "${_ps}" | grep PDirect) ]] && _config+="--http 127.0.0.1:$(echo -e "${_netCAT}" | awk '/python/ && /0.0.0.0:/ {print substr($4, 9)}' | head -1) " || {
[[ -e "/etc/default/dropbear" ]] && _config+="--http 127.0.0.1:$(echo -e "${_netCAT}" | awk '/dropbear/ && /0.0.0.0:/ {print substr($4, 9)}' | head -1) "
}
[[ ! -z $(echo -e "${_ps}" | grep openvpn) ]] && _config+="--openvpn 127.0.0.1:$(echo -e "${_netCAT}" | awk '/openvpn/ && /0.0.0.0:/ {print substr($4, 9)}' | head -1) "
#[[ ! -z $(echo -e "${_ps}" | grep openvpn) ]] && _config+="--openvpn 127.0.0.1:$(echo -e "${_netCAT}" | awk '/openvpn/ && /0.0.0.0:/ {print substr($4, 9)}' | head -1) " || pthttp=''
DEBIAN_FRONTEND=noninteractive apt-get -y install sslh 1> /dev/null 2> /dev/null
echo -e "\033[1m DIGITE UMA PORTA LIVRE, PARA ATIVAR SSLH\n\033[0m"
read -p $'\033[1m'" DIGITE A PORTA PRINCIPAL SSLH : "$'\033[0m' psshl
[[ -z ${psshl} ]] && return 1
#echo -e "#Modo autónomo\n\nRUN=yes\nDAEMON=/usr/sbin/sslh\n\nDAEMON_OPTS='--user sslh --listen 0.0.0.0:$psshl --ssh 127.0.0.1:22 ${_config} --pidfile /var/run/sslh/sslh.pid'" > /etc/default/sslh
cat <<EOF > /etc/default/sslh
#Modo autónomo
RUN=yes
DAEMON=/usr/sbin/sslh
DAEMON_OPTS="--user sslh --listen 0.0.0.0:${psshl} ${_config} --pidfile /var/run/sslh/sslh.pid"
EOF
systemctl daemon-reload &>/dev/null
_sleepColor '' 'systemctl enable sslh'
systemctl daemon-reload &>/dev/null
service sslh start &>/dev/null
systemctl restart sslh &>/dev/null
echo -ne "\033[1m ${azul} INICIANDO SERVIÇO MULTIPLEXOR SSLH${cierre}\033[0m"
## echo -e "#Modo autónomo\n\nRUN=yes\n\nDAEMON=/usr/sbin/sslh\n\nDAEMON_OPTS='--user sslh --listen 0.0.0.0:3128 --ssh  0.0.0.0:22 --ssl  0.0.0.0:$ptssl --http  0.0.0.0:80 --openvpn 127.0.0.1:$ptvpn --pidfile /var/run/sslh/sslh.pid'" >/etc/default/sslh 
[[ $(ps aux | grep -v grep | grep sslh) ]] && echo -e "\033[1m ${verde} EXITOSO ${cierre}\033[0m" || echo -e "\033[1m${rojo} FALLIDO ${cierre}\033[0m"
}

cabe(){
    msg -bar3
    echo -e "\033[1m${blanco}❗️ PROTOCOLOS RECONOCIDOS ${azul}SSL, HTTPS, OPENVPN, ${cierre}\033[0m"
    echo -e "\033[1m${blanco}❗️ ${azul}OPENCONNECT, HTTP, SSLH; SSH,${cierre} ${blanco}SIM SEU SERVIÇO É  ${cierre}\033[0m"
    echo -e "\033[1m${blanco}❗️ DIFERENTE POR FAVOR EM NOME ESTABLEZCA ${guinda}ANYPROT ${cierre}\033[0m"
    msg -bar3
    echo -e "\033[1m${blanco}#     ${amarillo} SCRIPT CRIADO POR @CHUMOGH      ${blanco}#${cierre}\033[0m"
    msg -bar3
}

capturar_servicio(){
    echo -e "\033[1m${azul}DIGITE O NOME DE SERVIÇO QUE DE DESEJA ADICIONAR${cierre}\033[0m"
    msg -bar3
    read -p "$(echo -e "${amarillo}ESCRIBE: ${cierre}")" -e -i anyprot service
}

capturar_puerto(){
    msg -bar3
    echo -e "\033[1m${blanco}DIGITE A NOVA PORTA A ADICIONAR ${cierre}\033[0m"
    msg -bar3
    read -p "$(echo -e "${amarillo}INGRESA: ${cierre}")" puerto_i
    if [[ $(t_port| grep "$puerto_i") ]]; then
    echo
    else
    msg -bar3
    echo -e "\033[1m${guinda}⚠️ A PORTA ${blanco} ${puerto_i} ${guinda}NÃO EXISTE ${cierre}\033[0m"
    echo -e "\033[1m${guinda}⚠️ USE PORTAS EXISTENTES ${cierre}\033[0m"
    msg -bar3
    capturar_puerto
    fi
    if [ -f $dir_puertos/$puerto_i ]; then 
        msg -bar3
                echo -e "\033[1m${guinda}⚠️ A PORTA ${blanco} ${puerto_i} ${guinda}JÁ SE ENCONTRA EM USO ${cierre}\033[0m"
                echo -e "\033[1m${guinda}⚠️ TENTE COM OUTRA PORTA ${cierre}\033[0m"
        capturar_puerto
    else
        msg -bar3
		local NEW_OPTIONS=" --anyport 127.0.0.1:${puerto_i} "
		sed -E -i "s/(--pidfile [^ ]+)/$NEW_OPTIONS \1/" "$CONFIG_FILE"
        echo -e "\033[1m${blanco}REGISTRO EXITOSO !! ${cierre}\033[0m"
        msg -bar3
		return 0
    fi
    touch $dir_puertos/$puerto_i
}

instalar_sslh(){
    #dir_base
    reglas_sslh
    if [ $? -eq 0 ]; then
    msg -bar3
    echo -e "\033[1m${blanco}ACTUALMETE ESTA ATIVADO O SERVIÇO OPENSSH ${cierre}\033[0m"
    echo -e "\033[1m${blanco}AGREGUE MAIS SERVIÇO NO MENU ${melon}SSLH - MULTIPLEXOR ${cierre}\033[0m"
    service sslh start
    msg -bar3
    else
    msg -bar3
    echo -e "\033[1m${rojo}⚠️ ERRO INESPERADO, POR FAVOR REVISE SEUS SERVIÇOS${cierre}\033[0m"
    echo -e "\033[1m${rojo}⚠️ E VOLTE A INTERNTARLO ${cierre}\033[0m"
    msg -bar3
    service sslh start
    fi
    back_menu
}

agregar_servicos(){
    msg -bar3
    capturar_servicio
    capturar_puerto
    if [ $? -eq 0 ]; then
    echo -e "\033[1m${blanco}SERVIÇO  ${verde}${service_f}${cierre} ${blanco}ADICIONADO COM SUCESSO ${cierre}\033[0m"
    echo -e "\033[1m${blanco}AGREGUE MAIS SERVIÇO NO MENU ${melon}SSLH - MULTIPLEXOR ${cierre}\033[0m"
    service sslh start
    else
    echo -e "\033[1m${rojo}⚠️ ERRO INESPERADO, POR FAVOR REVISE SEUS SERVIÇOS${cierre}\033[0m"
    echo -e "\033[1m${rojo}⚠️ E VOLTE A INTERNTARLO ${cierre}\033[0m"
    fi
    echo -e "${blanco}${service}          ${guinda}${puerto_i}${cierre}" >> $DIR_INFO
    echo -e "${puerto_i}" >> $dir_ports
    service sslh restart
    back_menu
}

eliminar_servicio(){
    unset service
    unset puerto_i
    msg -bar3
    cat $DIR_INFO | awk -v OFS='\t\t' '{print $1,$2}'
    msg -bar3
    echo -e "\033[1m${azul}DIGITE O NOME DE SERVIÇO QUE DE DESEJA EXCLUIR${cierre}\033[0m"
    msg -bar3
    read -p "$(echo -e "${amarillo}ingrese: ${cierre}")" -e -i anyprot service
    echo -e "\033[1m${azul}DIGITE O NÚMERO DE PORTA QUE DE DESEJA EXCLUIR${cierre}\033[0m"
    msg -bar3
    read -p "$(echo -e "${amarillo}ingrese: ${cierre}")" puerto_i
    rm_service="--$service 127.0.0.1:$puerto_i"
    sed -i "s;$rm_service;proto;g" $CONFIG_FILE
    sed -i 's/proto//g' $CONFIG_FILE
    grep -Ev "$puerto_i" $DIR_INFO > temp
    mv -f temp $DIR_INFO
    service sslh restart
    rm -rf temp
    rm -rf $dir_puertos/$puerto_i
    back_menu
}

informacion_puertos(){
    echo -e "\033[1m${verde}SERVIÇO   ${blanco}/    ${verde}PORTA${cierre}\033[0m"
    msg -bar3
    cat $DIR_INFO | awk -v OFS='\t\t' '{print $1,$2}'
    msg -bar3
    back_menu
}

desinstalar(){
    service sslh stop
    rm -rf $DIR_INFO
    rm -rf $dir_ports
    rm -rf $CONFIG_FILE
    rm -rf $dir_base
    rm -rf $dir_service
    rm -rf $arch_serv
    rm -rf $dir_puertos
    apt purge sslh -y 
}

menu_sslh(){
sslh_onoff=`if netstat -tunlp |grep sslh 1> /dev/null 2> /dev/null; then
echo -e "\033[1;32m🟢"
else
echo -e "\033[1;31m🔴"
fi`
clear
cabe
echo -e "\033[1m ${morado} ESTADO DO SERVIÇO: ${blanco}>${cierre} ${guinda}SSLH: $sslh_onoff  ${cierre}\033[0m"
msg -bar3
echo -e " \033[1;35m [\033[1;36m1\033[1;35m]\033[1;31m ${flech} ${cor[3]}INSTALAR SERVIÇO \033[0m"
echo -e " \033[1;35m [\033[1;36m2\033[1;35m]\033[1;31m ${flech} ${cor[3]}ADICIONAR PORTAS\033[0m"
echo -e " \033[1;35m [\033[1;36m3\033[1;35m]\033[1;31m ${flech} ${cor[3]}EXCLUIR SERVIÇOS/PORTAS\033[0m"
echo -e " \033[1;35m [\033[1;36m4\033[1;35m]\033[1;31m ${flech} ${cor[3]}INFORMAÇÃO DE PORTAS\033[0m"
echo -e " \033[1;35m [\033[1;36m5\033[1;35m]\033[1;31m ${flech} ${cor[3]}DESINSTALAR SSLH MULTIPLEXOR\033[0m"
msg -bar3
echo -e " \033[1;35m [\033[1;36m0\033[1;35m]\033[1;31m ${flech} $(msg -bra "\033[1;41m[ VOLTAR ]\e[0m")"
msg -bar3
selection=$(selection_fun 5)
case ${selection} in
	1)instalar_sslh ;;
	2)agregar_servicos ;;
    3)eliminar_servicio ;;
    4)informacion_puertos ;;
    5)desinstalar ;;
	0)return;;
	*)
	echo -e "\033[1m${rojo} POR FAVOR SELECIONE DO [0-5]${cierre}\033[0m"
	;;
esac
}
menu_sslh