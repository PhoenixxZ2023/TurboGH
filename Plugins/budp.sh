#01/06/2022
# UPDATE 01/09/2023
#By @ChumoGH|Plus

function chekKEY {
    return 0
}
[[ -d /etc/ADMcgh ]] || mkdir /etc/ADMcgh
[[ -d /etc/ADMcgh/bin ]] || mkdir /etc/ADMcgh/bin 
[[ -e /bin/ejecutar/msg ]] && source /bin/ejecutar/msg || source <(curl -sSL https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/styles/styles.cpp)

function roleta() {
work=$1
	sleep 1
	helice() {
		${work} >/dev/null 2>&1 &
		tput civis
		while [ -d /proc/$! ]; do
			for i in / - \\ \|; do
				sleep .1
				echo -ne "\e[1D$i"
			done
		done
		tput cnorm
	}
	echo -ne "\033[1;37mPROCURANDO BINÁRIO \033[1;32mBADVPN \033[1;37mE \033[1;32mSWAP\033[1;32m.\033[1;33m.\033[1;31m. \033[1;33m\033[0m"
	helice
	echo -e "\033[1m\e[1DOK\033[0m"
}



BadVPN () {
pid_badvpn=$(ps x | grep badvpn | grep -v grep | awk '{print $1}')
unset bot_ini
if [ "$pid_badvpn" = "" ]; then
msg -ama " FUNÇÃO REDISEÑADA HABILITARA A PORTA 7300 EM BADVPN-UDP"
msg -ama "  ADICIONAL APERTURARENOS O 7200 PARA UM DUAL CHANNEL"
msg -ama "        PROCURA ALTERNAR AS PORTAS NAS APPS"
msg -ama "   PARA UMA EXPERIENCIA LIGERA E SEM CORTES DE LLAMADAS"
msg -bar3 
roleta 'apt-get install toilet -y'
    if [[ ! -e /bin/badvpn-udpgw ]]; then
	echo -ne "\033[1m	    BAIXANDO BINÁRIO UDP V2..\033[0m"
  [[ $(uname -m 2> /dev/null) != x86_64 ]] && {
  #chekKEY &> /dev/null 2>&1
  #if wget -O /bin/badvpn-udpgw https://github.com/ChumoGH/ScriptCGH/raw/main/HTools/BadVPN/badvpn-udpgw &>/dev/null ; then
  if wget -O /bin/badvpn-udpgw https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/aarch64/badvpn-udpgw &>/dev/null ; then
  chmod 777 /bin/badvpn-udpgw
  msg -verd "[OK]"  
  else    
  msg -verm "[FALHA]"
  msg -bar3    
  msg -ama "NÃO FOI POSSÍVEL BAIXAR O BINÁRIO"
  msg -verm "INSTALAÇÃO CANCELADA"
  read -p $'\033[1m'"ENTER PARA CONTINUAR"$'\033[0m'
  exit 0    
  fi
  } || {   
  #chekKEY &> /dev/null 2>&1
  #if wget -O /bin/badvpn-udpgw https://github.com/ChumoGH/ScriptCGH/raw/main/HTools/BadVPN/badvpn-udpgw-plus &>/dev/null ; then
  if wget -O /bin/badvpn-udpgw https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/x86_64/badvpn-udpgw &>/dev/null ; then
  chmod 777 /bin/badvpn-udpgw
  msg -verd "[OK]"    
  else    
  msg -verm "[FALHA]"
  msg -bar3    
  msg -ama "NÃO FOI POSSÍVEL BAIXAR O BINÁRIO"
  msg -verm "INSTALAÇÃO CANCELADA"
  read -p $'\033[1m'"ENTER PARA CONTINUAR"$'\033[0m'
  exit 0    
  fi
  }
	msg -ama "                   ATIVANDO BADVPN PLUS"
	msg -bar3
	tput cuu1 && tput dl1
	tput cuu1 && tput dl1
    fi
    (
	screen -dmS badvpn $(which badvpn-udpgw) --listen-addr 127.0.0.1:7300 --max-clients 1000 --max-connections-for-client 10 #--client-socket-sndbuf 10000
	screen -dmS badUDP72 $(which badvpn-udpgw) --listen-addr 127.0.0.1:7200 --max-clients 1000 --max-connections-for-client 10 #--client-socket-sndbuf 10000
#	screen -dmS badvpn $(which badvpn-udpgw) --listen-addr 127.0.0.1:7300 --max-clients 1000 --max-connections-for-client 10 
#	screen -dmS badUDP72 $(which badvpn-udpgw) --listen-addr 127.0.0.1:7200 --max-clients 1000 --max-connections-for-client 10 
	) || msg -ama "                ERRO AO ATIVAR BADVPN"
	sleep 2s 
	msg -bar3
    [[ ! -z $(ps x | grep badvpn | grep -v grep ) ]] && { 
	msg -verd "                  ATIVADO COM SUCESSO"
		msg -bar3
	echo -e "\033[1m  PREGUNTA PRÉVIA POR 15 SEGUNDOS !!!\033[0m"
	msg -bar3
	read -t 15 -p " $(echo -e "\033[1;97m INICIAR APÓS REINICIAR A VPS [S/N]: ")" -e -i "s" bot_ini
	msg -bar3
	tput cuu1 && tput dl1
	tput cuu1 && tput dl1
	tput cuu1 && tput dl1
	tput cuu1 && tput dl1
	tput cuu1 && tput dl1
		[[ $bot_ini = @(s|S|y|Y) ]] && {
	[[ $(grep -wc "badvpn" /bin/autoboot) = '0' ]] && {
						echo -e "\033[1m REACTICADOR DE BADVPN ATIVADO !! \033[0m" && sleep 2s
						tput cuu1 && tput dl1
						echo -e "netstat -tlpn | grep -w 7300 > /dev/null || {  screen -r -S 'badvpn' -X quit;  screen -dmS badvpn $(which badvpn-udpgw) --listen-addr 127.0.0.1:7300 --max-clients 1000 ; }" >>/bin/autoboot
						echo -e "netstat -tlpn | grep -w 7200 > /dev/null || {  screen -r -S 'badUDP72' -X quit;  screen -dmS badUDP72 $(which badvpn-udpgw) --listen-addr 127.0.0.1:7200 --max-clients 1000 ; }" >>/bin/autoboot
					} || {
						sed -i '/badvpn/d' /bin/autoboot
						echo -e "\033[1m REINÍCIO AUTOMÁTICO EM INATIVIDADE REATIVADO !! \033[0m" && sleep 2s
						tput cuu1 && tput dl1
						echo -e "netstat -tlpn | grep -w 7300 > /dev/null || {  screen -r -S 'badvpn' -X quit;  screen -dmS badvpn $(which badvpn-udpgw) --listen-addr 127.0.0.1:7300 --max-clients 1000 --max-connections-for-client 10; }" >>/bin/autoboot
						echo -e "netstat -tlpn | grep -w 7200 > /dev/null || {  screen -r -S 'badUDP72' -X quit;  screen -dmS badUDP72 $(which badvpn-udpgw) --listen-addr 127.0.0.1:7200 --max-clients 1000 --max-connections-for-client 10; }" >>/bin/autoboot
					}
	#-------------------------
} ||  sed -i '/badvpn-udpgw/d' /bin/autoboot
}

else
clear&&clear
msg -bar3
msg -ama "      ADMINISTRADOR BADVPN UDP | @CHUMOGH•PLUS"
msg -bar3
menu_func "AÑADIR 1+ PUERTO BadVPN $_pid" "$(msg -verm2 "PARAR BADVPN")" #"$(msg -ama "REINICIAR BADVPN")"
 echo -ne "$(msg -verd " [0]") $(msg -verm2 "=>>") " && msg -bra "\033[1;41m VOLTAR "
  msg -bar3
  opcion=$(selection_fun 2)  
  case $opcion in
  1)
msg -bar3 
msg -ama " FUNÇÃO EXPERIMENTAL ADICIONARÁ PORTA EM BADVPN-UDP"
#msg -ama "  ADICIONAL APERTURARENOS EL 7200 PARA UN DUAL CHANNEL"
#msg -ama "        MAXIMO DE 100 CONEXIONES POR CLIENTE"
msg -bar3 
read -p $'\033[1m'" DIGITE SUA PORTA PERSONALIZADO PARA BADVPN :"$'\033[0m' -e -i "7100" port
echo -e "\033[1m VERIFICANDO BADVPN \033[0m"
msg -bar3 
#screen -dmS badvpn$port /bin/badvpn-udpgw --listen-addr 127.0.0.1:${port} --max-clients 10000 --max-connections-for-client 10000 --client-socket-sndbuf 10000 && msg -ama "               BadVPN ACTIVADA CON EXITO"  || msg -ama "                Error al Activar BadVPN" 
screen -dmS badvpn$port /bin/badvpn-udpgw --listen-addr 127.0.0.1:${port} --max-clients 1000 --max-connections-for-client 10 && msg -ama "               BADVPN ATIVADA COM SUCESSO"  || msg -ama "                ERRO AO ATIVAR BADVPN"
echo -e "netstat -tlpn | grep -w ${port} > /dev/null || {  screen -r -S 'badvpn'$port -X quit;  screen -dmS badvpn $(which badvpn-udpgw) --listen-addr 127.0.0.1:${port} --max-clients 1000 --max-connections-for-client 10; }" >>/bin/autoboot
msg -bar3
return
  ;;
  2)
msg -ama "                DESATIVANDO BADVPN"
    msg -bar3
	kill -9 $(ps x | grep badvpn | grep -v grep | awk '{print $1'}) > /dev/null 2>&1
    killall badvpn-udpgw > /dev/null 2>&1
	sed -i '/badvpn/d' /bin/autoboot
	echo -e "\033[1m REINÍCIO AUTOMÁTICO EM INATIVIDADE EXCLUÍDO !! \033[0m" && sleep 2s
	tput cuu1 && tput dl1
    [[ ! "$(ps x | grep badvpn | grep -v grep | awk '{print $1}')" ]] && msg -ama "                APAGADO EXITOSAMENTE \n" || msg -verm "                ERROR AL DETENER BadVPN!! \n"
    unset pid_badvpn
	msg -bar3
return
  ;;
  3)exit;;
  0)exit;;
 esac   

	
fi
unset pid_badvpn
}

BadVPN

msg -bar3
clear&&clear
msg -bar3
toilet -f pagga "ChumoGH-UDP" | lolcat
msg -bar3
print_center -verd  "ATIVADO COM SUCESSO"
msg -bar3


return


