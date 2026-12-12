#!/bin/bash
#
[[ -e /bin/ejecutar/msg ]] && source /bin/ejecutar/msg || [[ -e /bin/ejecutar/msg ]] && source /bin/ejecutar/msg || source <(curl -fsSL https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/styles/styles.cpp 2>/dev/null)

clear&&clear
SCPinst="/etc/adm-lite"&& [[ ! -d ${SCPinst} ]] && exit 
declare -A cor=( 
[0]="\033[1;37m" 
[1]="\033[1;34m" 
[2]="\033[1;31m" 
[3]="\033[1;33m" 
[4]="\033[1;32m" 
[5]="\e[1;36m" )  

mportas () {
unset portas
portas_var=$(lsof -V -i tcp -P -n | grep -v "ESTABLISHED" |grep -v "COMMAND" | grep "LISTEN") 
while read port; do 
var1=$(echo $port | awk '{print $1}') && var2=$(echo $port | awk '{print $9}' | awk -F ":" '{print $2}') 
[[ "$(echo -e $portas|grep "$var1 $var2")" ]] || portas+="$var1 $var2\n" 
done <<< "$portas_var" 
i=1 
echo -e "$portas" 
}  

fun_bar () { 
comando="$1"  _=$( $comando > /dev/null 2>&1 ) & > /dev/null 
pid=$! 
while [[ -d /proc/$pid ]]; do 
echo -ne " \033[1;33m["    
for((i=0; i<20; i++)); do    
echo -ne "\033[1;31m##"    
sleep 0.5    
done 
echo -ne "\033[1;33m]" 
sleep 1s 
echo tput cuu1 tput dl1 
done 
echo -e " \033[1;33m[\033[1;31m########################################\033[1;33m] - \033[1;32m100%\033[0m" 
sleep 1s 
}  
ssl_stunel () { 
[[ $(mportas|grep stunnel4|head -1) ]] && { 
echo -e "\033[1;33m PARANDO STUNNEL\033[0m"
msg -bar3
service stunnel4 stop > /dev/null 2>&1 
rm -rf /etc/stunnel/stunnel.conf 
apt-get purge stunnel4 -y &>/dev/null && echo -e "\033[1m\e[31m PARANDO SERVIÇO SSL\033[0m" | pv -qL 10
apt-get purge stunnel4 &>/dev/null 
apt-get remove stunnel4 &>/dev/null 
msg -bar3
echo -e "\033[1;33m PARADO COM SUCESSO!\033[0m"
msg -bar3
return 0 
} 
clear 
msg -bar3
echo -e "\033[1;33m SELECIONE UMA PORTA DE REDIRECIONAMENTO INTERNA.\033[0m"
echo -e "\033[1;33m UMA PORTA SSH/DROPBEAR/SQUID/OPENVPN/PYTHON\033[0m"
msg -bar3
         while true; do
         echo -ne "\033[1;37m"
	    echo $'\033[1m'" DIGITE A PORTA LOCAL DE SUA VPS (PADRÃO 22) "$'\033[0m'
        read -p $'\033[1m'" LOCAL-PORTA: "$'\033[0m' -e -i $pt portserv
        if [[ ! -z $portserv ]]; then
	 	 if lsof -Pi :$portserv -sTCP:LISTEN -t >/dev/null ; then
		 break
		 else
		 portserv="$pt"
		 break
		 fi
	 fi
         done
msg -bar3
DPORT="$(mportas|grep $portserv|awk '{print $2}'|head -1)" 
echo -e "\033[1;33m AGORA QUE PORTA SERÁ SSL\033[0m"
msg -bar3    
while true; do
    echo -e "\033[1m DIGITE A PORTA SSL/TLS \033[0m"
    read -p $'\033[1m'" ESCUTA-SSL: "$'\033[0m' SSLPORT
	tput cuu1 >&2 && tput dl1 >&2
	PortSSL=`netstat -tlpn | awk -F '[: ]+' '$1=="tcp"{print $5}' | grep -w $SSLPORT`
	[[ -n "$PortSSL" ]] || break
    prococup=`netstat -tlpn | awk -F '[: ]+' '$5=="$SSLPORT"{print $9}'`
    echo -e "\033[1;33m  A PORTA ESTÁ OCUPADO POR $prococup\033[0m"
	echo -e "$barra"
	return
    done
msg -bar3
echo -e "\033[1;33m INSTALANDO SSL\033[0m"
msg -bar3
fun_bar "apt-get install stunnel4 -y" 
apt-get install stunnel4 -y > /dev/null 2>&1 
echo -e "client = no\n[SSL]\ncert = /etc/stunnel/stunnel.pem\naccept = ${SSLPORT}\nconnect = 127.0.0.1:${DPORT}" > /etc/stunnel/stunnel.conf 
####Coreccion2.0#####  
openssl genrsa -out stunnel.key 2048 > /dev/null 2>&1  
(echo "$(curl -sSL ipinfo.io > info && cat info | grep country | awk '{print $2}' | sed -e 's/[^a-z0-9 -]//ig')" ; echo "" ; echo "$(wget -qO- ifconfig.me):81" ; echo "" ; echo "" ; echo "" ; echo "@ChumoGH")|openssl req -new -key stunnel.key -x509 -days 1000 -out stunnel.crt > /dev/null 2>&1  
cat stunnel.crt stunnel.key > stunnel.pem   
mv stunnel.pem /etc/stunnel/ 
######------- 
sed -i 's/ENABLED=0/ENABLED=1/g' /etc/default/stunnel4 
service stunnel4 restart > /dev/null 2>&1 
msg -bar3
echo -e "\033[1;33m INSTALADO COM SUCESSO\033[0m"
msg -bar3
rm -rf /etc/adm-lite/stunnel.crt > /dev/null 2>&1 
rm -rf /etc/adm-lite/stunnel.key > /dev/null 2>&1 
rm -rf /root/stunnel.crt > /dev/null 2>&1 
rm -rf /root/stunnel.key > /dev/null 2>&1 
return 0 
} 

