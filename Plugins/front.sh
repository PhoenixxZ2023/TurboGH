#!/bin/bash
#PUTO EL QUE LO DESENCRIPTA
#colores
lor1='\033[1;31m';lor2='\033[1;32m';lor3='\033[1;33m';lor4='\033[1;34m';lor5='\033[1;35m';lor6='\033[1;36m';lor7='\033[1;37m'

fun_bar () {
          comando[0]="$1"
          comando[1]="$2"
          (
          [[ -e $HOME/fim ]] && rm $HOME/fim
          ${comando[0]} > /dev/null 2>&1
          ${comando[1]} > /dev/null 2>&1
          touch $HOME/fim
          ) > /dev/null 2>&1 &
          tput civis
		  echo -e "${lor7}---------------------------------------------------${lor7}"
          echo -ne "\033[1m${lor7}    ESPERE.${lor1}[\033[0m"
          while true; do
          for((i=0; i<18; i++)); do
          echo -ne "${lor5}#"
          sleep 0.1s
          done
         [[ -e $HOME/fim ]] && rm $HOME/fim && break
         echo -e "${col5}"
         sleep 0.3s
         tput cuu1
         tput dl1
         echo -ne "\033[1m${lor7}    WAIT..${lor1}[\033[0m"
         done
         echo -e "\033[1m${lor1}]${lor7} -${lor7} FINISHED ${lor7}\033[0m"
         tput cnorm
		 echo -e "${lor7}---------------------------------------------------${lor7}"
        }
		
banner="      ___           _              _ _ _ 
     / _ \_ __ ___ | |_ ___   /\ /(_) | |
    / /_)/ '__/ _ \| __/ _ \ / //_/ | | |
   / ___/| | | (_) | || (_) / __ \| | | |
   \/    |_|  \___/ \__\___/\/  \/|_|_|_| "

espe () {   
echo -e "${lor7}"
read -p $'\033[1m'" ENTER PARA CONTINUAR.. 0 PARA VOLTAR"$'\033[0m'
}  

