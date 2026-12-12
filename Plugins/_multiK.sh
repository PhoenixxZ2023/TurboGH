#!/bin/bash

function chekKEY { return 0; }


# chekKEY bypassed

tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
tput cuu1 && tput dl1

msg -bar
echo -e "\033[1m${cor[4]} VERIFICAR ATIVIDADE MULTILOGUIN\033[0m"
msg -bar
sleep 2s
clear
echo
		echo -e "\033[1m		\033[4;31mNOTA IMPORTANTE\033[0m"
echo
msg -bar
		echo -e " \033[1;31mESTE CONTROLADOR MULTILOGIN, REGISTRA AS CONEXÕES\033[0m"
		echo -e "\033[1m QUE SE CONECTAN A ESTE SERVIDOR, VIA SSH , DROPBEAR, OPENVPN\033[0m"
		echo -e "\033[1m               SIM NOTAS MUCHAS RECONEXÕES\033[0m"
		echo -e "\033[1m     DESLIGA ESTA OPC, POR MÉTODOS INSTÁVEIS (RECOMENDADO)\033[0m"
		echo -e "\033[1m E CAUSAR PROBLEMAS EM FUTURAS INSTALAÇÕES.\033[0m"
msg -bar
read "PRESIONE ENTER PARA CONTINUAR"
clear&&clear
select_users
if [ "$select_name" = "" ]; then
return
fi
namer="$select_name"
[[ $(cat /etc/adm-lite/userDIR/$namer | grep "limite" | awk '{print $2}') = "HWID" ]] && nameFX="$(cat /etc/adm-lite/userDIR/$u | grep "senha" | awk '{print $2}')" || nameFX=$namer
[[ $(cat /etc/adm-lite/userDIR/$namer | grep "limite" | awk '{print $2}') = "TOKEN" ]] && nameFX="$(cat /etc/adm-lite/userDIR/$u | grep "senha" | awk '{print $2}')" || nameFX=$namer
msg -bar
echo -e "${cor[5]} REGISTRO SALVO EM /root/limiter.log"
msg -bar
#for _lim in $(cat /root/limiter.log | grep -w ${name}|  cut -d " " -f6 | cut -d "/" -f1); then
_dateIP="$(cat /root/limiter.log | grep -w ${namer}| grep -w $(date +%m/%d/%y) | head -1)" #cut -d " " -f6 | cut -d "/" -f1)"
_dateIU="$(cat /root/limiter.log | grep -w ${namer}| grep -w $(date +%m/%d/%y) | tail -1)" #cut -d " " -f6 | cut -d "/" -f1)"
_dateF="$(cat /root/limiter.log | grep -w ${namer}|  cut -d " " -f6 | cut -d "/" -f1)"
array="$(cat /root/limiter.log | grep -w ${namer}|  cut -d " " -f6 | cut -d "/" -f1)"
cantidad=${#array};
_l="$(cat /root/limiter.log|grep -w ${namer} | wc -l)"
numeroMayor=0
for i in $array; do          
[[ $i -gt $numeroMayor ]] && numeroMayor=$i
  let n++       
done      

echo -e "\033[1m## PRIMERA MULTICONEXION ESTIMADA O DIA DE HOY ${_dateIP} \033[0m"
echo -e "\033[1m## ÚLTIMA MULTICONEXION ESTIMADA O DIA DE HOY ${_dateIU} \033[0m"
echo -e "\033[1m##  EXCESO DE CONEXÕES : ${numeroMayor} A MAIS ALTA\033[0m"
echo -e " USUARIO : ${nameFX} tiene $(cat /root/limiter.log|grep -w ${namer} | wc -l) RECONEXIONES CON "
echo -e "\033[1m${cor[5]} ESCOLHA A OPÇÃO A ALTERAR DE $namer\033[0m"