ssl_stunel_2 () { 
echo -e "\033[1;32m              ADICIONAR MAIS PORTAS SSL\033[0m"
msg -bar3
echo -e "\033[1;33m SELECIONE UMA PORTA DE REDIRECCIÃ³N INTERNA.\033[0m"
echo -e "\033[1;33m UMA PORTA SSH/DROPBEAR/SQUID/OPENVPN/PYTHON\033[0m"
msg -bar3
         while true; do
         echo -ne "\033[1;37m"
	    echo $'\033[1m'" DIGITE A PORTA LOCAL DE SUA VPS (PADRÃO 22) "$'\033[0m'
        read -p $'\033[1m'" LOCAL-PORTA: "$'\033[0m' -e -i $pt portserv
        if [[ ! -z $portserv ]]; then
	 	 if lsof -Pi :$portserv -sTCP:LISTEN -t >/dev/null ; then
		 break
		 else
		 portserv="$pt"
		 break
		 fi
	 fi
         done
msg -bar3
DPORT="$(mportas|grep $portserv|awk '{print $2}'|head -1)" 
echo -e "\033[1;33m AGORA QUE PORTA SERÁ SSL\033[0m"
msg -bar3    
while true; do
    echo -e "\033[1m DIGITE A PORTA SSL/TLS \033[0m"
    read -p $'\033[1m'" ESCUTA-SSL: "$'\033[0m' SSLPORT
	tput cuu1 >&2 && tput dl1 >&2
	PortSSL=`netstat -tlpn | awk -F '[: ]+' '$1=="tcp"{print $5}' | grep -w $SSLPORT`
	[[ -n "$PortSSL" ]] || break
    prococup=`netstat -tlpn | awk -F '[: ]+' '$5=="$SSLPORT"{print $9}'`
    echo -e "\033[1;33m  A PORTA ESTÁ OCUPADO POR $prococup\033[0m"
	echo -e "$barra"
	return
    done
msg -bar3
echo -e "\033[1;33m INSTALANDO SSL\033[0m"
msg -bar3
fun_bar "apt-get install stunnel4 -y" 
echo -e "client = no\n[SSL+]\ncert = /etc/stunnel/stunnel.pem\naccept = ${SSLPORT}\nconnect = 127.0.0.1:${DPORT}" >> /etc/stunnel/stunnel.conf 
######------- 
sed -i 's/ENABLED=0/ENABLED=1/g' /etc/default/stunnel4 
service stunnel4 restart > /dev/null 2>&1 
msg -bar3
echo -e "\033[1m${cor[4]}            INSTALADO COM SUCESSO\033[0m"
msg -bar3
rm -rf /etc/adm-lite/stunnel.crt > /dev/null 2>&1 
rm -rf /etc/adm-lite/stunnel.key > /dev/null 2>&1 
rm -rf /root/stunnel.crt > /dev/null 2>&1 
rm -rf /root/stunnel.key > /dev/null 2>&1 
return 0 
} 
sslpython(){ 
msg -bar3
echo -e "\033[1;37mSE REQUER TER A PORTA 80 E O 443 LIVRES\033[0m"
sleep 2 
install_python(){   
apt-get install python -y &>/dev/null && echo -e "\033[1;97m ATIVANDO PYTHON DIREC 80\n\033[0m" | pv -qL 10
sleep 3    
screen -dmS pydic-80 python ${SCPinst}/PDirect.py 80 "@ChumoGH" && echo "80 @ChumoGH" >> /etc/adm-lite/PySSL.log
msg -bar3
 }     

install_ssl(){    
apt-get install stunnel4 -y &>/dev/null && echo -e "\033[1;97m ATIVANDO SERVIÇOS SSL  443\n\033[0m" | pv -qL 12
apt-get install stunnel4 -y > /dev/null 2>&1   
echo -e "client = no\n[SSL]\ncert = /etc/stunnel/stunnel.pem\naccept = 443\nconnect = 127.0.0.1:80" > /etc/stunnel/stunnel.conf   
openssl genrsa -out stunnel.key 2048 > /dev/null 2>&1   
(echo "$(curl -sSL ipinfo.io > info && cat info | grep country | awk '{print $2}' | sed -e 's/[^a-z0-9 -]//ig')" ; echo "" ; echo "$(wget -qO- ifconfig.me):81" ; echo "" ; echo "" ; echo "" ; echo "@ChumoGH")|openssl req -new -key stunnel.key -x509 -days 1000 -out stunnel.crt > /dev/null 2>&1  
cat stunnel.crt stunnel.key > stunnel.pem     
mv stunnel.pem /etc/stunnel/   
######-------   
sed -i 's/ENABLED=0/ENABLED=1/g' /etc/default/stunnel4   
service stunnel4 restart > /dev/null 2>&1    
rm -rf /root/stunnel.crt > /dev/null 2>&1   
rm -rf /root/stunnel.key > /dev/null 2>&1   
}  

install_python  
install_ssl  
msg -bar3
echo -e "\033[1m${cor[4]}               INSTALAÇÃO COMPLETA\033[0m"
msg -bar3

}  