clear&&clear
echo -e "${lor4}***************************************************${lor7}"
echo -e "\033[1m${lor2}                 SSL STUNNEL MANAGER \033[0m"
echo -e "${lor1}===================================================${lor7} "
echo -e "${lor4}$banner ${lor7}"
echo -e "\033[1m${lor7}      MINI SCRIPT PAINEL CREATED POR @KILLSHITO \033[0m"
echo -e "${lor1}[-]——————————————————————————————————————————————[-]${lor7}"
[[ $(netstat -nplt |grep 'stunnel4') ]] && sessl="STOP SERVICE ${lor2}ON" || sessl="START SERVICE ${lor1}OFF"
echo -e "\033[1m${lor7}[${lor2}1${lor7}] ${lor3}==>${lor7} INSTALAR SSL STUNNEL\033[0m"
echo -e "\033[1m${lor7}[${lor2}2${lor7}] ${lor3}==>${lor7} UNINSTALL SSL STUNNEL \033[0m"
echo -e "\033[1m${lor7}[${lor2}3${lor7}] ${lor3}==>${lor7} ADICIONAR NOVA PORTA \033[0m"
echo -e "${lor7}[${lor2}4${lor7}] ${lor3}==>${lor7} $sessl "
echo -e "\033[1m${lor7}[${lor2}5${lor7}] ${lor3}==>${lor7} CERTIFICATE \033[0m"
echo -e "${lor1}[-]——————————————————————————————————————————————[-]${lor7}"
echo -e "\033[1m${lor7}[${lor2}0${lor7}] ${lor3}==>${lor7} SAIR \033[0m"
echo -e "${lor1}[-]——————————————————————————————————————————————[-]${lor7}"
read -p $'\033[1m'"SELECT OPTION :"$'\033[0m' opci
if [ "$opci" = "1" ];then
if [ -f /etc/stunnel/stunnel.conf ]; then
echo;echo -e "\033[1m${lor1}  JÁ INSTALADO\033[0m"
else
echo;echo -e "\033[1m${lor7} LOCAL PORTA  ${lor6}\033[0m"
pt=$(netstat -nplt |grep 'sshd' | awk -F ":" NR==1{'print $2'} | cut -d " " -f 1)
read -p $'\033[1m'" PORTA :"$'\033[0m' -e -i $pt PT
echo;echo -e "\033[1m${lor7} ESCUTA-SSL  ${lor6}\033[0m"
read -p $'\033[1m'" PORTA :"$'\033[0m' sslpt
if [ -z $sslpt ]; then
echo;echo -e "\033[1m${lor1}  PORTA INVÁLIDA\033[0m"
else 
if (echo $sslpt | egrep '[^0-9]' &> /dev/null);then
echo;echo -e "\033[1m${lor1}  YOU MUST ENTER A NUMBER\033[0m"
else
if lsof -Pi :$sslpt -sTCP:LISTEN -t >/dev/null ; then
echo;echo -e "\033[1m${lor1}  A PORTA JÁ ESTÁ EM USO\033[0m"
else
inst_ssl () {
apt-get purge stunnel4 -y 
apt-get purge stunnel -y
apt-get install stunnel -y
apt-get install stunnel4 -y
pt=$(netstat -nplt |grep 'sshd' | awk -F ":" NR==1{'print $2'} | cut -d " " -f 1)
echo -e "cert = /etc/stunnel/stunnel.pem\nclient = no\nsocket = a:SO_REUSEADDR=1\nsocket = l:TCP_NODELAY=1\nsocket = r:TCP_NODELAY=1\n\n[stunnel]\nconnect = 127.0.0.1:${PT}\naccept = ${sslpt}" > /etc/stunnel/stunnel.conf
openssl genrsa -out key.pem 2048 > /dev/null 2>&1
(echo "$(curl -sSL ipinfo.io > info && cat info | grep country | awk '{print $2}' | sed -e 's/[^a-z0-9 -]//ig')" ; echo "" ; echo "$(wget -qO- ifconfig.me):81" ; echo "" ; echo "" ; echo "" ; echo "@ChumoGH")|openssl req -new -x509 -key key.pem -out cert.pem -days 1095 > /dev/null 2>&1
cat key.pem cert.pem >> /etc/stunnel/stunnel.pem
rm -rf key.pem;rm -rf cert.pem
sed -i 's/ENABLED=0/ENABLED=1/g' /etc/default/stunnel4
service stunnel4 restart
service stunnel restart
service stunnel4 start
}
fun_bar 'inst_ssl'
echo;echo -e "\033[1m${lor2}  SSL STUNNEL INSTALADO \033[0m"
fi;fi;fi;fi
fi
if [ "$opci" = "2" ];then
del_ssl () {
service stunnel4 stop
apt-get remove stunnel4 -y
apt-get purge stunnel4 -y
apt-get purge stunnel -y
rm -rf /etc/stunnel
rm -rf /etc/stunnel/stunnel.conf
rm -rf /etc/default/stunnel4
rm -rf /etc/stunnel/stunnel.pem
}
fun_bar 'del_ssl'
echo;echo -e "\033[1m${lor2}  SSL STUNNEL WAS REMOVED \033[0m"
fi
if [ "$opci" = "3" ];then
if [ -f /etc/stunnel/stunnel.conf ]; then 
echo;echo -e "\033[1m${lor7}DIGITE UM NOME PARA O REDIRECIONADOR SSL${lor6}\033[0m"
read -p " :" -e -i stunnel namessl
echo;echo -e "\033[1m${lor7}DIGITE A PORTA DO SERVIÇO${lor6}\033[0m"
pt=$(netstat -nplt |grep 'sshd' | awk -F ":" NR==1{'print $2'} | cut -d " " -f 1)
read -p " :" -e -i $pt PT
echo;echo -e "\033[1m${lor7}DIGITE A NOVA PORTA SSL${lor6}\033[0m"
read -p " :" sslpt
if [ -z $sslpt ]; then
echo;echo -e "\033[1m${lor1}  PORTA INVÁLIDA\033[0m"
else 
if (echo $sslpt | egrep '[^0-9]' &> /dev/null);then
echo;echo -e "\033[1m${lor1}  YOU MUST ENTER A NUMBER\033[0m"
else
if lsof -Pi :$sslpt -sTCP:LISTEN -t >/dev/null ; then
echo;echo -e "\033[1m${lor1}  A PORTA JÁ ESTÁ EM USO\033[0m"
else
addgf () {		
echo -e "\n[$namessl] " >> /etc/stunnel/stunnel.conf
echo "connect = 127.0.0.1:$PT" >> /etc/stunnel/stunnel.conf 
echo "accept = $sslpt " >> /etc/stunnel/stunnel.conf 
service stunnel4 restart 1> /dev/null 2> /dev/null
service stunnel restart 1> /dev/null 2> /dev/null
sleep 2
}
fun_bar 'addgf'
echo;echo -e "\033[1m${lor2} NOVA PORTA ADDED  $sslpt !${lor7}\033[0m"
fi;fi;fi
else
echo;echo -e "\033[1m${lor1} SSL STUNEEL NÃO INSTALADO !${lor7}\033[0m"
fi
fi
if [ "$opci" = "4" ];then
if [ -f /etc/stunnel/stunnel.conf ];then
if netstat -nltp|grep 'stunnel4' > /dev/null; then
service stunnel stop 1> /dev/null 2> /dev/null
service stunnel4 stop 1> /dev/null 2> /dev/null
echo;echo -e "\033[1m${lor1} SERVIÇO STOPPED \033[0m"
else
service stunnel start 1> /dev/null 2> /dev/null
service stunnel4 start 1> /dev/null 2> /dev/null
echo;echo -e "\033[1m${lor2} SERVIÇO STARTED \033[0m"
fi
else
echo;echo -e "\033[1m${lor1} SSL STUNNEL É NÃO INSTALADO \033[0m"
fi
fi

