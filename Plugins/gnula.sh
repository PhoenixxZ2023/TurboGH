#!/bin/bash
#!/bin/sh
#Autor: Henry Chumo 
#Alias : ChumoGH
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games/

# Umbral de capacidad libre en gigabytes (ajÃºstalo segÃºn tus necesidades)
umbral=10

# Verificar la capacidad libre en el disco principal
capacidad_libre=$(df -BG / | awk 'NR==2 {print $4}' | sed 's/G//')

# Comprobar si la capacidad libre es menor que el umbral
if [ "$capacidad_libre" -lt "$umbral" ]; then
    echo $'\033[1m'"A CAPACIDAD LIVRE NO DISCO É BAJA. INICIANDO A LIMPEZA..."$'\033[0m'

    # Comandos de limpieza (puedes personalizarlos segÃºn tus necesidades)
	sudo find /var/log -type f -name "*.log" -exec rm -f {} \;
	sudo journalctl --vacuum-size=100M   &>/dev/null # Limita el tamaÃ±o de los logs del sistema
	sudo find /etc -name "*.*~" -exec rm -f {} \;   # Elimina archivos de configuraciÃ³n antiguos
	sudo rm -rf /var/cache/apt/archives/* &>/dev/null
	echo '@ChumoGH ' > /var/log/auth.log
	systemctl restart rsyslog.service
    echo $'\033[1m'"LIMPEZA CONCLUÍDA."$'\033[0m'
	
else
    echo $'\033[1m'"A CAPACIDAD LIVRE NO DISCO É SUFICIENTE. NÃO É NECESSÁRIO LIMPAR."$'\033[0m'
fi

rm -rf /usr/.work
echo -e "\033[1m CLEAN LOGS CORREÇÃO \033[0m"
#echo > /var/log/auth.log
#killall rsyslog
#systemctl restart rsyslog.service
#clear&&clear
rm -f /root/cron
_puertas() {
    unset portas
    portas_var=$(lsof -V -i tcp -P -n | grep -v "ESTABLISHED" | grep -v "COMMAND" | grep "LISTEN")
    while read port; do
      var1=$(echo $port | awk '{print $1}') && var2=$(echo $port | awk '{print $9}' | awk -F ":" '{print $2}')
      [[ "$(echo -e $portas | grep "$var1 $var2")" ]] || portas+="$var1 $var2\n"
    done <<<"$portas_var"
    i=1
    echo -e "$portas"
}

source /bin/ejecutar/msg

function chekKEY { return 0; }


reiniciar_ser () {
local hora=$(printf '%(%H:%M:%S)T') 
local fecha=$(printf '%(%D)T')
echo "========================================"
echo $'\033[1m'" DATA : ${fecha} | HORA : ${hora}"$'\033[0m'
echo "========================================"
screen -wipe &>/dev/null
echo 3 > /proc/sys/vm/drop_caches 1> /dev/null 2> /dev/null
sysctl -w vm.drop_caches=3 1> /dev/null 2> /dev/null
swapoff -a && swapon -a 1> /dev/null 2> /dev/null
echo 3 > /proc/sys/vm/drop_caches
sysctl -w vm.drop_caches=3 > /dev/null 2>&1
##
echo ""
echo -ne " \033[1;31m[ ! ] SERVIÇOS AUTOREBOOT REINICIAR CORREÇÃO\033[0m"
killall $(cat /bin/autoboot| grep -w screen |awk '{print $20}') &>/dev/null
/bin/autoboot &>/dev/null && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
echo -e " \033[1;31m[ ! ] SERVIÇOS BADVPN UDP REINICIAR \033[0m"
[[ -e /etc/systemd/system/badvpn.service ]] && { 
systemctl restart badvpn.service > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
} || {
portasx="$(ps x | grep badvpn | grep -v grep | grep -v SCREEN | cut -d ":" -f3 | awk '{print $1'})"
killall badvpn-udpgw 1> /dev/null 2> /dev/null
kill -9 $(ps x | grep badvpn | grep -v grep | grep -v SCREEN | cut -d ":" -f1 | awk '{print $1'}) &>/dev/null
totalporta=($portasx)
    unset PORT
    for ((i = 0; i < ${#totalporta[@]}; i++)); do
      [[ $(_puertas | grep "${totalporta[$i]}") = "" ]] && {
        echo -ne " \033[1;33m BADVPN:\033[1;32m ${totalporta[$i]}\033[0m"
        PORT+="${totalporta[$i]}\n"
        screen -dmS badvpn $(which badvpn-udpgw) --listen-addr 127.0.0.1:${totalporta[$i]} --max-clients 1000 --max-connections-for-client 10 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
      } || {
        echo -e "\033[1;33m PORTA ESCOJIDO:\033[1;31m ${totalporta[$i]} FALHA\033[0m"
      }
    done
} || echo -e "\033[1;31m [ SERVIÇO NÃO INSTALAR ]\033[0m"
#killall /etc/adm-lite/slow/dnsi/dns-server > /dev/null 2>&1
echo -ne " \033[1;31m[ ! ] SERVIÇOS SSH REINICIAR\033[0m"
service dropbear stop > /dev/null 2>&1
service ssh restart > /dev/null 2>&1
[[ -e /etc/init.d/ssh ]] && /etc/init.d/ssh restart > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS DROPBEAR REINICIAR\033[0m"
service dropbear restart > /dev/null 2>&1
[[ -e /etc/init.d/dropbear ]] && /etc/init.d/dropbear restart > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS UDPSERVER REINICIAR\033[0m"
ip_nat=$(ip -4 addr | grep inet | grep -vE '127(\.[0-9]{1,3}){3}' | cut -d '/' -f 1 | grep -oE '[0-9]{1,3}(\.[0-9]{1,3}){3}' | sed -n 1p)
interfas=$(ip -4 addr | grep inet | grep -vE '127(\.[0-9]{1,3}){3}'|grep "$ip_nat"|awk {'print $NF'})
[[ -e /usr/bin/udpServer ]] && {
screen -ls | grep UDPserver | cut -d. -f1 | awk '{print $1}' | xargs kill &>/dev/null
if screen -dmS UDPserver /usr/bin/udpServer -ip=$ip_publica -net=$interfas -mode=system &>/dev/null ; then
		echo -e "\033[1;32m [OK]\033[0m"
	else
		echo -e "\033[1;31m [FALHA]\033[0m"
fi
} || echo -e "\033[1;31m [ SERVIÇO NÃO INSTALAR ]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS UDPCUSTOM REINICIAR\033[0m"
systemctl restart udp-custom > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS ZIPVPN REINICIAR\033[0m"
systemctl restart zivpn > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
echo -e " \033[1;31m[ ! ] SERVIÇOS HYSTERIA 1 & 2 REINICIAR\033[0m"
[[ -e /etc/adm-lite/HYSTERIA/config.json ]] && {
systemctl restart hysteria.service > /dev/null 2>&1 && echo -e "\033[1m HISTERIA 1 \033[1;32m [OK]\033[0m"
} || echo -e "\033[1;31m [FALHA]\033[0m"
[[ -e /etc/adm-lite/HYSTERIA/data.yaml ]] && {
systemctl restart hysteria-server > /dev/null 2>&1 && echo -e "\033[1m HYSTERIA 2 \033[1;32m [OK]\033[0m"
} || echo -e "\033[1;31m [FALHA]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS stunnel4 REINICIAR\033[0m"
service stunnel4 restart > /dev/null 2>&1
systemctl restart stunnel > /dev/null 2>&1
[[ -e /etc/init.d/stunnel4 ]] && /etc/init.d/stunnel4 restart > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS stunnel5 REINICIAR\033[0m"
service stunnel5 restart > /dev/null 2>&1
systemctl restart stunnel5.service > /dev/null 2>&1
[[ -e /etc/init.d/stunnel5 ]] && systemctl restart stunnel5.service > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS V2RAY REINICIAR\033[0m"
[[ -e /etc/v2ray/config.json ]] && {
(
v2ray restart > /dev/null 2>&1 
service v2ray restart > /dev/null 2>&1
v2ray clean >/dev/null 2>&1 &
) && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
} || echo -e "\033[1;31m [ SERVIÇO NÃO INSTALAR ]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS XRAY REINICIAR\033[0m"
[[ -e /etc/xray/config.json ]] && {
(
xray restart > /dev/null 2>&1 
service xray restart > /dev/null 2>&1
xray clean >/dev/null 2>&1 &
) && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
} || echo -e "\033[1;31m [ SERVIÇO NÃO INSTALAR ]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS X-UI REINICIAR\033[0m"
[[ -e /usr/local/x-ui/bin/config.json ]] && { 
systemctl restart x-ui > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m"
} || echo -e "\033[1;31m [FALHA]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS TROJAN-GO REINICIAR IN \033[0m"
killall trojan &> /dev/null 2>&1
[[ -e /usr/local/etc/trojan/config.json ]] && {
[[ $(uname -m 2> /dev/null) != x86_64 ]] && {
echo -ne "\033[1;32m ARM X64 \033[0m" && (screen -dmS trojanserv trojan --config /usr/local/etc/trojan/config.json &) && echo "OK " || echo -e "\033[1;32mÃÂ FALHA\033[0m"
} || echo -ne "\033[1;32m X86-64 " && (screen -dmS trojanserv trojan /usr/local/etc/trojan/config.json -l /root/server.log &) && echo "OK " || echo -e "\033[1;32mÃÂ FALHA\033[0m"
} || echo -e "\033[1;31m [ SERVIÇO NÃO INSTALAR ]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS KEYGEN REINICIAR\033[0m"
[[ -e "$(which genon)" ]] && genon && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS SQUID REINICIAR\033[0m"
service squid restart > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS squid3 REINICIAR\033[0m"
service squid3 restart > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS apache2 REINICIAR\033[0m"
service apache2 restart > /dev/null 2>&1
[[ -e /etc/init.d/apache2 ]] && /etc/init.d/apache2 restart > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"

echo -ne " \033[1;31m[ ! ] SERVIÇOS NGINX REINICIAR\033[0m"
service nginx restart > /dev/null 2>&1
[[ -e /etc/init.d/nginx ]] && /etc/init.d/nginx restart > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS OPENVPN REINICIAR\033[0m"
service openvpn restart > /dev/null 2>&1
[[ -e /etc/init.d/openvpn ]] && /etc/init.d/openvpn restart > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS KEYGEN REINICIAR\033[0m"
killall http-server.sh &> /dev/null 2>&1
[[ -e /bin/http-server.sh ]] && screen -dmS generador /bin/http-server.sh -start > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
echo -ne " \033[1;31m[ ! ] SERVIÇOS fail2ban REINICIAR\033[0m"
( 
[[ -e /etc/init.d/ssh ]] && /etc/init.d/ssh restart
fail2ban-client -x stop && fail2ban-client -x start
) > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
return
}

[[ "$1" = "--menu" ]] && reiniciar_ser >> /root/ADMcgh.log || reiniciar_ser >> /root/ADMcgh.log
msg -bar3
print_center -verm2 "REINCIIOS COMPLETOS E PURGA DE BINARIOS"
msg -bar3
echo ""
echo -e "\033[1m LIBERANDO CARGAS E SCRIPTS!!!!\033[0m"
killall kswapd0 > /dev/null 2>&1
killall systemd-journald > /dev/null 2>&1
killall tcpdump > /dev/null 2>&1
killall ksoftirqd > /dev/null 2>&1
killall menu > /dev/null 2>&1