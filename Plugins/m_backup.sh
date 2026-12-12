#!/bin/bash

if [[ -s /bin/ejecutar/msg ]]; then
    source /bin/ejecutar/msg
elif [[ -s /etc/adm-lite/msg ]]; then
    source /etc/adm-lite/msg
elif [[ -s /etc/ADMcgh/bin/styles.cpp ]]; then
    source /etc/ADMcgh/bin/styles.cpp
elif [[ -s /etc/adm-lite/styles.cpp ]]; then
    source /etc/adm-lite/styles.cpp
else
    source <(curl -sSL https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/styles/styles.cpp 2>/dev/null) 2>/dev/null || true
fi

# Fallback definitions
if ! declare -f msg >/dev/null 2>&1; then
    msg() {
        case "$1" in
            -bar|-bar2|-bar3|-bar4|-blue|-br) echo -e "\033[1;33m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m" ;;
            -verd|-nverd) echo -e "\033[1;32m${2}\033[0m" ;;
            -verm|-verm2|-verm3) echo -e "\033[1;31m${2}\033[0m" ;;
            -ama|-nama) echo -e "\033[1;33m${2}\033[0m" ;;
            -bra) echo -e "\033[1;37m${2}\033[0m" ;;
            *) echo -e "${2}" ;;
        esac
    }
fi
if ! declare -f print_center >/dev/null 2>&1; then
    print_center() { echo -e "$*"; }
fi
tittle() {
    clear
    msg -bar3
    local vl=""
    [[ -f /etc/adm-lite/v-local.log ]] && vl="$(cat /etc/adm-lite/v-local.log 2>/dev/null)"
    [[ -z "$vl" && -f /etc/ADMcgh/v-local.log ]] && vl="$(cat /etc/ADMcgh/v-local.log 2>/dev/null)"
    echo -e "\033[1;44;44m   \033[1;33m=====>>►► 🐲 TURBOGH 💥 VPS 🐲 ◄◄<<=====\033[0m \033[1;33m[${vl:-V4}]"
    msg -bar3
}

clear

dir_user="/userDIR"
dir="/etc/adm-lite"

fun_ip () {
  if [[ -e /bin/ejecutar/IPcgh ]]; then
    IP="$(cat /bin/ejecutar/IPcgh)"
  else
    MEU_IP=$(ip addr | grep 'inet' | grep -v inet6 | grep -vE '127\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}' | grep -o -E '[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}' | head -1)
    MEU_IP2=$(wget -qO- ipv4.icanhazip.com)
    [[ "$MEU_IP" != "$MEU_IP2" ]] && IP="$MEU_IP2" && echo "$MEU_IP2" || IP="$MEU_IP" && echo "$MEU_IP"
    echo "$MEU_IP2" > /bin/ejecutar/IPcgh
	IP="$MEU_IP2"
  fi
local _netCAT="$(netstat -tunlp)"
_SFTP="$(lsof -V -i tcp -P -n | grep -v "ESTABLISHED" |grep -v "COMMAND" | grep "LISTEN" | grep apache2)"
[[ -z ${_SFTP} ]] && _SFTP="$(lsof -V -i tcp -P -n | grep -v "ESTABLISHED" |grep -v "COMMAND" | grep "LISTEN" | grep nginx)"
portFTP=$(echo -e "$_SFTP" |cut -d: -f2 | cut -d' ' -f1 | uniq)
[[ -z ${portFTP} ]] && portFTP='X0'
export portFTP=$(echo ${portFTP} | sed 's/\s\+/,/g' | cut -d , -f1)
}