unistall(){ 
clear 
msg -bar3
msg -ama "PARANDO SERVIÇOS SSL E PYTHON"
msg -bar3
service stunnel4 stop > /dev/null 2>&1 
apt-get purge stunnel4 -y &>/dev/null 
apt-get purge stunnel -y &>/dev/null 
kill -9 $(ps aux |grep -v grep |grep -w "python.py"|grep dmS|awk '{print $2}') &>/dev/null 
rm /etc/adm-lite/PySSL.log &>/dev/null 
clear 
msg -bar3
msg -verd "OS SERVIÇOS FORAM PARADO"
msg -bar3
}  
# 
certif(){ 
msg -bar3
msg -tit 
echo -e "\e[1;37m TENHA EM MÃOS O LINK DO CERTIFICADO EM ZIP\n APÓS A VERIFICAÇÃO NO ZEROSSL, BAIXE O ZIP E ENVIE-O\n EM SEU GITHUB OU DROPBOX\033[0m"
echo -ne "\033[1m DESEJA CONTINUAR? [S/N]: \033[0m"; read seg
[[ $seg = @(n|N) ]] && msg -bar3&& return 
clear 
####Cerrificado ssl/tls##### 
msg -bar3
echo -e "\e[1;33mÐŸ‘‡ LINK DO CERTIFICADO.zip ÐŸ‘‡           \n     \e[0m"
echo -e "\e[1;36m LINK \e[37m: \e[34m\c \033[0m"
#extraer certificado.zip 
read linkd 
wget -O /etc/stunnel/certificado.zip $linkd &>/dev/null 
cd /etc/stunnel/ 
unzip certificado.zip &>/dev/null 
cat private.key certificate.crt ca_bundle.crt > stunnel.pem 
rm -rf certificado.zip 
sed -i 's/ENABLED=0/ENABLED=1/g' /etc/default/stunnel4 
service stunnel restart > /dev/null 2>&1 
service stunnel4 restart &>/dev/null 
msg -bar3
echo -e "\033[1m${cor[4]} CERTIFICADO INSTALADO COM SUCESSO \e[0m"
msg -bar3
}