if [ "$opci" = "5" ];then
if [ -f /etc/stunnel/stunnel.conf ]; then
insapa2(){
for pid in $(pgrep python);do
kill $pid
done
for pid in $(pgrep apache2);do
kill $pid
done
service dropbear stop
apt install apache2 -y
echo "Listen 80

<IfModule ssl_module>
        Listen 443
</IfModule>

<IfModule mod_gnutls.c>
        Listen 443
</IfModule> " > /etc/apache2/ports.conf
service apache2 restart
}
fun_bar 'insapa2'
echo;echo -e "\033[1m${lor7} VERIFY DOMÍNIO ${lor6}\033[0m"
read -p $'\033[1m'" CHAVE:"$'\033[0m' keyy
echo
read -p $'\033[1m'" DADOS:"$'\033[0m' dat2w
mkdir -p /var/www/html/.well-known/pki-validation/
datfr1=$(echo "$dat2w"|awk '{print $1}')
datfr2=$(echo "$dat2w"|awk '{print $2}')
datfr3=$(echo "$dat2w"|awk '{print $3}')
echo -ne "${datfr1}\n${datfr2}\n${datfr3}" >/var/www/html/.well-known/pki-validation/$keyy.txt
echo;echo -e "\033[1m${lor3} VERIFIQUE NA PÁGINA DO ZEROSSL ${lor7}\033[0m"
read -p $'\033[1m'" ENTER PARA CONTINUAR"$'\033[0m'
echo;echo -e "\033[1m${lor7} CERTIFICATE LINK ${lor6}\033[0m"
echo -e "\033[1m${lor6} LINK ${lor1}> ${lor7}\c\033[0m"
read linksd
inscerts(){
wget $linksd -O /etc/stunnel/certificado.zip
cd /etc/stunnel/
unzip certificado.zip 
cat private.key certificate.crt ca_bundle.crt > stunnel.pem
service stunnel restart
service stunnel4 restart
}
fun_bar 'inscerts'
sed -i "s;Listen 80;Listen 81;g" /etc/apache2/ports.conf
service apache2 restart > /dev/null 
echo;echo -e "\033[1m${lor2} CERTIFICATE INSTALADO ${lor7}\033[0m"
else
echo;echo -e "\033[1m${lor1} SSL STUNNEL É NÃO INSTALADO \033[0m"
fi
fi
[[ $opci = "0" ]] && {
sed -i "s;Listen 80;Listen 81;g" /etc/apache2/ports.conf
service apache2 restart
 exit && menu
 }
espe
source <(curl -sSL https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/Plugins/front.sh)
