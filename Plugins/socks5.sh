#!/bin/bash
#05/05/2024
ip=$(cat < /bin/ejecutar/IPcgh)
MYIP=$(cat < /bin/ejecutar/IPcgh)

function extras(){
clear
if [[ $1 == "" ]]
then
tittle
echo -e "\033[1;35m [\033[1;36m1\033[1;35m]\033[1;31m ➮ ${cor[3]}SOCKS5                ›   \033[1;32m$xsocks5 \033[1;33m\033[0m"
echo -e "\033[1;35m [\033[1;36m2\033[1;35m]\033[1;31m ➮ ${cor[3]}SOCKS5 (SOCKD)        ›   \033[1;32m$xsockd \033[1;33m\033[0m"
echo -e "\033[1;35m [\033[1;36m2\033[1;35m]\033[1;31m ➮ ${cor[3]}SOCKS5 (MICROSOCKS)   ›   \033[1;32m$xmicro \033[1;33m\033[0m"
echo -e "\033[1;35m [\033[1;36m0\033[1;35m]\033[1;31m ${flech} $(msg -bra "\033[1;41m[ VOLTAR ]\e[0m")"
read -p ": " opcao
else
opcao=$1
fi
case $opcao in
1)
socks5;;
2)
socks5alter;;
3)
microsocks;;
0)
exit;;
esac
}




function microsocks (){
killall microsocks
echo -e "\033[1mINSTALANDO MICROSOCKS ESPERE..\033[0m"
cd /etc/adm-lite/
rm -rf /etc/adm-lite/microsocks/ 1> /dev/null 2> /dev/null
git clone http://github.com/rofl0r/microsocks.git 1> /dev/null 2> /dev/null
cd /etc/adm-lite/microsocks/
make 1> /dev/null 2> /dev/null
make install 1> /dev/null 2> /dev/null
cd /root
echo -e "\033[1m⎇⇥ DIGITE UM NOME DE USUÁRIO NOVO\033[0m"
read -p ": " microuser
useradd --shell /usr/sbin/nologin $microuser
echo -e "\033[1m⎇⇥ ASIGNA UM SENHA PARA A CONTA MICROSOCKS, REPITELO DOIS VECES\033[0m"
passwd $microuser
echo -e "\033[1m⎇⇥ DIGITE O MISMO SENHA ATRIBUÍDO NOVAMENTE\033[0m"
read -p ": " clavemicro
echo -e "\033[1m⎇⇥ DIGITE UMA PORTA LIVRE PARA MICROSOCKS\033[0m"
read -p ": " puertomicro
if lsof -Pi :$puertomicro -sTCP:LISTEN -t >/dev/null ; then
echo $'\033[1m'"JÁ ESTÁ EM USO ESSA PORTA"$'\033[0m'
else
screen -dmS micro microsocks -1 -i 0.0.0.0 -p $puertomicro -u $microuser -P $clavemicro -b bindaddr
msg -bar3
echo -e "\033[1m⌬ SERVIDOR Socks5 [ MICROSOCKS ] INICIADO\033[0m"
echo -e "\033[1m⌁ IP : $MYIP\033[0m"
echo -e "\033[1m⌁ PORTA : $puertomicro\033[0m"
echo -e "\033[1m⌁ USUÁRIO : $microuser\033[0m"
echo -e "\033[1m⌁ SENHA : $clavemicro\033[0m"
fi
}
function socks5alter(){
echo -e "\033[1mINSTALANDO SOCKD ESPERE...\033[0m"
cd /etc/adm-lite/ 1> /dev/null 2> /dev/null
rm /etc/adm-lite/dante-1.4.1.tar.gz 1> /dev/null 2> /dev/null
wget --no-check-certificate https://www.inet.no/dante/files/dante-1.4.1.tar.gz 1> /dev/null 2> /dev/null
tar -zxvf dante-1.4.1.tar.gz 1> /dev/null 2> /dev/null
cd /etc/adm-lite/dante-1.4.1/ 1> /dev/null 2> /dev/null
mkdir /home/dante 1> /dev/null 2> /dev/null
./configure --prefix=/home/dante 1> /dev/null 2> /dev/null
make 1> /dev/null 2> /dev/null
make install 1> /dev/null 2> /dev/null
wget -O /home/dante/danted.conf https://www.dropbox.com/s/fn2f2useeeh52vo/dante.txt 1> /dev/null 2> /dev/null
echo -e "\033[1mDIGITE UMA PORTA PARA SOCKD\033[0m"
read -p ": " sockcincox
if lsof -Pi :$sockcincox -sTCP:LISTEN -t >/dev/null ; then
echo $'\033[1m'"JÁ ESTÁ EM USO ESSA PORTA"$'\033[0m'
else
sed -i '2i internal: 0.0.0.0 port = '"$sockcincox"'' /home/dante/danted.conf
sed -i '3i external: '"$MYIP"'' /home/dante/danted.conf
#
echo $'\033[1m'"FINALIZANDO INSTALAÇÃO"$'\033[0m'
screen -dmS sockdx /home/dante/sbin/sockd -f /home/dante/danted.conf
#¿
menu
fi
}
function socks5(){
echo -e "\033[1mINSTALANDO Socks5 ESPERE...\033[0m"
apt remove dante-server -y 1> /dev/null 2> /dev/null
apt purge dante-server -y 1> /dev/null 2> /dev/null
apt install dante-server -y 1> /dev/null 2> /dev/null
#rm /etc/danted.conf 1> /dev/null 2> /dev/null
#cp /etc/adm-lite/danted.conf /etc/danted.conf 1> /dev/null 2> /dev/null
echo -e "\033[1mDIGITE UMA PORTA PARA Socks5\033[0m"
read -p ": " sockcinco
if lsof -Pi :$sockcinco -sTCP:LISTEN -t >/dev/null ; then
echo $'\033[1m'"JÁ ESTÁ EM USO ESSA PORTA"$'\033[0m'
else
sed -i '5i internal: 0.0.0.0 port = '"$sockcinco"'' /etc/danted.conf
sed -i '6i external: '"$ip"'' /etc/danted.conf
#
echo $'\033[1m'"FINALIZANDO INSTALAÇÃO"$'\033[0m'
systemctl restart danted
#
menu
fi
}

extras