removeonline(){
i=1
    [[ -d /var/www/html ]] && [[ -e /var/www/html/$arquivo_move ]] && rm -rf /var/www/html/$arquivo_move > /dev/null 2>&1
    [[ -e /var/www/$arquivo_move ]] && rm -rf /var/www/$arquivo_move > /dev/null 2>&1
    print_center -verd "${cor[5]}EXTRAXION BEM-SUCEDIDA BEM-SUCEDIDA"
    msg -bar3
	print_center -verd "ENVIANDO"
	subironline
}   
subironline(){
[ ! -d /var ] && mkdir /var
[ ! -d /var/www ] && mkdir /var/www
[ ! -d /var/www/html ] && mkdir /var/www/html
[ ! -e /var/www/html/index.html ] && touch /var/www/html/index.html
[ ! -e /var/www/index.html ] && touch /var/www/index.html
chmod -R 755 /var/www
cp $HOME/$arquivo_move /var/www/$arquivo_move
cp $HOME/$arquivo_move /var/www/html/$arquivo_move
cp $HOME/$arquivo_move /var/www/$arquivo_move.html
cp $HOME/$arquivo_move /var/www/html/$arquivo_move.html
service apache2 restart &>/dev/null
service nginx restart &>/dev/null
fun_ip
msg -bar3
print_center -verd "PARA RESTAURAR USA \n\n http://$IP:${portFTP}/$arquivo_move\n\n"
msg -bar3
print_center -verm2 "PARA VISUALIZAR NA WEB \n\n http://$IP:${portFTP}/$arquivo_move.html\n\n"
msg -bar3
print_center -verd "${cor[5]}CARREGAMENTO BEM-SUCEDIDA!"
msg -bar3
read -p $'\033[1m'"PRESSIONE ENTER PARA RETORNAR"$'\033[0m'
}
tittle
print_center -verm2 'AVISO!!!\n LEMBRE-SE QUE O BACKUP DEVE SER ALMACENADO \n FORA DO VPS PARA EVITAR PERDIDAS \n UMA VEZ RESTAURADO O SERVIDOR RECUPERA O \n ARQUIVO, SEJA ONLINE OU LOCAL !'
msg -bar3
echo -e "\033[1;35m [${cor[2]:-\033[1;32m}01\033[1;35m]\033[1;33m ${flech:-➮}${cor[3]:-\033[1;33m} SALVAR BACKUP DE USUÁRIOS   \033[1;31m[ $(msg -verm2 ' ONLINE') \033[1;31m]"
echo -e "\033[1;35m [${cor[2]:-\033[1;32m}02\033[1;35m]\033[1;33m ${flech:-➮}${cor[3]:-\033[1;33m} RESTAURAR USUÁRIOS   \033[1;31m[ $(msg -verd ' ONLINE') \033[1;31m]"
echo -e "\033[1;35m [${cor[2]:-\033[1;32m}03\033[1;35m]\033[1;33m ${flech:-➮}${cor[3]:-\033[1;33m} RESTAURAR USUÁRIOS   \033[1;31m[ $(msg -verd ' LOCAL') \033[1;31m]"
msg -bar3
echo -e " \033[1;35m [${cor[2]:-\033[1;32m}0\033[1;35m]\033[1;33m ${flech:-➮} $(msg -bra "\033[1;41m[ VOLTAR ]\e[0m")"
msg -bar3
read -p $'\033[1m'"ESCOLHA: "$'\033[0m' option

function backup_de_usuarios(){
fun_ip
clear&&clear
msg -bar3
print_center -verd '  \e[97m\033[1;41m NOME DE ARQUIVO WEB ARQUIVO\033[0m'
msg -bar3
print_center -verm2 ' ESTE NOME SERÁ O ARQUIVO FINAL \n PARA PODER SER RESTAURDO EM OUTRO SERVIDOR \n LEMBRE-SE NÃO INSERIR ESPAÇOS, JÁ QUE \n TAMBÉM SERÁ O NOME DO ARQUIVO WEB'
msg -bar3
print_center -verd ' NÃO SE RESPALDAN ** OPENVPN FILES **'
msg -bar3
echo -ne "[\033[1;31m${TTcent}\033[1;33m]\033[1;31m \033[1;33m"
echo -e "\033[1;33mDIGITE NOME DO ARQUIVO ( USUARIOXYZ ) \033[0m"
msg -bar3
read -p $'\033[1m'" EXEMPLO: CHUMOGH : "$'\033[0m' name
[[ -z ${name} ]] && name='UsuarioXYZ'
bc="$HOME/$name"
arquivo_move="$name"
clear
i=1
[[ -e $bc ]] && rm $bc
echo -e "\033[1;37mHACIENDO BACKUP DE USUÁRIOS...\033[0m"
msg -bar3
[[ -e /bin/ejecutar/token ]] && passTK=$(cat < /bin/ejecutar/token)
#for user in `awk -F : '$3 > 900 { print $1 }' /etc/passwd |grep -v "nobody" |grep -vi polkitd |grep -vi systemd-[a-z] |grep -vi systemd-[0-9] |sort`
for user in `cat "/etc/passwd"|grep 'home'|grep 'false'|grep -v 'syslog' | cut -d: -f1 |sort`
do
[[ -e $dir$dir_user/$user ]] && {
####################VALIDACION DE SCRIPT#####################
pass="$(cat $dir$dir_user/$user | grep "senha" | awk '{print $2}')"
limite=$(cat $dir$dir_user/$user | grep "limite" | awk '{print $2}')
[[ $limite = @(HWID|TOKEN) ]] && NameTKID=${pass} || NameTKID=${pass}
data=$(cat $dir$dir_user/$user | grep "data" | awk '{print $2}')
data_sec=$(date +%s)
data_user=$(chage -l "$user" |grep -i co |awk -F ":" '{print $2}')
data_user_sec=$(date +%s --date="$data_user")
variavel_soma=$(($data_user_sec - $data_sec))
dias_use=$(($variavel_soma / 86400))
if [[ "$dias_use" -le 0 ]]; 
then
dias_use=0
fi
sl=$((dias_use + 1))
i=$((i + 1))
[[ -z "$limite" ]] && limite="5"
echo -e "\033[1;31m [ SCRIPT ] \033[1;37m \033[0m"
####################VALIDACION DE SCRIPT#####################
} || {
####################VALIDACION DE PASSWD#####################
linea=$(cat /etc/passwd | grep -w ${user})
limite="$(cat /etc/passwd | grep -w ${user} | awk -F ':' '{split($5, a, ","); print a[1]}')"
if [[ "${linea}" =~ ,([^:]+): ]]; then
        NameTKID="${BASH_REMATCH[1]}"
fi
[[ -z "$limite" ]] && limite="5"
data_sec=$(date +%s)
data_user=$(chage -l "$user" |grep -i co |awk -F ":" '{print $2}')
data_user_sec=$(date +%s --date="$data_user")
variavel_soma=$(($data_user_sec - $data_sec))
dias_use=$(($variavel_soma / 86400))
[[ "$dias_use" -le 0 ]] && dias_use=0
sl=$((dias_use + 1))
i=$((i + 1))
echo -e "\033[1;31m [ SISTEMA ] \033[1;37m\033[0m"
#read -p "Introduzca la contraseña manualmente o pulse ENTER: " pass
#[[ -z "$pass" ]] && pass="$user"
####################VALIDACION DE PASSWD#####################
}
[[ $(echo $limite) = "HWID" ]] && echo "$user:$user:HWID:$sl:$NameTKID" >> $bc && echo -e "\033[1;37mUSUÁRIO $NameTKID \033[1;35m [\033[1;36m$limite\033[1;35m]\033[1;31m BACKUP [\033[1;31mOK\033[1;37m] COM $sl DIAS\033[0m"
[[ $(echo $limite) = "TOKEN" ]] && echo "$user:$passTK:TOKEN:$sl:$NameTKID" >> $bc && echo -e "\033[1;37mUSUÁRIO $NameTKID \033[1;35m [\033[1;36m$limite\033[1;35m]\033[1;31m BACKUP [\033[1;31mOK\033[1;37m] COM $sl DIAS\033[0m"
[[ "$limite" =~ ^[0-9]+$ ]] && echo "$user:$NameTKID:$limite:$sl:$NameTKID" >> $bc && echo -e "\033[1;37mUSUÁRIO $user \033[1;35m [\033[1;36mSSH\033[1;35m]\033[1;31m BACKUP [\033[1;31mOK\033[1;37m] COM $sl DIAS\033[0m"
#sleep .2s
done
msg -bar3
echo -e "\033[1;31mBACKUP CONCLUÍDO !!!\033[0m"
echo " "
echo -e "\033[1;37mOS USUÁRIOS $i ESTÁ NO ARQUIVO \033[1;31m $bc \033[1;37m\033[0m"
}

extractor(){

echo hola

}


function restaurar_usuarios(){
cd $HOME
clear&&clear
msg -bar3
print_center -verd '  \e[97m\033[1;41m LINK DE ARQUIVO WEB ARQUIVO\033[0m'
msg -bar3
print_center -verm2 ' AQUI VAI O LINK DO ARQUIVO \n PARA PODER SER RESTAURDO PEGALO AQUI \n LEMBRE-SE NÃO INSERIR CARACTERES ESPECIAIS'
msg -bar3
print_center -verd ' NÃO SE RESTAURAM ** OPENVPN FILES **'
msg -bar3
echo -ne "[\033[1;31m${TTcent}\033[1;33m]\033[1;31m \033[1;33m"
echo -ne "\033[1;33mDIGITE LINK DO ARQUIVO \033[0m"
read -p " : " url1
wget -q -O recovery $url1 && echo -e "\033[1;31m- \033[1;32mARQUIVO SUCESSO!\033[0m" || echo -e "\033[1;31m- \033[1;31mARQUIVO FALHA\033[0m"
#echo -n "Escriba el directorio del archivo Backup: "
echo -e "\033[1;37mRESTAURANDO USUÁRIOS...\033[0m"
[[ -e $HOME/recovery ]] && arq="$HOME/recovery" || return 	
for user in `cat $arq`
do
USER=$(echo "$user" |awk -F : '{print $1}')
CLAVE=$(echo "$user" |awk -F : '{print $2}')
LIMITE=$(echo "$user" |awk -F : '{print $3}')
DIAS=$(echo "$user" |awk -F : '{print $4}')
NameTKID=$(echo "$user" |awk -F : '{print $5}')
valid=$(date '+%C%y-%m-%d' -d " +$DIAS days")
datexp=$(date "+%d/%m/%Y" -d " +$DIAS days")
if cat /etc/passwd |grep $USER: 1> /dev/null 2>/dev/null
then
echo -e "\033[1;37m\033[1;31m$USER \033[1;37mEXISTE: \033[1;31m${CLAVE}  [\033[1;31mFAILED\033[1;37m]\033[0m" > /dev/null
else
add_new_user "${USER}" "${CLAVE}" "${DIAS}" "${LIMITE}" n n "${NameTKID}"
	if [ $? = 1 ]; then
	  [[ ${LIMITE} = "HWID" ]] && {
	  echo "senha: $NameTKID" > /etc/adm-lite/userDIR/$USER
	  echo -e "\033[1;31m$NameTKID \033[1;37mRESTAURAR: \033[1;31m$LIMITE - \033[1;37m[\033[1;31mOK\033[1;37m] \033[1;37mCOM\033[1;31m ${DIAS} \033[1;37m DIAS\033[0m"
	  }
	  [[ ${LIMITE} = "TOKEN" ]] && {
	  echo "senha: $NameTKID" > /etc/adm-lite/userDIR/$USER
	  echo -e "\033[1;31m$NameTKID \033[1;37mRESTAURAR: \033[1;31m$LIMITE - \033[1;37m[\033[1;31mOK\033[1;37m] \033[1;37mCOM\033[1;31m ${DIAS} \033[1;37m DIAS\033[0m"
	  }
	  [[ ${LIMITE} =~ ^[0-9]+$ ]] && {
	  echo "senha: ${CLAVE}" > /etc/adm-lite/userDIR/$USER
	  echo -e "\033[1;31m$USER \033[1;37mRESTAURAR: \033[1;31m${CLAVE} - \033[1;37m[\033[1;31mOK\033[1;37m] \033[1;37mCOM\033[1;31m ${DIAS} \033[1;37m DIAS\033[0m"
	  }
	  echo "limite: $LIMITE" >> /etc/adm-lite/userDIR/$USER
	  echo "data: $valid" >> /etc/adm-lite/userDIR/$USER
	else
	  echo -e "\033[1;37m\033[1;31m$USER \033[1;37mESTADO  [\033[1;31mFAILED\033[1;37m]\033[0m" > /dev/null
	fi
fi
done
}

_resLOC () {

cd $HOME
echo $'\033[1m'"DIGITE A CAMINHO LOCAL DONDE VOCÊ TEM HOSPEDADO O ARQUIVO "$'\033[0m'
echo -e "  EJEMPLO : /root/file.txt "
read -p $'\033[1m'"COLE SEU CAMINHO : "$'\033[0m' url1
[[ -e $url1 ]] && {
echo -e "\033[1m ARQUIVO ENCONTRADO \n\033[0m"
arq="$url1"
} || {
echo -e "\033[1m ARQUIVO NÃO ENCONTRADO \n\033[0m"
return
}
#echo -n "Escriba el directorio del archivo Backup: "
echo -e "\033[1;37mRESTAURANDO USUÁRIOS DE ... $arq\033[0m \n\033[0m"
msg -bar3
i=1;
for user in `cat $arq`
do
USER=$(echo "$user" |awk -F : '{print $1}')
CLAVE=$(echo "$user" |awk -F : '{print $2}')
LIMITE=$(echo "$user" |awk -F : '{print $3}')
DIAS=$(echo "$user" |awk -F : '{print $4}')
NameTKID=$(echo "$user" |awk -F : '{print $5}')
valid=$(date '+%C%y-%m-%d' -d " +$DIAS days")
datexp=$(date "+%d/%m/%Y" -d " +$DIAS days")
if cat /etc/passwd |grep $USER: 1> /dev/null 2>/dev/null
then
echo -e "\033[1;37m\033[1;31m$USER \033[1;37mEXISTE: \033[1;31m${CLAVE}  [\033[1;31mFAILED\033[1;37m]\033[0m" > /dev/null
else
#add_new_user "${USER}" "${CLAVE}" "${DIAS}" "${LIMITE}" "${newfile}" "${ovpnauth}"
[[ -z ${CLAVE} ]] && CLAVE=$USER
add_new_user "${USER}" "${CLAVE}" "${DIAS}" "${LIMITE}" n n "${NameTKID}"
	if [ $? = 1 ]; then
	  [[ ${LIMITE} = "HWID" ]] && {
	  echo "senha: $NameTKID" > /etc/adm-lite/userDIR/$USER
	  echo -e "\033[1;31m$NameTKID \033[1;37mRESTAURAR: \033[1;31m$LIMITE - \033[1;37m[\033[1;31mOK\033[1;37m] \033[1;37mCOM\033[1;31m ${DIAS} \033[1;37m DIAS\033[0m"
	  }
	  [[ ${LIMITE} = "TOKEN" ]] && {
	  echo "senha: $NameTKID" > /etc/adm-lite/userDIR/$USER
	  echo -e "\033[1;31m$NameTKID \033[1;37mRESTAURAR: \033[1;31m$LIMITE - \033[1;37m[\033[1;31mOK\033[1;37m] \033[1;37mCOM\033[1;31m ${DIAS} \033[1;37m DIAS\033[0m"
	  }
	  [[ ${LIMITE} =~ ^[0-9]+$ ]] && {
	  echo "senha: ${CLAVE}" > /etc/adm-lite/userDIR/$USER
	  echo -e "\033[1;31m$USER \033[1;37mRESTAURAR: \033[1;31m${CLAVE} - \033[1;37m[\033[1;31mOK\033[1;37m] \033[1;37mCOM\033[1;31m ${DIAS} \033[1;37m DIAS\033[0m"
	  }
	  echo "limite: $LIMITE" >> /etc/adm-lite/userDIR/$USER
	  echo "data: $valid" >> /etc/adm-lite/userDIR/$USER
	else
	  echo -e "\033[1;37m\033[1;31m$USER \033[1;37mESTADO  [\033[1;31mFAILED\033[1;37m]\033[0m" > /dev/null
	fi
fi
((i++));
done

}

case "$option" in
    1|01)
        backup_de_usuarios
        msg -bar3
        print_center -verm2 ' NOTA IMPORTANTE !!!\n LEMBRE-SE RESPALDAR ESTE ARQUIVO!'
        msg -bar3
        print_center -verd ' Si esta usando maquina, Montalo Online\n Para luego usar el Link del Fichero, y puedas .\nDescargarlo desde cualquier sitio con acceso WEB\n  Ejemplo : http://ip-del-vps:portFTP/tu-fichero '
        msg -bar3
        read -p $'\033[1m'" PRESSIONE ENTER PARA CARREGAR ONLINE"$'\033[0m'
        [[ -z $portFTP ]] && echo -e "\033[1mSERVIÇO FTP NÃO ATIVO \033[0m" || removeonline
        ;;
    2|02)
        restaurar_usuarios
        ;;
    3|03)
        _resLOC
        ;;
    0|*)
        exit 0
        ;;
esac