certificadom(){ 
if [ -f /etc/stunnel/stunnel.conf ]; then 
insapa2(){ 
for pid in $(pgrep python);do 
kill $pid 
done
for pid in $(pgrep apache2);do
kill $pid 
done 
service dropbear stop 
echo -ne " \033[1;31m[ ! ] CONFIGURANDO APACHE\033[0m" # Generate CA Config
apt install apache2 -y
echo "Listen 80  <IfModule ssl_module>
         Listen 443 </IfModule>  
		 <IfModule mod_gnutls.c>         
		 Listen 443 </IfModule> 
		 " > /etc/apache2/ports.conf 
		 service apache2 restart 
#) && echo -e "\033[1;32m [OK]" || echo -e "\033[1;31m [FAIL]"
		 } 
clear 
msg -bar3
insapa2 &>/dev/null && echo -e " \e[1;33mADICIONANDO RECURSOS \033[0m" | pv -qL 10
msg -bar3
echo -e "\e[1;37m VERIFICAR DOMÍNIO \e[0m"
msg -bar3
read -p $'\033[1m'" LLAVE: "$'\033[0m' keyy
msg -bar3
read -p $'\033[1m'" DADOS: "$'\033[0m' dat2w
mkdir -p /var/www/html/.well-known/pki-validation/ 
datfr1=$(echo "$dat2w"|awk '{print $1}') 
datfr2=$(echo "$dat2w"|awk '{print $2}') 
datfr3=$(echo "$dat2w"|awk '{print $3}') 
echo -ne "${datfr1}\n${datfr2}\n${datfr3}" >/var/www/html/.well-known/pki-validation/$keyy.txt 
msg -bar3
echo -e "\e[1;37m VERIFIQUE NA PÃGINA ZEROSSL \e[0m"
msg -bar3
read -p $'\033[1m'" ENTER PARA CONTINUAR"$'\033[0m'
clear
msg -bar3
echo -e "\e[1;33mÐŸ‘‡ LINK DO CERTIFICADO ÐŸ‘‡       \n     \e[0m"
echo -e "\e[1;36m LINK \e[37m: \e[34m\c\033[0m"
read link 

incertis(){ 

wget $link -O /etc/stunnel/certificado.zip 
cd /etc/stunnel/ 
unzip certificado.zip  
cat private.key certificate.crt ca_bundle.crt > stunnel.pem 
service stunnel restart &>/dev/null 
service stunnel4 restart &>/dev/null 
} 

incertis &>/dev/null && echo -e " \e[1;33mEXTRAYENDO CERTIFICADO \033[0m" | pv -qL 10
msg -bar3
echo -e "\033[1m${cor[4]} CERTIFICADO INSTALADO \e[0m"
msg -bar3 
for pid in $(pgrep apache2);do 
kill $pid 
done 
echo -ne " \033[1;31m[ ! ] RECONFIGURANDO APACHE\033[0m" # Generate CA Config
apt install apache2 -y &>/dev/null 
echo "Listen 81  <IfModule ssl_module>
         Listen 443 </IfModule>  
		 <IfModule mod_gnutls.c>         
		 Listen 443 </IfModule> 
" > /etc/apache2/ports.conf 
service apache2 restart &>/dev/null 
#) && echo -e "\033[1;32m [OK]" || echo -e "\033[1;31m [FAIL]"
service dropbear start &>/dev/null 
service dropbear restart &>/dev/null 
for port in $(cat /etc/adm-lite/PortPD.log| grep -v "nobody" |cut -d' ' -f1); do 
PIDVRF3="$(ps aux|grep pydic-"$port" |grep -v grep|awk '{print $2}')" 
if [[ -z $PIDVRF3 ]]; then 
screen -dmS pydic-"$port" python /etc/adm-lite/PDirect.py "$port" 
else 
for pid in $(echo $PIDVRF3); do
echo "" 
done
fi 
done 
else 
msg -bar3
echo -e "\033[1m${cor[3]} SSL/TLS NÃO INSTALADO \e[0m"
msg -bar3
 fi
 }   
 clear 
