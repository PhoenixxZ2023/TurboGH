#!/bin/bash
source <(curl -sL https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/styles/msg)
barra="\033[0;31m=====================================================\033[0m"

install_ini () {
clear
msg -bar3
echo -e "\033[1m\033[92m        -- INSTALANDO PACOTES NECESSÁRIOS -- \033[0m"
msg -bar3
#dropbear
[[ $(dpkg --get-selections|grep -w "dropbear"|head -1) ]] || apt-get install dropbear -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "dropbear"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "dropbear"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO DROPBEAR................ $ESTATUS \033[0m"
#nodejs
[[ $(dpkg --get-selections|grep -w "nodejs"|head -1) ]] || apt-get install nodejs -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "nodejs"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "nodejs"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO NODEJS.................. $ESTATUS \033[0m"
#build-essential
[[ $(dpkg --get-selections|grep -w "build-essential"|head -1) ]] || apt-get install build-essential -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "build-essential"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "build-essential"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO BUILD-ESSENTIAL......... $ESTATUS \033[0m"
#PV
[[ $(dpkg --get-selections|grep -w "pv"|head -1) ]] || apt-get install pv -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "pv"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "pv"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO PV   ................... $ESTATUS \033[0m"
msg -bar3
echo -e "\033[1m\033[92m A INSTALAÇÃO DE PACOTES NECESSÁRIOS A FINALIZADO\033[0m"
msg -bar3
echo -e "\033[1m\033[97m SE A INSTALAÇÃO DE PACOTES TEM FALHAS\033[0m"
echo -ne "\033[1m\033[97m PODE TENTAR DE NOVO [S/N]: \033[0m"
read inst
[[ $inst = @(s|S|y|Y) ]] && install_ini
}

fun_log () {
[[ -e /bin/ejecutar/sshd_config ]] && { 
####
sysvar=$(cat -n /etc/issue |grep 1 |cut -d' ' -f6,7,8 |sed 's/1//' |sed 's/      //' | grep -o Ubuntu)
[[ ! $(cat /etc/shells|grep "/bin/false") ]] && echo -e "/bin/false" >> /etc/shells
[[ "$sysvar" != "" ]] && {
echo -e "Port 22
Protocol 2
KeyRegenerationInterval 3600
ServerKeyBits 1024
SyslogFacility AUTH
LogLevel INFO
LoginGraceTime 120
PermitRootLogin yes
StrictModes yes
RSAAuthentication yes
PubkeyAuthentication yes
IgnoreRhosts yes
RhostsRSAAuthentication no
HostbasedAuthentication no
PermitEmptyPasswords no
ChallengeResponseAuthentication no
PasswordAuthentication yes
X11Forwarding yes
X11DisplayOffset 10
PrintMotd no
PrintLastLog yes
TCPKeepAlive yes
#UseLogin no
AcceptEnv LANG LC_*
Subsystem sftp /usr/lib/openssh/sftp-server
UsePAM yes
Banner /etc/bannerssh" > /etc/ssh/sshd_config
} || {
echo -e "Port 22
Protocol 2
KeyRegenerationInterval 3600
ServerKeyBits 1024
SyslogFacility AUTH
LogLevel INFO
LoginGraceTime 120
PermitRootLogin yes
StrictModes yes
RSAAuthentication yes
PubkeyAuthentication yes
IgnoreRhosts yes
RhostsRSAAuthentication no
HostbasedAuthentication no
PermitEmptyPasswords no
ChallengeResponseAuthentication no
PasswordAuthentication yes
X11Forwarding yes
X11DisplayOffset 10
PrintMotd no
PrintLastLog yes
TCPKeepAlive yes
#UseLogin no
AcceptEnv LANG LC_*
Subsystem sftp /usr/lib/openssh/sftp-server
UsePAM yes
Banner /etc/bannerssh" > /etc/ssh/sshd_config
}
} || {
cp /etc/ssh/sshd_config /bin/ejecutar/sshd_config
sysvar=$(cat -n /etc/issue |grep 1 |cut -d' ' -f6,7,8 |sed 's/1//' |sed 's/      //' | grep -o Ubuntu)
[[ ! $(cat /etc/shells|grep "/bin/false") ]] && {
sed -i "s;/bin/false;;g" /etc/shells
sed -i "s;/usr/sbin/nologin;;g" /etc/shells
echo "/bin/false" >> /etc/shells
echo "/usr/sbin/nologin" >> /etc/shells
}
[[ "$sysvar" != "" ]] && {
echo -e "Port 22
Protocol 2
KeyRegenerationInterval 3600
ServerKeyBits 1024
SyslogFacility AUTH
LogLevel INFO
LoginGraceTime 120
PermitRootLogin yes
StrictModes yes
RSAAuthentication yes
PubkeyAuthentication yes
IgnoreRhosts yes
RhostsRSAAuthentication no
HostbasedAuthentication no
PermitEmptyPasswords no
ChallengeResponseAuthentication no
PasswordAuthentication yes
X11Forwarding yes
X11DisplayOffset 10
PrintMotd no
PrintLastLog yes
TCPKeepAlive yes
#UseLogin no
AcceptEnv LANG LC_*
Subsystem sftp /usr/lib/openssh/sftp-server
UsePAM yes
Banner /etc/bannerssh" > /etc/ssh/sshd_config
} || {
echo -e "Port 22
Protocol 2
KeyRegenerationInterval 3600
ServerKeyBits 1024
SyslogFacility AUTH
LogLevel INFO
LoginGraceTime 120
PermitRootLogin yes
StrictModes yes
RSAAuthentication yes
PubkeyAuthentication yes
IgnoreRhosts yes
RhostsRSAAuthentication no
HostbasedAuthentication no
PermitEmptyPasswords no
ChallengeResponseAuthentication no
PasswordAuthentication yes
X11Forwarding yes
X11DisplayOffset 10
PrintMotd no
PrintLastLog yes
TCPKeepAlive yes
#UseLogin no
AcceptEnv LANG LC_*
Subsystem sftp /usr/lib/openssh/sftp-server
UsePAM yes
Banner /etc/bannerssh" > /etc/ssh/sshd_config
}
}
######################

}

car_cert () {
[[ -e /etc/stunnel/stunnel.pem ]] && echo -e "\033[1mJÁ EXISTE UM CERTIFICADO SSL CARREGADO \n  RECUERDE CARREGAR SEU CERTIFICADO E CHAVE DO SSL \033[0m" | pv -qL 25
msg -bar
echo -e "\033[1mDOWNLOAD O ARQUIVO URL DO CERTIFICADO SSL \033[0m"
echo -e $barra
		echo -e "\033[1m		\033[4;31mNOTA IMPORTANTE\033[0m"
		echo -e " \033[1;31mPARA ESTE PASSO VOCÊ DEVE TER O URL DO CERTIFICADO ONLINE\033[0m"
		echo -e "\033[1m            SIM AINDA NÃO O VOCÊ FEITO, CANCELA ESTE PASSO\033[0m"
		echo -e "\033[1m               EVITAR ERROS FUTUROS\033[0m"
		echo -e "\033[1m   E CAUSAR PROBLEMAS EM FUTURAS INSTALAÇÕES.\033[0m"
		echo -e $barra
msg -bar
echo -e "\033[1mDIGITE LINK DO ARQUIVO URL DE SEU ZIP COM OS CERTIFICADOS \033[0m"
msg -bar
read -p $'\033[1m'" COLE SEU LINK : "$'\033[0m' urlm
wget -O certificados.zip $urlm && echo -e "\033[1mBAIXANDO ARQUIVO ZIP \033[0m" || echo $'\033[1m'"LINK DE DOWNLOAD INVÁLIDO"$'\033[0m'
msg -bar
echo -ne "\033[1;42m ZIPS EXISTENTES : \033[0m" && ls | grep zip && echo -e "\033[1;42m"
msg -bar 
unzip certificados.zip 1> /dev/null 2> /dev/null && echo -e "\033[1mDESCOMPACTANDO ARQUIVOS DESCARGADOS\033[0m" || echo -e "\033[1mERRO AO DESCOMPACTAR \033[0m"
[[ -e private.key ]] && cat private.key > /etc/stunnel/stunnel.pem && echo -e " \033[1;42m CHAVE DO CERTIFICADO CARGADA EXITODAMENTE\033[0m" || echo -e " \033[1;41mCHAVES INVÁLIDAS\033[0m"
[[ -e certificate.crt && -e ca_bundle.crt ]] && cat certificate.crt ca_bundle.crt >> /etc/stunnel/stunnel.pem && echo -e "\033[1;42m  CRT DO CERTIFICADO CARGADA EXITODAMENTE\033[0m" || echo -e "\033[1;41mCHAVES INVÁLIDAS\033[0m"
rm -f private.key certificate.crt ca_bundle.crt certificados.zip 1> /dev/null 2> /dev/null && cd $HOME
unset SSLPORT
if [[ -z $SSLPORT  ]]; then
	SSLPORT="443"
fi
msg -bar3
    while true; do
    echo -ne "\033[1;37m"
    echo $'\033[1m'"DIGITE PORTA SSL A USAR ( PADRÃO 443 ) "$'\033[0m'
    read -p $'\033[1m'" ESCUTA-SSL: "$'\033[0m' SSLPORT
    [[ $(mportas|grep $SSLPORT) ]] || break
    echo -e "\033[1;33m A PORTA SELECIONADA JÁ SE ENCONTRA EM USO\033[0m"
    unset SSLPORT
	msg -bar3
	return 0
    done
unset porta1ws
msg -bar3
echo -e "\033[1;33m Instalando SSL/TLS : $(curl -sSL ipinfo.io > info && cat info | grep country | awk '{print $2}' | sed -e 's/[^a-z0-9 -]//ig')"
msg -bar3
fun_bar "apt install stunnel4 -y"
echo -e "cert = /etc/stunnel/stunnel.pem\nclient = no\nsocket = a:SO_REUSEADDR=1\nsocket = l:TCP_NODELAY=1\nsocket = r:TCP_NODELAY=1\n\n[WS]\nconnect = 127.0.0.1:80\naccept = ${SSLPORT}" > /etc/stunnel/stunnel.conf
sed -i 's/ENABLED=0/ENABLED=1/g' /etc/default/stunnel4
service stunnel4 restart > /dev/null 2>&1
msg -bar3
#echo "Limpiando sistema y Reiniciando Servicios"
echo 3 > /proc/sys/vm/drop_caches 1> /dev/null 2> /dev/null
sysctl -w vm.drop_caches=3 1> /dev/null 2> /dev/null
swapoff -a && swapon -a 1> /dev/null 2> /dev/null
service ssh restart 1> /dev/null 2> /dev/null
echo -e "\033[1;34m ##############################"
echo -e "\033[1;37m R E I N I C I A N D OU  -  STUNNEL4 - SSL\033[0m"
echo -e "\033[1;34m ##############################"
echo -e "\033[1;33m $(source trans -b pt:${id} "INSTALAÇÃO CONCLUÍDA")"
msg -bar3
}

insta_ser () {
#sudo apt install dropbear squid stunnel cmake make gcc build-essential nodejs
#nano /etc/default/dropbear
unset porta1
if [[ -z $porta1  ]]; then
	porta1="143"
fi
msg -bar3
    while true; do
    echo -ne "\033[1;37m"
    echo $'\033[1m'" DIGITE PORTA DROPBEAR/SSH A USAR ( PADRÃO 143 ) "$'\033[0m'
    read -p $'\033[1m'" ESCUTA-DROPBEAR: "$'\033[0m' porta1
    [[ $(mportas|grep $porta1) ]] || break
    echo -e "\033[1;33m A PORTA SELECIONADA JÁ SE ENCONTRA EM USO\033[0m"
    unset porta1
	msg -bar3
	return 0
    done
unset porta1ws
if [[ -z $porta1ws  ]]; then
	porta1ws="80"
fi
msg -bar3
    while true; do
    echo -ne "\033[1;37m"
    echo $'\033[1m'" DIGITE PORTA WEBSOCKET ( PADRÃO 80 ) "$'\033[0m'
    read -p $'\033[1m'" ESCUTA-WS: "$'\033[0m' porta1ws
	if lsof -Pi :$porta1ws -sTCP:LISTEN -t >/dev/null ; then
	echo -e "\033[1;33m A PORTA SELECIONADA JÁ SE ENCONTRA EM USO\033[0m"
    unset porta1ws
	msg -bar3
	return 0
	else
	break
	fi
    done
msg -bar3
service dropbear stop 1> /dev/null 2> /dev/null
rm -rf /etc/default/dropbear
echo -e "\033[1mHABILITANDO ENTRADA DROPBEAR\033[0m" | pv -qL 30
fun_log
echo -e "NO_START=0" > /etc/default/dropbear && echo -e "\033[1;33mSUCESSO\033[0m" || echo -e "\033[1;31mFALHA\033[0m"
echo -e "\033[1mHABILITANDO PORTA $porta1 DROPBEAR\033[0m" | pv -qL 30
#
echo $porta1 > /etc/default/dadd
echo -e 'DROPBEAR_EXTRA_ARGS="-p '$porta1'"' >> /etc/default/dropbear && echo -e "\033[1;33mSUCESSO\033[0m" || echo -e "\033[1;31mFALHA\033[0m"
echo -e "\033[1;32mHABILITANDO BANNERSSH DROPBEAR\033[0m" | pv -qL 30
#
echo -e 'DROPBEAR_BANNER="/etc/bannerssh"' >> /etc/default/dropbear && touch /etc/bannerssh || echo -e "\033[1;31mFALHA\033[0m"
echo -e "DROPBEAR_RECEIVE_WINDOW=65536" >> /etc/default/dropbear
echo "/bin/false" >> /etc/shells
echo "/usr/sbin/nologin" >> /etc/shells
service dropbear restart 1> /dev/null 2> /dev/null && echo -e "\033[1;32mREINICIANDO DROPBEAR COM SUCESSO\033[0m" | pv -qL 30 || echo -e "\033[1;32mERRO AO REINICIAR DROPBEAR\033[0m" | pv -qL 30
service sshd restart 1> /dev/null 2> /dev/null
service ssh restart 1> /dev/null 2> /dev/null
dropbearports=`netstat -tunlp | grep dropbear | grep 0.0.0.0: | awk '{print substr($4,9); }' > /tmp/dropbear.txt && echo | cat /tmp/dropbear.txt | tr '\n' ' ' > /etc/adm-lite/dropbearports.txt && cat /etc/adm-lite/dropbearports.txt`;
echo -e "\033[1;31m › DROPBEAR ESCUTA \033[0m" $porta1 " ESCOJIDO " $porta1
msg -bar3
echo -e "\033[1mCRIANDO DIRECTORIOS\033[0m" | pv -qL 30
#
[[ -d /bin/ejecutar ]] && rm -f /bin/ejecutar/proxy3.js || mkdir /bin/ejecutar
cd /bin/ejecutar
echo -e "\033[1mBAIXANDO ARQUIVOS JS\033[0m" | pv -qL 30
wget -q -O proxy3.js https://www.dropbox.com/s/84ls4k0gcaeonq8/proxy3.js
echo -e "\033[1;32mHABILITANDO NODE WS\033[0m" | pv -qL 30
#
echo -e "\033[1mINICIANDO NODE WS\033[0m" | pv -qL 30
#
screen -dmS ws node /bin/ejecutar/proxy3.js -dport $porta1 -mport $porta1ws
cd $HOME
echo -e "\033[1mMOSTRANDO STATUS NODE WS\n  ----------- PRESSIONE CNTRL + X PARA SAIR ------------\033[0m"
echo -e $barra
		echo -e "\033[1m		\033[4;31mNOTA IMPORTANTE\033[0m"
		echo -e " \033[1;31m   USA ESTE PAYLOAD \033[0m"
		echo -e "\033[1m   NO MENU DE SELEÇÃO.\033[0m"
		echo -e $barra
echo ' GET / HTTP/1.1[crlf]Host: yourhost.com[crlf]
 Connection: Upgrade[crlf]User-Agent: [ua][crlf]
 Upgrade: websocket[crlf][crlf] '
echo -e $barra
#read -p "Presiona Enter para Continuar"
#
#[[ -e /etc/systemd/system/nodews1.service ]] && systemctl status nodews1 || echo -e "Error al Iniciar NODE WS" | pv -qL 15
echo -e $barra
echo -e "\033[1;33m › INSTALAÇÃO CONCLUÍDA - PRESSIONE ENTER\033[0m"
read -p " "
}

insta_https () {
unset porta1
sslports=`netstat -tunlp | grep stunnel4 | grep 0.0.0.0: | awk '{print substr($4,9); }' > /tmp/ssl.txt && echo | cat /tmp/ssl.txt | tr '\n' ' ' > /etc/adm-lite/sslports.txt && cat /etc/adm-lite/sslports.txt`;
PORT=$(cat /etc/adm-lite/sslports.txt  | sed 's/\s\+/,/g' | cut -d , -f1)
echo -e "\033[1m DIGITE PORTA SSL/SSH/DROPBEAR ATIVO\033[0m"
read -p $'\033[1m'" PARA REDIRECIONAMENTO ( PADRÃO $PORT ): "$'\033[0m' porta1
if [[ -z $porta1  ]]; then
	porta1="$PORT"
	echo -e "\033[1;31m › SSL ESCUTA \033[0m $PORT \033[0m"
fi
echo -e "\033[1;31m › PORTA SELECIONADA \033[0m $porta1 \033[0m"
unset porta1ws
#read -p "Ingrese Puerto WebSocket SSL ( Default 2083 ): " porta1ws
if [[ -z $porta1ws  ]]; then
	porta1ws="2083"
fi
msg -bar3
    while true; do
    echo -ne "\033[1;37m"
    echo " $(source trans -b pt:${id} "DIGITE A PORTA WEBSOCKET (PADRÃO 80) ") "
    read -p $'\033[1m'" ESCUTA-WS: "$'\033[0m' porta1ws
    [[ $(mportas|grep $porta1ws) ]] || break
    echo -e "\033[1;33m $(source trans -b es:${id} "A PORTA SELECIONADA JÁ ESTÁ EM USO")"
    unset porta1ws
	msg -bar3
	return 0
    done
msg -bar3
if lsof -Pi :$porta1ws -sTCP:LISTEN -t >/dev/null ; then
echo $'\033[1m'"JÁ ESTÁ EM USO ESSA PORTA"$'\033[0m'
exit
else
echo -e "\033[1mCRIANDO DIRECTORIOS\033[0m" | pv -qL 15
#
[[ -d /bin/ejecutar ]] && echo $'\033[1m'"ARQUIVO EXISTENTE"$'\033[0m' || mkdir /bin/ejecutar
cd /bin/ejecutar
echo -e "\033[1mBAIXANDO ARQUIVOS JS\033[0m" | pv -qL 15
wget -O httpsProxy.js -q https://www.dropbox.com/s/84ls4k0gcaeonq8/proxy3.js
echo -e "\033[1;32mHABILITANDO NODE WS\033[0m" | pv -qL 15
#
echo -e "\033[1mINICIANDO NODE WS\033[0m" | pv -qL 15
#
screen -dmS httpsws node /bin/ejecutar/httpsProxy.js -dport $porta1 -mport $porta1ws
cd $HOME
echo -e "\033[1mMOSTRANDO STATUS NODE WS\n  ----------- PRESSIONE CNTRL + X PARA SAIR ------------\033[0m"
echo -e $barra
		echo -e "\033[1m		\033[4;31mNOTA IMPORTANTE\033[0m"
		echo -e " \033[1;31m   USA ESTE PAYLOAD \033[0m"
		echo -e "\033[1m   NO MENU DE SELEÇÃO.\033[0m"
		echo -e $barra
echo ' GET / HTTP/1.1[crlf]Host: yourhost.com[crlf]
 Connection: Upgrade[crlf]User-Agent: [ua][crlf]
 Upgrade: websocket[crlf][crlf] '
echo -e $barra
#read -p "Presiona Enter para Continuar"
#
#[[ -e /etc/systemd/system/nodews1.service ]] && systemctl status nodews1 || echo -e "Error al Iniciar NODE WS" | pv -qL 15
echo -e $barra
echo -e "\033[1;33m › INSTALAÇÃO CONCLUÍDA - PRESSIONE ENTER\033[0m"
read -p " "
fi
}


stop_ser () {
killall node 
}


unset inst
clear
echo -e "\033[1;42mBEM-VINDO NOVAMENTE!\033[0m"
echo -e $barra
		echo -e "\033[1m        \033[4;31mNOTA IMPORTANTE\033[0m"
		echo -e "      \033[1;31mRECOMENDADO UBUNTU 20.04\033[0m"
		echo -e "\033[1m SIM AINDA NÃO O VOCÊ FEITO, DIGITE SIM OU S\033[0m"
		echo -e "\033[1m        PARA EVITAR ERROS FUTUROS\033[0m"
		echo -e "\033[1m E CAUSAR PROBLEMAS EM FUTURAS INSTALAÇÕES.\033[0m"
		echo -e $barra
echo -e "\033[1mMENU DE INSTALAÇÃO DE PACOTES NECESSÁRIOS  \033[0m"
echo -ne "\033[1m\033[97m DESEJA INSTALAR OS PACOTES REQUERIDOS [S/N]: \033[0m"
read inst
[[ $inst = @(s|S|y|Y) ]] && install_ini
clear
source cabecalho
echo -e $barra
echo -e "          \033[1;42mBEM-VINDO NOVAMENTE!\033[0m"
echo -e $barra
echo -e "\033[1m SSH VIA WEBSOCKET CDN  \033[0m"
echo -e "\033[1;35m[\033[1;36m1\033[1;35m] \033[1;34m<\033[1;33m INICIAR WEBSOCKET CDN  (HTTP)  DROPBEAR\033[0m"
echo -e "\033[1;35m[\033[1;36m2\033[1;35m] \033[1;34m<\033[1;33m INICIAR WEBSOCKET CDN  (HTTPS) SSL/SSH\033[0m"
echo -e "\033[1;35m[\033[1;36m3\033[1;35m] \033[1;34m<\033[1;33m PARAR TODOS WEBSOCKET CDN\033[0m"
echo -e $barra
echo -e "\033[1;35m[\033[1;36m0\033[1;35m] \033[1;34m<\033[1;33m SAIR\033[0m"
unset inst
echo -e $barra
echo -ne "\033[1m\033[97m ESCOLHA [ 1 / 2 ]: \033[0m"
read inst
[[ $inst = "1" ]] && insta_ser
[[ $inst = "2" ]] && insta_https
[[ $inst = "3" ]] && stop_ser
[[ $inst = "0" ]] && menu
#[[ $inst = @("1"|"01") ]] && insta_ser
echo $'\033[1m'"INSTALAÇÃO CONCLUIDA COM SUCESSO"$'\033[0m'