if netstat -tnlp |grep 'stunnel4' &>/dev/null; then 
stunel="\e[32m[ ON ]" 
else 
stunel="\e[31m[ OFF ]" 
fi 
[[ -e /root/name ]] && figlet -p -f smslant < /root/name | lolcat || echo -e "\033[1m\033[7;49;35m    =====>>►► 🐲 NOVO CHUMOGH💥VPS 🐲 ◄◄<<=====      \033[0m"
msg -bar3
msg -bar3 
msg -tit 
echo -e "\033[1m${cor[3]}         INSTALADOR MULTI SSL  POR @CHUMOGH\033[0m"
msg -bar3
echo -e "\033[1m${cor[1]}            ESCOJA A OPÇÃO DESEJADA.\033[0m"
msg -bar3
echo -e " \033[1;35m [\033[1;36m1\033[1;35m]\033[1;31m ➮ $(msg -azu "INICIAR || PARAR SSL") $stunel"
echo -e " \033[1;35m [\033[1;36m2\033[1;35m]\033[1;31m ➮ $(msg -azu "ADICIONAR + PORTAS SSL")"
echo -e " \033[1;35m [\033[1;36m3\033[1;35m]\033[1;31m ➮ $(msg -azu "SSL+WEBSOCKET DIRETO")"
echo -e " \033[1;35m [\033[1;36m4\033[1;35m]\033[1;31m ➮ $(msg -azu "\e[1;31mPARAR SERVIÇO SSL+WEBSOCKET")"
msg -bar3
echo -e " \033[1;35m [\033[1;36m5\033[1;35m]\033[1;31m ➮ $(msg -azu "CERTIFICADO SSL/TLS")"
msg -bar3
echo -e " \033[1;35m [\033[1;36m0\033[1;35m]\033[1;31m ➮ $(msg -bra "\033[1;41m[ VOLTAR ]\e[0m")"
msg -bar3
echo -e "\033[1;37mSELECIONE UMA OPÇÃO [0/5]: \033[0m"
msg -bar3 
selection=$(selection_fun 5)
case ${selection} in
1) msg -bar3
ssl_stunel ;; 
2) msg -bar3
ssl_stunel_2 
sleep 3 
exit ;; 
3) sslpython 
exit ;; 
4) unistall ;; 
5) clear 
msg -bar3
msg -ama "?CERTIFICADO SSL/TLS" 
msg -bar3
echo -e "\033[1m${cor[4]} 1).-\033[1;37m CERTIFICADO ZIP DIRETO\033[0m"
echo -e "\033[1m${cor[4]} 2).-\033[1;37m CERTIFICADO MANUAL ZEROSSL   \033[0m"
msg -bar3
echo -ne "\033[1;37mSELECIONE UMA OPÇÃO [0/2]: \033[0m"
msg -bar3 
	selection=$(selection_fun 2)
	case ${selection} in
	0) return 0
	;;
	1) certif 
	exit 
	;; 
	2) certificadom 
	exit 
	;; 
	esac 
;;
esac 