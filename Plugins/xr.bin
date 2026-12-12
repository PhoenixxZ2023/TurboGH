rm -f /tmp/* &>/dev/null
ofus () {
unset txtofus
number=$(expr length $1)
for((i=1; i<$number+1; i++)); do
txt[$i]=$(echo "$1" | cut -b $i)
case ${txt[$i]} in
".")txt[$i]="x";;
"x")txt[$i]=".";;
"5")txt[$i]="s";;
"s")txt[$i]="5";;
"1")txt[$i]="@";;
"@")txt[$i]="1";;
"2")txt[$i]="?";;
"?")txt[$i]="2";;
"4")txt[$i]="0";;
"0")txt[$i]="4";;
"/")txt[$i]="K";;
"K")txt[$i]="/";;
esac
txtofus+="${txt[$i]}"
done
echo "$txtofus" | rev
}
clear
function chekKEY {
    return 0
}
config="/etc/xray/config.json"
_v2=`if netstat -tunlp | grep xray 1> /dev/null 2> /dev/null; then
[[ -e ${config} ]] && echo -e "\033[1;32m[ INST \033[1;31m+ \033[1;32mWORK ] \033[0m"
else
[[ -e ${config} ]] && echo -e "\033[1;32m[ INST \033[1;31m+ \033[1;33mLOADING \033[1;32m] \033[0m" || echo -e "\033[1;32m[ \033[1;31mNÃO INST \033[1;32m] \033[0m"
fi`;
configLOCK="/etc/xray/config.json.lock"
temp="/etc/xray/temp.json"
CGHlog='/var/log/xray/access.log'
v2rdir="/etc/xr" && [[ ! -d $v2rdir ]] && mkdir $v2rdir
user_conf="/etc/xr/user" && [[ ! -e $user_conf ]] && touch $user_conf
backdir="/etc/xr/back" && [[ ! -d ${backdir} ]] && mkdir ${backdir}
tmpdir="$backdir/tmp"
[[ ! -e $v2rdir/conf ]] && echo "autBackup 0" > $v2rdir/conf
if [[ $(cat $v2rdir/conf | grep "autBackup") = "" ]]; then
echo "autBackup 0" >> $v2rdir/conf
fi
barra="\033[0;31m=====================================================\033[0m"
[[ -e /bin/ejecutar/msg ]] && source /bin/ejecutar/msg || source <(curl -sSL https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/styles/styles.cpp)
numero='^[0-9]+$'
hora=$(printf '%(%H:%M:%S)T')
fecha=$(printf '%(%D)T')
in_opcion(){
unset opcion
if [[ -z $2 ]]; then
msg -nazu " $1: " >&2
else
msg $1 " $2: " >&2
fi
read opcion
}
fun_bar () {
comando="$1"
in=' ['
en=' ] '
full_in="鉃??"
full_en='100%'
bar=("--------------------"
"=-------------------"
"]=------------------"
"[-]=-----------------"
"=[-]=----------------"
"-=[-]=---------------"
"--=[-]=--------------"
"---=[-]=-------------"
"----=[-]=------------"
"-----=[-]=-----------"
"------=[-]=----------"
"-------=[-]=---------"
"--------=[-]=--------"
"---------=[-]=-------"
"----------=[-]=------"
"-----------=[-]=-----"
"------------=[-]=----"
"-------------=[-]=---"
"--------------=[-]=--"
"---------------=[-]=-"
"----------------=[-]="
"-----------------=[-]"
"------------------=["
"-------------------="
"------------------=["
"-----------------=[-]"
"----------------=[-]="
"---------------=[-]=-"
"--------------=[-]=--"
"-------------=[-]=---"
"------------=[-]=----"
"-----------=[-]=-----"
"----------=[-]=------"
"---------=[-]=-------"
"--------=[-]=--------"
"-------=[-]=---------"
"------=[-]=----------"
"-----=[-]=-----------"
"----=[-]=------------"
"---=[-]=-------------"
"--=[-]=--------------"
"-=[-]=---------------"
"=[-]=----------------"
"[-]=-----------------"
"]=------------------"
"=-------------------"
"--------------------");
in="\033[1;33m$in\033[0m"
en="\033[1;33m$en\033[0m"
full_in="\033[1;31m$full_in"
full_en="\033[1;32m$full_en\033[0m"
_=$(
$comando > /dev/null 2>&1
) & > /dev/null
pid=$!
while [[ -d /proc/$pid ]]; do
for i in "${bar[@]}"; do
echo -ne "\r $in"
echo -ne "\033[1mESPERE $en $in \033[1;31m$i\033[0m"
echo -ne " $en"
sleep 0.2
done
done
echo -e " $full_in $full_en"
sleep 0.2s
}
usrCONEC() {
[[ $log0 -le 1 ]] && {
unset Users USERauth users UConc
xray clean &> /dev/null && let log0++ && clear
}
msg -bar3
echo -e ""
echo -e "\033[1m ESPERANDO À VERIFICAÇÃO DE IPS E USUÁRIOS \033[0m"
echo -e "\033[1m      ESPERE UM MOMENTO POR FAVOR $log0\033[0m"
echo -e ""
msg -bar3
fun_bar
msg -bar3
sleep 5s
clear&&clear
title2
msg -bar3
users="$(cat $config | jq -r .inbounds[].settings.clients[].email)"
IP_tconex=$(netstat -nap | grep "$v2rayports"| grep xray | grep ESTABLISHED | grep tcp6 | awk {'print $5'}| awk -F ":" '{print $1}' | sort | uniq)
n=1
[[ -z $IP_tconex ]] && echo -e "\033[1m NÃO HÁ USUÁRIOS CONECTADOS!\033[0m"
for i in $IP_tconex
do
USERauth=$(cat ${CGHlog} | grep $i | grep accepted |awk '{print $7}'| sort | uniq)
Users+="$USERauth\n"
done
echo -e " N) -|- USER -|- CONEXIONES "|column -t -s '-'
msg -bar3
for U in $users
do
CConT=$(echo -e "$Users" | grep $U |wc -l)
[[ $CConT = 0 ]] && continue
UConc+=" $n) -|- $U -|- $CConT\n"
let n++
done
echo -e "$UConc"|column -t -s '-'
msg -bar3
continuar
read foo
}
install_ini () {
sudo apt-get install software-properties-common -y
add-apt-repository universe
apt update -y; apt upgrade -y
clear
msg -bar3
echo -e "\033[1m\033[92m        -- INSTALANDO PACOTES NECESSÁRIOS -- \033[0m"
msg -bar3
[[ $(dpkg --get-selections|grep -w "bc"|head -1) ]] || apt-get install bc -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "bc"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "bc"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO BC................... $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "uuid-runtime"|head -1) ]] || sudo apt-get install uuid-runtime -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "uuid-runtime"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "uuid-runtime"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO UUID-RUNTIME......... $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "python"|head -1) ]] || apt-get install python -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "python"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "python"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO PYTHON............... $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "python-pip"|head -1) ]] || apt-get install python-pip -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "python-pip"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "python-pip"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO PYTHON-PIP........... $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "python3"|head -1) ]] || apt-get install python3 -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "python3"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "python3"|head -1) ]] && ESTATUS=`echo -e "\033[1m\e[3;32mINSTALADO\e[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO python3.............. $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "python3-pip"|head -1) ]] || apt-get install python3-pip -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "python3-pip"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "python3-pip"|head -1) ]] && ESTATUS=`echo -e "\033[1m\e[3;32mINSTALADO\e[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO python3-PIP.......... $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "qrencode"|head -1) ]] || apt-get install qrencode -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "qrencode"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "qrencode"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO QRENCODE............. $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "jq"|head -1) ]] || apt-get install jq -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "jq"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "jq"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO JQ................... $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "curl"|head -1) ]] || apt-get install curl -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "curl"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "curl"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO CURL................. $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "npm"|head -1) ]] || apt-get install npm -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "npm"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "npm"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO NPM.................. $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "nodejs"|head -1) ]] || apt-get install nodejs -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "nodejs"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "nodejs"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO NODEJS............... $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "socat"|head -1) ]] || apt-get install socat -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "socat"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "socat"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO SOCAT................ $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "netcat"|head -1) ]] || apt-get install netcat -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "netcat"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "netcat"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO NETCAT............... $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "netcat-traditional"|head -1) ]] || apt-get install netcat-traditional -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "netcat-traditional"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "netcat-traditional"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO NETCAT-TRADITIONAL... $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "net-tools"|head -1) ]] || apt-get net-tools -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "net-tools"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "net-tools"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO NET-TOOLS............ $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "cowsay"|head -1) ]] || apt-get install cowsay -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "cowsay"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "cowsay"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO COWSAY............... $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "figlet"|head -1) ]] || apt-get install figlet -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "figlet"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "figlet"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO FIGLET............... $ESTATUS \033[0m"
apt-get install lolcat -y &>/dev/null
sudo gem install lolcat &>/dev/null
[[ $(dpkg --get-selections|grep -w "lolcat"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "lolcat"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO LOLCAT............... $ESTATUS \033[0m"
msg -bar3
echo -e "\033[1m\033[92m A INSTALAÇÃO DE PACOTES NECESSÁRIOS A FINALIZADO\033[0m"
msg -bar3
echo -e "\033[1m\033[97m SE A INSTALAÇÃO DE PACOTES TEM FALHAS\033[0m"
echo -ne "\033[1m\033[97m PODE TENTAR DE NOVO [S/N]: \033[0m"
read inst
[[ $inst = @(s|S|y|Y) ]] && install_ini
}
autB(){
if [[ ! $(cat $v2rdir/conf | grep "autBackup" | cut -d " " -f2) = "0" ]]; then
autBackup
fi
}
restore(){
clear
unset num
unset opcion
unset _res
if [[ -z $(ls $backdir) ]]; then
title "	NENHUM BACKUP ENCONTRADO"
sleep 0.5
return
fi
num=1
title "	   LISTA DE BACKUPS CRIADOS"
blanco "	      nom  \033[0;31m| \033[1;37mfechas \033[0;31m|  \033[1;37mhora"
msg -bar3
for i in $(ls $backdir); do
col "$num)" "$i"
_res[$num]=$i
let num++
done
msg -bar3
col "0)" "VOLVER"
msg -bar3
blanco " cual desea restaurar?" 0
read opcion
[[ $opcion = 0 ]] && return
[[ -z $opcion ]] && blanco "\n deves seleccionar una opcion!" && sleep 0.1 && return
[[ ! $opcion =~ $numero ]] && blanco "\n solo deves ingresar numeros!" && sleep 0.1 && return
[[ $opcion -gt ${#_res[@]} ]] && blanco "\n solo numeros entre 0 y ${#_res[@]}" && sleep 0.1 && return
mkdir $backdir/tmp
tar xpf $backdir/${_res[$opcion]} -C $backdir/tmp/
clear
title "	ARQUIVOS QUE SE RESTAURAM"
if rm -rf $config && cp $tmpdir/config.json $temp; then
sleep 0.1
echo "cat $temp | jq '.inbounds[].streamSettings.tlsSettings += {certificates:[{certificateFile:\"/data/xray.crt\",keyFile:\"/data/xray.key\"}]}' >> $config" | bash
chmod 777 $config
rm $temp
blanco " /etc/xray/config.json..." && verde "[ok]"
else
blanco " /etc/xray/config.json..." && rojo "[fail]"
fi
if rm -rf $user_conf && cp $tmpdir/user $user_conf; then
blanco " /etc/xr/user..." && verde "[ok]"
else
blanco " /etc/xr/user..." && rojo "[fail]"
fi
[[ -e $tmpdir/fullchain.cer ]] && mv $tmpdir/fullchain.cer $tmpdir/fullchain.crt
if rm -rf /data && mkdir /data && cp $tmpdir/*.crt /data/xray.crt && cp $tmpdir/*.key /data/xray.key; then
blanco " /data/xray.crt..." && verde "[ok]"
blanco " /data/xray.key..." && verde "[ok]"
else
blanco " /data/xray.crt..." && rojo "[fail]"
blanco " /data/xray.key..." && rojo "[fail]"
msg -bar3
echo -e "\033[1mVÁLIDA SEU CERTIFICADO SSL \033[0m"
xray tls
fi
rm -rf $tmpdir
msg -bar3
continuar
read foo
}
server(){
clear
if [[ $(npm ls -g | grep "http-server") = "" ]]; then
npm install --global http-server
clear
fi
if [[ $(ps x | grep "http-server" | grep -v grep) = "" ]]; then
screen -dmS online http-server /etc/xr/back/ --port 95 -s
title "	BACKUPS ONLINE"
col "su url:" "http://$(wget -qO- ipv4.icanhazip.com):95"
msg -bar3
continuar
read foo
else
killall http-server
title "	SERVIDOR PARADO..."
sleep 0.1
fi
}
autBackup(){
unset fecha
unset hora
unset tmp
unset back
unset cer
unset key
fecha=`date +%d-%m-%y`
hora=`date +%R`
tmp="$backdir/tmp" && [[ ! -d ${tmp} ]] && mkdir ${tmp}
local back="$backdir/v2r___${fecha}___${hora}.tar"
cer=$(cat /etc/xray/config.json | jq -r ".inbounds[].streamSettings.tlsSettings.certificates[].certificateFile")
key=$(cat /etc/xray/config.json | jq -r ".inbounds[].streamSettings.tlsSettings.certificates[].keyFile")
cp $user_conf $tmp
cp $config $tmp
[[ ! $cer = null ]] && [[ -e $cer ]] && cp $cer $tmp
[[ ! $key = null ]] && [[ -e $cer ]] && cp $key $tmp
cd $tmp
tar -cpf $back *
cp $back /var/www/html/v2rayBack.tar && echo -e "
Descargarlo desde cualquier sitio con acceso WEB
LINK : http://$(wget -qO- ifconfig.me):${portFTP}/v2rayBack.tar \033[0m
-------------------------------------------------------"
read -p $'\033[1m'"ENTER PARA CONTINUAR"$'\033[0m'
rm -rf $tmp
}
on_off_res(){
if [[ $(cat $v2rdir/conf | grep "autBackup" | cut -d " " -f2) = "0" ]]; then
echo -e "\033[1;31m[OFF]\033[0m"
else
echo -e "\033[1;92m[ON]\033[0m"
fi
}
blanco(){
[[ !  $2 = 0 ]] && {
echo -e "\033[1;37m$1\033[0m"
} || {
echo -ne " \033[1;37m$1:\033[0m "
}
}
verde(){
[[ !  $2 = 0 ]] && {
echo -e "\033[1;32m$1\033[0m"
} || {
echo -ne " \033[1;32m$1:\033[0m "
}
}
rojo(){
[[ !  $2 = 0 ]] && {
echo -e "\033[1;31m$1\033[0m"
} || {
echo -ne " \033[1;31m$1:\033[0m "
}
}
col(){
nom=$(printf '%-55s' "\033[0;92m${1} \033[0;31m>> \033[1;37m${2}")
echo -e "	$nom\033[1;31m${3}   \033[1;92m${4}\033[0m"
}
col2(){
echo -e " \033[1;91m$1\033[0m \033[1;37m$2\033[0m"
}
vacio(){
blanco "\n no se puede ingresar campos vacios..."
}
cancelar(){
echo -e "\033[1m\n \033[3;49;31mINSTALAÇÃO CANCELADA...\033[0m"
}
continuar(){
echo -e "\033[1m \033[3;49;32mENTER PARA CONTINUAR...\033[0m"
}
title2(){
local _STATUS="$(lsof -V -i tcp -P -n | grep -v "ESTABLISHED" |grep -v "COMMAND" | grep "LISTEN")"
_SFTP="$(echo -e "$_STATUS" | grep apache2)"
[[ -z ${_SFTP} ]] && _SFTP="$(echo -e "$_STATUS" | grep nginx)"
portFTP=$(echo -e "$_SFTP" |cut -d: -f2 | cut -d' ' -f1 | uniq)
portFTP=$(echo ${portFTP} | sed 's/\s\+/,/g' | cut -d , -f1)
v2rayports=`echo -e "$_STATUS" | grep xray | awk '{print substr($9,3); }'` > /dev/null 2>&1
v2rayports=$(echo $v2rayports | awk {'print $1'})
# --- FIX: detectar tambien puertos UDP (mKCP / QUIC) ---
[[ -z $v2rayports ]] && v2rayports=$(ss -ulnp 2>/dev/null | grep '"xray"' | awk '{print $4}' | awk -F: '{print $NF}' | sort -u | head -1)
local _tconex=$(netstat -nap | grep "$v2rayports" | grep xray | grep ESTABLISHED| grep tcp6 | awk {'print $5'} | awk -F ":" '{print $1}' | sort | uniq | wc -l)
local v1=$(cat /etc/adm-lite/v-local.log)
local v2=$(cat /bin/ejecutar/v-new.log)
msg -bar3
[[ $v1 = $v2 ]] && echo -e "\033[1m   \e[97m\033[1;44m MENU XRAY LITE [$v1] POWER POR @CHUMOGH \033[0m" || echo -e "\033[1m \e[97m\033[1;44m MENU XRAY LITE POWER POR @CHUMOGH [$v1] >> \033[1;92m[$v2] \033[0m"
[[ ! -z $v2rayports ]] && echo -e "\033[1m       \e[97m\033[1;44mPORTA ATIVO :\033[0m \033[3;32m$v2rayports\033[0m   \e[97m\033[1;44m ATIVOS:\033[0m \033[3;32m\e[97m\033[1;41m $_tconex \033[0m" ||  echo -e "\033[1m  \e[97m\033[1;41mERRO A INICIAR XRAY : \033[0m \033[3;32m FALHA\033[3;32m\033[0m"
}
title(){
msg -bar3
blanco "$1"
msg -bar3
}
domain_check() {
ssl_install_fun
clear
msg -bar3
echo -e "   \033[1;49;37mGERADOR DE CERTIFICADO SSL/TLS\033[0m"
msg -bar3
echo -e " \033[1;49;37mDIGITE SEU DOMÍNIO (EX: midominio.com.AR)\033[0m"
echo -ne ' \033[3;49;31m>>>\033[0m '
read domain
echo -e "\033[1m\n \033[1;49;36mOBTENDO RESOLUÇÃO DNS DE SEU DOMÍNIO...\033[0m"
domain_ip=$(ping "${domain}" -c 1 | sed '1{s/[^(]*(//;s/).*//;q}')
echo -e "\033[1m\n \033[1;49;36mOBTENDO IP LOCAL...\033[0m"
local_ip=$(wget -qO- ipv4.icanhazip.com)
sleep 0.5
while :
do
if [[ $(echo "${local_ip}" | tr '.' '+' | bc) -eq $(echo "${domain_ip}" | tr '.' '+' | bc) ]]; then
clear
msg -bar3
echo -e " \033[1;49;37mSEU DOMÍNIO: ${domain}\033[0m"
msg -bar3
echo -e " \033[1;49;37mIP DOMÍNIO:\033[0m  \033[1;49;32m${domain_ip}\033[0m"
echo -e " \033[1;49;37mIP LOCAL:\033[0m    \033[1;49;32m${local_ip}\033[0m"
msg -bar3
echo -e "      \033[1;49;32mVERIFICAÇÃO BEM-SUCEDIDA\033[0m"
echo -e " \033[1;49;37mA IP DE SEU DOMÍNIO COINCIDE\n COM A IP LOCAL, DESEJA CONTINUAR?\033[0m"
msg -bar3
echo -ne " \033[1;49;37mSIM OU NÃO [S/N]:\033[0m \033[0m"
read opcion
case $opcion in
[Yy]|[Ss]) port_exist_check;;
[Nn]) cancelar && sleep 0.5;;
*) echo -e "\033[1m\n \033[1;49;37mSELECIONE (S) PARA SIM OU (N) PARA NÃO!\033[0m" && sleep 0.5 && continue;;
esac
else
clear
msg -bar3
echo -e " \033[1;49;37mSEU DOMÍNIO: ${domain}\033[0m"
msg -bar3
echo -e " \033[1;49;37mIP DOMÍNIO:\033[0m  \033[3;49;31m${domain_ip}\033[0m"
echo -e " \033[1;49;37mIP LOCAL:\033[0m    \033[3;49;31m${local_ip}\033[0m"
msg -bar3
echo -e "\033[1m      \033[3;49;31mVERIFICAÇÃO COM FALHA\033[0m"
echo -e "\033[1m \033[4;49;97mA IP DE SEU DOMÍNIO NÃO COINCIDE\033[0m\n         \033[4;49;97mCOM A IP LOCAL\033[0m"
msg -bar3
echo -e " \033[1;49;36m> ASEG煤RESE QUE SE AGREGO O REGISTRO\033[0m"
echo -e "\033[1m   (A) CORRETO AO NOME DE DOMÍNIO.\033[0m"
echo -e "\033[1m > ASEGURECE QUE SEU REGISTRO (A)\033[0m"
echo -e "\033[1m   NÃO POSEA ALGUM TIPO DE SEGURANÇA\033[0m"
echo -e "\033[1m   ADICCIONAL E QUE APENAS RESOLVA DNS.\033[0m"
echo -e "\033[1m > DE O CONTRÁRIO, V2ray NÃO SE PODE\033[0m"
echo -e "\033[1m   UTILIZAR NORMALMENTE...\033[0m"
msg -bar3
echo -e " \033[1;49;37mDESEJA CONTINUAR?\033[0m"
echo -ne "\033[1m SIM OU NÃO [S/N]:\033[0m \033[0m"
read opcion
case $opcion in
[Yy]|[Ss]) port_exist_check;;
[Nn]) cancelar && sleep 0.5;;
*) echo -e "\033[1m\n \033[1;49;37mSELECIONE (S) PARA SIM OU (N) PARA NÃO!\033[0m" && sleep 0.2 && continue;;
esac
fi
break
done
}
port_exist_check() {
while :
do
clear
msg -bar3
echo -e " \033[1;49;37mPARA A COMPILAÇÃO DO CERTIFICADO\033[0m"
echo -e "\033[1m SE REQUER QUE OS SEGUINTES PORTA\033[0m"
echo -e "\033[1m ESTEN LIVRES.\033[0m"
echo -e "        '80' '443'"
echo -e "\033[1m ESTE SCRIPT INTENTARA PARAR\033[0m"
echo -e "\033[1m QUALQUER PROSESO QUE ESTE\033[0m"
echo -e "\033[1m USANDO ESTAS PORTAS\033[0m"
msg -bar3
echo -e " \033[1;49;37mDESEJA CONTINUAR?\033[0m"
echo -ne " [S/N]:\033[0m "
read opcion
case $opcion in
[Ss]|[Yy])
ports=('80' '443')
clear
msg -bar3
echo -e "      \033[1;49;37mVERIFICANDO PORTAS...\033[0m"
msg -bar3
sleep 0.2
for i in ${ports[@]}; do
[[ 0 -eq $(lsof -i:$i | grep -i -c "listen") ]] && {
echo -e "\033[1m    \033[3;49;32m$i [OK]\033[0m"
} || {
echo -e "\033[1m    \033[3;49;31m$i [FALHA]\033[0m"
}
done
msg -bar3
for i in ${ports[@]}; do
[[ 0 -ne $(lsof -i:$i | grep -i -c "listen") ]] && {
echo -ne "       \033[1;49;37mLIBERANDO PORTA $i...\033[1;49;37m \033[0m"
lsof -i:$i | awk '{print $2}' | grep -v "PID" | xargs kill -9
echo -e "\033[1;49;32m[OK]\033[0m"
}
done
;;
[Nn]) cancelar && sleep 0.2 && break;;
*) echo -e "\033[1m\n \033[1;49;37mSELECIONE (S) PARA SIM OU (N) PARA NÃO!\033[0m" && sleep 0.2;;
esac
continuar
read foo
ssl_install
break
done
}
ssl_install() {
while :
do
if [[ -f "/data/xray.key" || -f "/data/xray.crt" ]]; then
clear
msg -bar3
echo -e " \033[1;49;37mJÁ EXISTEM ARQUIVOS DE CERTIFICADOS\033[0m"
echo -e "\033[1m NO DIRETÓRIO ATRIBUÍDO.\033[0m"
msg -bar3
echo -e " \033[1;49;37mENTER PARA CANCELAR A INSTALAÇÃO.\033[0m"
echo -e "\033[1m 'S' PARA EXCLUIR E CONTINUAR\033[0m"
msg -bar3
echo -ne "\033[1m OPÇÃO: \033[0m"
read ssl_delete
case $ssl_delete in
[Ss]|[Yy])
rm -rf /data/*
echo -e "\033[1m \033[3;49;32mARQUIVOS REMOVIDOS..!\033[0m"
sleep 0.2
;;
*) cancelar && sleep 0.2 && break;;
esac
fi
if [[ -f "$HOME/.acme.sh/${domain}_ecc/${domain}.key" || -f "$HOME/.acme.sh/${domain}_ecc/${domain}.cer" ]]; then
msg -bar3
echo -e " \033[1;49;37mJÁ EXISTE UM ARMAZENAR DE CERTIFICADO\033[0m"
echo -e "\033[1m BAIXO ESTE NOME DE DOMÍNIO\033[0m"
msg -bar3
echo -e " \033[1;49;37m'ENTER' CANSELA A INSTALAÇÃO\033[0m"
echo -e "\033[1m 'D' PARA EXCLUIR E CONTINUAR\033[0m"
echo -e "\033[1m 'R' PARA RESTAURAR O ARMAZENAMENTO CRT\033[0m"
msg -bar3
echo -ne "\033[1m OPÇÃO: \033[0m"
read opcion
case $opcion in
[Dd])
echo -e " \033[1;49;92mEXCLUINDO ARMAZENAMENTO CERT...\033[0m"
sleep 0.2
rm -rf $HOME/.acme.sh/${domain}_ecc
;;
[Rr])
echo -e " \033[1;49;92mRESTAURANDO CERTIFICADOS...\033[0m"
sleep 0.2
"$HOME"/.acme.sh/acme.sh --installcert -d "${domain}" --fullchainpath /data/xray.crt --keypath /data/xray.key --ecc
echo "cat $temp | jq '.inbounds[].streamSettings.tlsSettings += {certificates:[{certificateFile:\"/data/xray.crt\",keyFile:\"/data/xray.key\"}]}' | jq '.inbounds[] += {domain:\"$domi\"}' | jq '.inbounds[].streamSettings += {security:\"tls\"}' >> $config" | bash
restart_v2r
echo -e " \033[1;49;37mRESTAURACION COMPLETA...\033[0m\033[1;49;92m[OK]\033[0m"
break
;;
*) cancelar && sleep 0.2 && break;;
esac
fi
acme
break
done
}
ssl_install_fun() {
apt install socat netcat -y
curl https://get.acme.sh | sh
}
acme() {
clear
msg -bar3
echo -e " \033[1;49;37mCRIANDO NUEVOS CERTIFICADO SSL/TLS\033[0m"
msg -bar3
wget -O -  https://get.acme.sh | sh -s email=$corrio
msg -bar3
if "$HOME"/.acme.sh/acme.sh --issue -d "${domain}" --standalone -k ec-256 --force --test; then
echo -e "\033[1m\n           \033[1;49;37mSSL A TESTE DO CERTIFICADO\n SE EMITE COM 茅XITO E COMEÇA A EMISI贸N OFICIAL\033[0m\n\033[0m"
rm -rf "$HOME/.acme.sh/${domain}_ecc"
sleep 0.2
else
echo -e "\033[1m\n \033[4;49;31mERRO NA EMISI贸N DA TESTE DO CERTIFICADO SSL\033[0m"
msg -bar3
rm -rf "$HOME/.acme.sh/${domain}_ecc"
stop=1
fi
if [[ 0 -eq $stop ]]; then
if "$HOME"/.acme.sh/acme.sh --issue -d "${domain}" --standalone -k ec-256 --force; then
echo -e "\033[1m\n \033[1;49;37mSSL O CERTIFICADO SE GENERO COM 茅XITO\033[0m"
msg -bar3
sleep 0.2
[[ ! -d /data ]] && mkdir /data
if "$HOME"/.acme.sh/acme.sh --installcert -d "${domain}" --fullchainpath /data/xray.crt --keypath /data/xray.key --ecc --force; then
msg -bar3
mv $config $temp
echo "cat $temp | jq '.inbounds[].streamSettings.tlsSettings += {certificates:[{certificateFile:\"/data/xray.crt\",keyFile:\"/data/xray.key\"}]}' | jq '.inbounds[] += {domain:\"$domain\"}' | jq '.inbounds[].streamSettings += {security:\"tls\"}' >> $config" | bash
chmod 777 $config
rm $temp
restart_v2r
echo -e "\033[1m\n \033[1;49;37mA CONFIGURACI贸N DO CERTIFICADO É BEM-SUCEDIDA\033[0m"
msg -bar3
echo -e "      /data/xray.crt"
echo -e "      /data/xray.key"
msg -bar3
sleep 0.2
fi
else
echo -e "\033[1m\n \033[4;49;31mERRO AO GERAR O CERTIFICADO SSL\033[0m"
msg -bar3
rm -rf "$HOME/.acme.sh/${domain}_ecc"
fi
fi
continuar
read foo
}
restart_v2r(){
print_center -ama "REINICIANDO XRAY"
if [[ "$(xray restart|awk '{printf $3}')" = "success" ]]; then
print_center -verd "XRAY REINICIAR SUCCESS !"
msg -bar3
else
print_center -verm2 "XRAY REINICIAR FALHA !"
msg -bar3
return
fi
}
list(){
name=$(printf '%-25s' "$2")
fecha=$(printf '%-10s' "$3")
if [[ "$4" = "EXP" ]]; then
dias=$(msg -verm2 "[$4]")
else
dias=$(msg -verd "[$4]")
fi
echo -e "$(msg -verd " [$1]") $(msg -verm2 ">") $(msg -azu "$name") $(msg -verm2 "$fecha") $dias"
}
userDat(){
n=$(printf '%-5s' 'N°')
u=$(printf '%-25s' 'Usuarios')
f=$(printf '%-10s' 'fech exp')
msg -azu "  $n $u $f DIAS"
msg -bar3
}
list_user(){
unset seg
seg=$(date +%s)
userDat
users=$(jq '.inbounds[].settings.clients | length' $config)
for (( i = 0; i < $users; i++ )); do
user=$(jq -r --argjson a "$i" '.inbounds[].settings.clients[$a].email' < $config)
fecha=$(jq -r --argjson a "$i" '.inbounds[].settings.clients[$a].date' < $config)
[[ "$user" = "null" ]] && continue
seg_exp=$(date +%s --date="$fecha")
exp="$(($(($seg_exp - $seg)) / 86400))"
[[ "$exp" -lt "0" ]] && exp="EXP"
list "$i" "$user" "$fecha" "$exp"
l=$i
done
}
col2(){
msg -ne "$1" && msg -ama " $2"
}
vless(){
local _pid=$1
[[ ${_pid} = 0 ]] && return
ps=$(jq -r .inbounds[].settings.clients[$1].email $config) && [[ $ps = null ]] && ps="default"
[[ -z ${IP} ]] && IP=$(cat < /bin/ejecutar/IPcgh)
[[ -z ${IP} ]] && IP=$(wget -qO- ifconfig.me)
id=$(jq -r .inbounds[].settings.clients[$1].id $config)
aid=$(jq .inbounds[].settings.clients[$1].alterId $config)
add=$(jq -r .inbounds[].domain $config) && [[ $add = null ]] && add=$(cat < /bin/ejecutar/IPcgh)
host=$(jq -r .inbounds[].streamSettings.wsSettings.headers.Host $config) && [[ $host = null ]] && host='tu.sni.aqui'
net=$(jq -r .inbounds[].streamSettings.network $config)
port=$(jq .inbounds[].port $config)
tls=$(jq -r .inbounds[].streamSettings.security $config)
if [[ $net == "grpc" ]]; then
hType='gun'
path=$(jq -r '.inbounds[].streamSettings.grpcSettings.serviceName'  $config)
else
path=$(jq -r '.inbounds[].streamSettings.wsSettings.path' $config)
hType='none'
fi
title "DADOS DE USUÁRIO: $ps"
col2 "Remarks:" "$ps"
col2 "Address:" "$add"
col2 "Port:" "$port"
col2 "id:" "$id"
col2 "alterId:" "$aid"
col2 "security:" "none"
col2 "network:" "$net"
col2 "TLS:" "$tls"
[[ ! $host = '' ]] && col2 "Host/SNI:" "$host"
col2 "Head Type:" "$hType"
[[ $net == "grpc" ]] && col2 "ServiceName:" "$path" || col2 "Path:" "$path"
msg -bar3
local var="{\"v\":\"2\",\"ps\":\"$ps\",\"add\":\"$IP\",\"port\":$port,\"aid\":$aid,\"type\":\"$hType\",\"net\":\"$net\",\"path\":\"$path\",\"host\":\"$host\",\"id\":\"$id\",\"tls\":\"$tls\"}"
msg -ama "vmess://$(echo "$var"|jq -r '.|@base64')"
msg -bar3
read foo
}
vmess(){
local _pid=$1
local protocol="$(cat $config | jq -r .inbounds[].protocol)"
[[ ${_pid} = 0 ]] && return
ps=$(jq -r .inbounds[].settings.clients[$1].email $config) && [[ $ps = null ]] && ps="default"
[[ -z ${IP} ]] && IP=$(cat < /bin/ejecutar/IPcgh)
[[ -z ${IP} ]] && IP=$(wget -qO- ifconfig.me)
local id=$(jq -r .inbounds[].settings.clients[$1].id $config)
local aid=$(jq .inbounds[].settings.clients[$1].alterId $config)
local add=$(jq -r .inbounds[].domain $config) && [[ $add = null ]] && add=$(cat < /bin/ejecutar/IPcgh)
local host=$(jq -r .inbounds[].streamSettings.wsSettings.headers.Host $config) && [[ $host = null ]] && host='tu.sni.aqui'
local net=$(jq -r .inbounds[].streamSettings.network $config)
local port=$(jq .inbounds[].port $config)
local tls=$(jq -r .inbounds[].streamSettings.security $config)
local cryp=$(jq -r .inbounds[].settings.decryption $config)
if [[ $net == "grpc" ]]; then
local hType='gun'
local path=$(jq -r '.inbounds[].streamSettings.grpcSettings.serviceName'  $config)
_nameP='serviceName'
else
local path=$(jq -r '.inbounds[].streamSettings.wsSettings.path' $config)
local hType='none'
_nameP='path'
fi
title "DADOS DE USUÁRIO: $ps"
col2 "Remarks:" "$ps"
col2 "Domain:" "$add"
col2 "Address:" "$IP"
col2 "Port:" "$port"
col2 "id:" "$id"
col2 "alterId:" "$aid"
col2 "security:" "none"
col2 "network:" "$net"
col2 "TLS:" "$tls"
[[ ${protocol} = "vless" ]] && col2 "Encryption:" "$cryp"
[[ ! $host = '' ]] && col2 "Host/SNI:" "$host"
col2 "Head Type:" "$hType"
[[ $net == "grpc" ]] && col2 "ServiceName:" "$path" || col2 "Path:" "$path"
msg -bar3
[[ ${protocol} = "vless" ]] && {
local var="${id}@${IP}:${port}?encryption=${cryp}&security=${tls}&type=${net}&${_nameP}=${path}&host=${host}&mode=${hType}&sni=null#${ps}%3A${port}"
msg -ama "${protocol}://$(echo "$var")"
} || {
local var="{\"v\":\"2\",\"ps\":\"$ps\",\"add\":\"$IP\",\"port\":$port,\"aid\":$aid,\"type\":\"$hType\",\"net\":\"$net\",\"path\":\"$path\",\"host\":\"$host\",\"id\":\"$id\",\"tls\":\"$tls\"}"
msg -ama "${protocol}://$(echo "$var"|jq -r '.|@base64')"
}
}
add_user(){
clear && clear
title "CRIAR NOVO USUÁRIO XRAY"
list_user
back
echo -e "\033[1;37mSELECIONE O MODO DE CRIAÇÃO:\033[0m"
msg -bar3
col "1)" "Por Nombre (UUID automatico)"
col "2)" "Por Codigo/Token (UUID manual)"
msg -bar3
read -p $'\033[1m'"OPÇÃO: "$'\033[0m' modo
if [[ "$modo" = "0" ]]; then
return
elif [[ -z "$modo" ]]; then
msg -verm2 " OPÇÃO INVÁLIDA..."
sleep .5
return
fi
in_opcion "Nuevo Usuario"
opcion=$(echo "$opcion" | tr -d '[[:space:]]')
if [[ "$opcion" = "0" ]]; then
return
elif [[ -z "$opcion" ]]; then
tput cuu1 && tput dl1
msg -verm2 " NÃO SE PODE DIGITAR CAMPOS VACÍOS..."
sleep .5
return
elif [[ ! "$opcion" =~ $tx_num ]]; then
tput cuu1 && tput dl1
msg -verm2 " DIGITE APENAS LETRAS E NÚMEROS..."
sleep .5
return
elif [[ "${#opcion}" -lt "4" ]]; then
tput cuu1 && tput dl1
msg -verm2 " NOME DEMASIADO CORTO!"
sleep .5
return
elif [[ "$(jq -r '.inbounds[].settings.clients[].email' < $config | grep -w "$opcion")" ]]; then
tput cuu1 && tput dl1
msg -verm2 " ESTE NOME DE USUÁRIO JÁ EXISTE..."
sleep .5
return
fi
email="$opcion"
in_opcion "Dias de duracion"
opcion=$(echo "$opcion" | tr -d '[[:space:]]')
if [[ "$opcion" = "0" ]]; then
return
elif [[ ! "$opcion" =~ $numero ]]; then
tput cuu1 && tput dl1
msg -verm2 " DIGITE APENAS NÚMEROS"
sleep .5
return
fi
dias=$(date '+%y-%m-%d' -d " +$opcion days")
alterid=$(jq -r '.inbounds[].settings.clients[0].alterId' < $config)
if [[ "$modo" = "1" ]]; then
uuid=$(uuidgen)
elif [[ "$modo" = "2" ]]; then
intentos=0
while [[ $intentos -lt 3 ]]; do
read -p $'\033[1m'"DIGITE UUID PARA O USUÁRIO (DEIXAR VAZIO PARA TENTAR NOVAMENTE): "$'\033[0m' uuid
if [[ -n $uuid ]]; then
break
fi
((intentos++))
done
[[ -z $uuid ]] && uuid=$(uuidgen)
else
msg -verm2 " OPÇÃO INVÁLIDA..."
sleep .5
return
fi
var="{\"alterId\":${alterid},\"id\":\"${uuid}\",\"email\":\"${email}\",\"date\":\"${dias}\"}"
mv $config $temp
users=$(jq '.inbounds[].settings.clients | length' < $temp)
jq --argjson users "$users" --argjson var "$var" '.inbounds[].settings.clients[$users] += $var' < $temp > $config
echo "${email} | ${uuid} | ${dias}" >> $user_conf
chmod 777 $config
rm -rf $temp
msg -bar3
restart_v2r
vmess "$users"
msg -bar3
echo -e "\033[1m  ESTA CONFIG APENAS SE MOSTRA UMA VEZ AQUI \n SIM DESEJA VOLTAR A VERLA VE À OPÇÃO 4\033[0m"
msg -bar3
continuar
read foo
}
renew(){
clear&&clear
title "RENOVAR USUÁRIO XRAY"
list_user
back
in_opcion "Opcion"
del 2
opcion=$(echo "$opcion" | tr -d '[[:space:]]')
if [[ "$opcion" = "0" ]]; then
return
elif [[ ! "$opcion" =~ $numero ]]; then
del 2
print_center -verm2 "DIGITE APENAS NÚMEROS"
sleep .5
return
elif [[ "$opcion" -gt "$l" ]]; then
del 2
print_center -verm2 "DIGITE APENAS NÚMEROS ENTRE 0 E $l"
sleep .5
return
fi
user=$opcion && unset opcion
nombre=$(jq -r --argjson a "$user" '.inbounds[].settings.clients[$a].email' $config)
uuid=$(jq -r --argjson a "$user" '.inbounds[].settings.clients[$a].id' $config)
in_opcion "Dias de expiracion para $nombre"
opcion=$(echo "$opcion" | tr -d '[[:space:]]')
if [[ "$opcion" = "0" ]]; then
return
elif [[ ! "$opcion" =~ $numero ]]; then
del 1
print_center -verm2 "DIGITE APENAS NÚMEROS"
sleep .5
return
fi
dias=$(date '+%y-%m-%d' -d " +$opcion days") && unset opcion
mv $config $temp
jq --argjson a "$user" --arg b "$dias" '.inbounds[].settings.clients[$a] += {"date":$b}' < $temp > $config
sed -i "/${uuid}/d" $user_conf
echo "${nombre} | ${uuid} | $dias" >> $user_conf
chmod 777 $config
rm -rf $temp
restart_v2r
continuar
read foo
}
dell_user(){
clear&&clear
title "EXCLUIR USUÁRIOS"
list_user
back
in_opcion "Opcion"
opcion=$(echo "$opcion" | tr -d '[[:space:]]')
uuid=$(jq -r --argjson a "$opcion" '.inbounds[].settings.clients[$a].id' $config)
if [[ "$opcion" = "0" ]]; then
return
elif [[ ! "$opcion" =~ $numero ]]; then
tput cuu1 && tput dl1
msg -verm2 " DIGITE APENAS NÚMEROS"
sleep .5
return
fi
mv $config $temp
jq --argjson a "$opcion" 'del(.inbounds[].settings.clients[$a])' < $temp > $config
sed -i "/${uuid}/d" $user_conf
chmod 777 $config
rm -rf $temp
restart_v2r
continuar
read foo
}
autoDel(){
seg=$(date +%s)
while :
do
unset users
users=$(cat $config | jq .inbounds[].settings.clients[] | jq -r .email)
n=0
for i in $users
do
[[ ! $i = null ]] && {
DateExp="$(cat ${user_conf}|grep -w "${i}"|cut -d'|' -f3)"
seg_exp=$(date +%s --date="$DateExp")
[[ "$seg" -gt "$seg_exp" ]] && {
mv $config $temp
echo jq \'del\(.inbounds[].settings.clients[$n]\)\' $temp \> $config | bash
chmod 777 $config
rm $temp
continue
}
}
let n++
done
break
done
}
fun_lock(){
unset seg
local seg=$(date +%s)
while :
do
clear
users=$(cat $config | jq .inbounds[].settings.clients[] | jq -r .email)
title " BLOQUEAR USUÁRIO E ENVIÁ-LO AO LIMBOOOOO"
userDat
local n=1
for i in $users
do
unset DateExp
unset seg_exp
unset exp
[[ $i = null ]] || {
DateExp="$(cat ${user_conf}|grep -w "${i}"|cut -d'|' -f3)"
seg_exp=$(date +%s --date="$DateExp")
exp="[$(($(($seg_exp - $seg)) / 86400))]"
col "$n)" "$i" "$DateExp" "$exp"
local uid[$n]="$(cat ${user_conf}|grep -w "${i}"|cut -d'|' -f2|tr -d '[[:space:]]')"
local user[$n]=$i
local p=$n
let n++
}
done
msg -bar3
col "0)" "VOLVER"
msg -bar3
blanco "NUMERO DE USUARIO A BLOQUEAR" 0
read opcion
[[ -z $opcion ]] && vacio && sleep 0.3 && continue
[[ $opcion = 0 ]] && break
[[ ! $opcion =~ $numero ]] && {
blanco " solo numeros apartir de 1"
sleep 0.2
} || {
let n--
[[ $opcion -gt ${n} ]] && {
blanco "solo numero entre 1 y $n"
sleep 0.2
} || {
local LOCKDATA="$(cat ${user_conf}|grep -w "${user[$opcion]}"|cut -d'|' -f3)"
local tempo=$(date +%s --date="$LOCKDATA")
local dias="$(($(($tempo - $seg)) / 86400))"
[[ $opcion>=${p} ]] && {
echo "${user[$opcion]} | ${uid[$opcion]} | $(date '+%y-%m-%d' -d " +$dias days") |${dias}" >> $configLOCK
mv $config $temp
echo jq \'del\(.inbounds[].settings.clients[$opcion]\)\' $temp \> $config | bash
chmod 777 $config
sed -i "/${user[$opcion]}/d" $user_conf
rm $temp
chmod 777 $configLOCK
} || {
echo "${user[$opcion]} | ${uid[$opcion]} | $(date '+%y-%m-%d' -d " +$dias days") |${dias}" >> $configLOCK
mv $config $temp
echo jq \'del\(.inbounds[].settings.clients[$opcion]\)\' $temp \> $config | bash
chmod 777 $config
rm $temp
sed -i "/${user[$opcion]}/d" $user_conf
chmod 777 $configLOCK
clear
msg -bar3
blanco " USUARIO ${user[$opcion]} NUM: ${opcion} ENVIADO AL LIMBOOOO !!"
msg -bar3
restart_v2r
continuar
read foo
}
sleep 0.2
}
}
done
}
fun_unlock(){
while :
do
unset user n
clear
title " DESBLOQUEAR USUÁRIOS DO LIMBOOOOO!!!"
userDat
userEpx=$(cut -d " " -f1 $configLOCK)
n=1
for i in $userEpx
do
DateExp="$(cat ${configLOCK}|grep -w "${i}"|cut -d'|' -f4)"
col "$n)" "$i" "$DateExp DIAS" "\033[0;31m[LOCK]"
local uid[$n]="$(cat ${configLOCK}|grep -w "${i}"|cut -d'|' -f2|tr -d '[[:space:]]')"
local user[$n]=$i
local tiempito[$n]="$(cat ${configLOCK}|grep -w "${i}"|cut -d'|' -f4|tr -d '[[:space:]]')"
let n++
done
[[ -z ${user[1]} ]] && blanco "		No hay bloqueados!!!"
msg -bar3
col "0)" "VOLVER"
msg -bar3
blanco "NUMERO DE USUARIO A DESBLOQUEAR" 0
read opcion
[[ -z $opcion ]] && vacio && sleep 0.3 && continue
[[ $opcion = 0 ]] && break
[[ ! $opcion =~ $numero ]] && {
blanco " solo numeros apartir de 1"
sleep 0.2
} || {
[[ $opcion>=${n} ]] && {
let n--
blanco "solo numero entre 1 y $n"
sleep 0.2
} || {
local dias=${tiempito[$opcion]}
mv $config $temp
num=$(jq '.inbounds[].settings.clients | length' $temp)
aid=$(jq '.inbounds[].settings.clients[0].alterId' $temp)
echo "cat $temp | jq '.inbounds[].settings.clients[$num] += {alterId:${aid},id:\"${uid[$opcion]}\",email:\"${user[$opcion]}\"}' >> $config" | bash
sed -i "/${user[$opcion]}/d" ${configLOCK}
echo "${user[$opcion]} | ${uid[$opcion]} | $(date '+%y-%m-%d' -d " +$dias days")" >> $user_conf
chmod 777 $config
rm $temp
clear
msg -bar3
blanco " USUARIO ${user[$opcion]} RETIRADO DEL LIMBOOOOOOO!!"
msg -bar3
restart_v2r
sleep 0.2
continuar
read foo
}
}
done
}
_lo_un(){
clear
msg -bar3
echo -e "\033[1;35m [${cor[2]}1\033[1;35m]\033[1;33m ${flech}\033[1;33m [!] BLOQUEAR USUÁRIO XRAY \033[0m"
echo -e "\033[1;35m [${cor[2]}2\033[1;35m]\033[1;33m ${flech}\033[1;33m [!] DESBLOQUEAR USUÁRIO XRAY \033[0m"
msg -bar3
echo -e " \033[1;35m[${cor[2]}0\033[1;35m]\033[1;33m ${flech} $(msg -bra "\033[1;43m[ SAIR ]\e[0m")"
msg -bar3
selection=$(selection_fun 2)
case ${selection} in
1)
fun_lock
;;
2)
fun_unlock
;;
esac
}
view_user(){
clear&&clear
title "DADOS DE USUÁRIOS"
print_center -ama " COLCOA 0 PARA VER USUÁRIO ADMIN"
list_user
back
in_opcion "Opcion"
vmess "$opcion"
msg -bar3
continuar
read foo
}
alterid(){
while :
do
aid=$(jq '.inbounds[].settings.clients[0].alterId' $config)
clear
msg -bar3
blanco "        configuracion alterId"
msg -bar3
col2 "	alterid:" "$aid"
msg -bar3
col "x)" "VOLVER"
msg -bar3
blanco "NUEVO VALOR" 0
read opcion
[[ -z $opcion ]] && vacio && sleep 0.3 && break
[[ $opcion = x ]] && break
mv $config $temp
new=".inbounds[].settings.clients[0]"
echo jq \'$new += \{alterId:${opcion}\}\' $temp \> $config | bash
chmod 777 $config
rm $temp
clear
msg -bar3
blanco "Nuevo AlterId fijado"
msg -bar3
restart_v2r
continuar
read foo
done
}
port(){
while :
do
port=$(jq '.inbounds[].port' $config)
clear
msg -bar3
blanco "       configuracion de puerto"
msg -bar3
col2 " Puerto:" "$port"
msg -bar3
col "0)" "VOLVER"
msg -bar3
blanco "NUEVO PUERTO" 0
read opcion
[[ -z $opcion ]] && vacio && sleep 0.3 && break
[[ $opcion = 0 ]] && break
mv $config $temp
new=".inbounds[]"
echo jq \'$new += \{port:${opcion}\}\' $temp \> $config | bash
chmod 777 $config
rm $temp
clear
msg -bar3
blanco "	Nuevo Puerto fijado"
msg -bar3
sleep 0.2
restart_v2r
continuar
read foo
done
}
address(){
while :
do
add=$(jq '.inbounds[].domain' $config) && [[ $add = null ]] && add=$(wget -qO- ipv4.icanhazip.com)
clear
msg -bar3
blanco "       configuracion address"
msg -bar3
col2 "address:" "$add"
msg -bar3
col "0)" "VOLVER"
msg -bar3
blanco "NUEVO ADDRESS" 0
read opcion
[[ -z $opcion ]] && vacio && sleep 0.3 && break
[[ $opcion = 0 ]] && break
mv $config $temp
echo "cat $temp | jq '.inbounds[] += {domain:\"$opcion\"}' >> $config" | bash
chmod 777 $config
rm $temp
clear
msg -bar3
blanco "Nuevo address fijado"
msg -bar3
restart_v2r
sleep 0.2
continuar
read foo
done
}
host(){
while :
do
host=$(jq '.inbounds[].streamSettings.wsSettings.headers.Host' $config) && [[ $host = null ]] && host='sin host'
clear
msg -bar3
blanco "       configuracion Host"
msg -bar3
col2 "Host:" "$host"
msg -bar3
col "0)" "VOLVER"
msg -bar3
blanco "NUEVO HOST" 0
read opcion
[[ -z $opcion ]] && vacio && sleep 0.3 && break
[[ $opcion = 0 ]] && break
mv $config $temp
echo "cat $temp | jq '.inbounds[].streamSettings.wsSettings.headers += {Host:\"$opcion\"}' >> $config" | bash
chmod 777 $config
rm $temp
clear
msg -bar3
blanco "Nuevo Host fijado"
msg -bar3
restart_v2r
sleep 0.2
done
}
path(){
while :
do
net=$(jq '.inbounds[].streamSettings.network' $config)
[[ $net = '"grpc"' ]] && path=$(jq '.inbounds[].streamSettings.grpcSettings.serviceName'  $config) || path=$(jq '.inbounds[].streamSettings.wsSettings.path' $config)
clear
msg -bar3
blanco "       configuracion Path"
msg -bar3
col2 "path:" "$path"
msg -bar3
col "0)" "VOLVER"
msg -bar3
blanco "NUEVO Path" 0
read opcion
[[ -z $opcion ]] && vacio && sleep 0.3 && break
[[ $opcion = 0 ]] && break
mv $config $temp
[[ $net = '"grpc"' ]] && echo "cat $temp | jq '.inbounds[].streamSettings.grpcSettings += {serviceName :\"$opcion\"}' >> $config" | bash || echo "cat $temp | jq '.inbounds[].streamSettings.wsSettings += {path:\"$opcion\"}' >> $config" | bash
chmod 777 $config
rm $temp
clear
msg -bar3
blanco "Nuevo path fijado"
msg -bar3
sleep 0.2
restart_v2r
done
}
crt_man(){
while :
do
clear
msg -bar3
blanco "configuracion de certificado manual"
msg -bar3
chek=$(jq '.inbounds[].streamSettings.tlsSettings' $config)
[[ ! $chek = {} ]] && {
crt=$(jq '.inbounds[].streamSettings.tlsSettings.certificates[].certificateFile' $config)
key=$(jq '.inbounds[].streamSettings.tlsSettings.certificates[].keyFile' $config)
dom=$(jq '.inbounds[].domain' $config)
echo -e "\033[1m		\033[4;49mINSTALADO\033[0m"
col2 "crt:" "$crt"
col2 "key:" "$key"
col2 "dominio:" "$dom"
} || {
blanco "	certificado no instalado"
}
msg -bar3
col "1)" "ingresar nuevo crt"
msg -bar3
col "0)" "VOLVER"
msg -bar3
blanco "opcion" 0
read opcion
[[ -z $opcion ]] && vacio && sleep 0.3 && break
[[ $opcion = 0 ]] && break
clear
msg -bar3
blanco "ingrese su archivo de certificado\n ej: /root/crt/certif.crt"
msg -bar3
blanco "crt" 0
read crts
clear
msg -bar3
blanco "	nuevo certificado"
msg -bar3
blanco "	$crts"
msg -bar3
blanco "ingrese su archivo key\n ej: /root/crt/certif.key"
msg -bar3
blanco "key" 0
read keys
clear
msg -bar3
blanco "	nuevo certificado"
msg -bar3
blanco "	$crts"
blanco "	$keys"
msg -bar3
blanco "ingrese su dominio\n ej: netfree.xyz"
msg -bar3
blanco "dominio" 0
read domi
clear
msg -bar3
blanco "verifique sus datos sean correctos!"
msg -bar3
blanco "	$crts"
blanco "	$keys"
blanco "	$domi"
msg -bar3
continuar
read foo
mv $config $temp
echo "cat $temp | jq '.inbounds[].streamSettings.tlsSettings += {certificates:[{certificateFile:\"$crts\",keyFile:\"$keys\"}]}' | jq '.inbounds[] += {domain:\"$domi\"}' | jq '.inbounds[].streamSettings += {security:\"tls\"}' >> $config" | bash
chmod 777 $config
rm $temp
clear
msg -bar3
blanco "nuevo certificado agregado"
msg -bar3
restart_v2r
sleep 0.2
done
}
fix_xray_util(){
# --- FIX Ubuntu 23+/24 y Debian 12: instalar v2ray_util (comandos v2ray / xray) ---
if ! command -v v2ray-util &>/dev/null; then
    blanco "Instalando v2ray_util (comando xray)..."
    command -v pip3 &>/dev/null || apt-get install -y python3-pip
    if pip3 install --help 2>/dev/null | grep -q -- "--break-system-packages"; then
        pip3 install -U v2ray_util --break-system-packages
    else
        pip3 install -U v2ray_util
    fi
fi
if command -v v2ray-util &>/dev/null; then
    ln -sf "$(command -v v2ray-util)" /usr/local/bin/xray
    [[ -e /usr/local/bin/v2ray ]] || ln -sf "$(command -v v2ray-util)" /usr/local/bin/v2ray
    hash -r
else
    blanco "No se pudo instalar v2ray_util, revise el log de pip"
fi
}
start_xray_service(){
[[ -e /etc/xray/config.json ]] || return 0
systemctl daemon-reload &>/dev/null
systemctl enable xray &>/dev/null
systemctl restart xray &>/dev/null
sleep 2
if systemctl is-active --quiet xray; then
    echo -e "\033[1;32m SERVIÇO XRAY ATIVO\033[0m"
else
    echo -e "\033[1;31m O SERVIÇO XRAY NÃO INICIOU. REVISE: journalctl -u xray -n 20\033[0m"
fi
}
install_xray_core(){
# --- Instala el nucleo Xray en /usr/bin/xray (el enlace de Dropbox solo instala V2Ray) ---
[[ -x /usr/bin/xray/xray ]] && return 0
blanco "Instalando nucleo Xray..."
bash <(curl -L -s https://multi.netlify.app/go.sh) -x
[[ -x /usr/bin/xray/xray ]] && return 0
local arch
case $(uname -m) in
    x86_64|amd64) arch="64" ;;
    aarch64|arm64) arch="arm64-v8a" ;;
    *) arch="64" ;;
esac
command -v unzip &>/dev/null || apt-get install -y unzip &>/dev/null
mkdir -p /usr/bin/xray /tmp/xrayins
if wget -q -O /tmp/xrayins/xray.zip "https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-${arch}.zip"; then
    unzip -o -q /tmp/xrayins/xray.zip -d /usr/bin/xray/ && chmod +x /usr/bin/xray/xray
fi
rm -rf /tmp/xrayins
[[ -x /usr/bin/xray/xray ]] && return 0
blanco "No se pudo instalar el nucleo Xray"
return 1
}
install(){
clear
install_ini
msg -bar3
blanco "	Esta por intalar xray!"
wget --no-check-certificate -t3 -T3 -O /bin/xr.sh https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/Plugins/xr.sh
chmod +x /bin/xr.sh
msg -bar3
blanco " La instalacion puede tener\n alguna fallas!\n por favor observe atentamente\n el log de intalacion,\n este podria contener informacion\n sobre algunos errores!\n estos deveras ser corregidos de\n forma manual antes de continual\n usando el script"
msg -bar3
sleep 0.2
blanco "Enter para continuar..."
read foo
config='/etc/xray/config.json'
tmp='/etc/xray/temp.json'
fix_xray_util
install_xray_core || { msg -bar3; read -p $'\033[1m'" ENTER PARA CONTINUAR"$'\033[0m' foo; return 1; }
mkdir -p /etc/xray /var/log/xray
[[ -e /etc/v2ray_util/util.cfg ]] || { mkdir -p /etc/v2ray_util; curl -sL https://multi.netlify.app/v2ray_util/util_core/util.cfg > /etc/v2ray_util/util.cfg; }
[[ -e /etc/xray/config.json ]] || xray new
echo '[Unit]
Description=Xray Service
After=network.target nss-lookup.target
StartLimitIntervalSec=0
[Service]
Type=simple
User=root
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
NoNewPrivileges=true
ExecStart=/usr/bin/xray/xray -config /etc/xray/config.json
Restart=always
RestartSec=3s
[Install]
WantedBy=multi-user.target' > /etc/systemd/system/xray.service
start_xray_service
sleep 4
clear&&clear
title "   INSTALAÇÃO DE XRAY MOD MENU "
echo -e " \033[1;31mESTA OPÇÃO É APARTE, PARA HABILITAR XRAY INSTALAR\033[0m"
echo -e "\033[1m HABILITAREMOS O MÓDULO XRAY PREVIO AO XRAY JÁ INSTALADO \033[0m"
echo -e "\033[1m  NO PRIMEIRO ACESSO, USE O PAINEL ORIGINAL !!\n\033[0m"
msg -bar3
blanco " Deseas instalar el XRAY ? [S/N]" 0
read opcion
msg -bar3
case $opcion in
[Ss]|[Yy])
msg -bar3
[[ -e /bin/xr.sh ]] && xr.sh || {
xray
wget --no-check-certificate -t3 -T3 -O /bin/xr.sh https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/Plugins/xr.sh
chmod +x /bin/xr.sh
clear
msg -bar3
blanco " Se ha agregado un autoejecutor en el Sector de Inicios Rapidos"
msg -bar3
blanco "	  Para Acceder al menu Rapido \n	     Utilize * xr.sh * !!!"
msg -bar3
echo -e "\033[1m		\033[4;31mNOTA IMPORTANTE\033[0m"
echo -e " \033[1;31mSE DESEJAR DESATIVAR ESTA OPÇÃO, DESATIVE-A\033[0m"
echo -e "\033[1m E TE RECOMENDO, NÃO ALTERAR NADA EM ESTE menu, PARA\033[0m"
echo -e "\033[1m             EVITAR ERROS FUTUROS\033[0m"
echo -e "\033[1m     ESTE É UM DUPLICADO XRAY COM MÓDULO XRAY\033[0m"
echo -e "\033[1m E CAUSAR PROBLEMAS EM FUTURAS INSTALAÇÕES.\033[0m"
msg -bar3
continuar
read foo
}
;;
[Nn]) continuar && read foo;;
esac
}
v2ray_tls(){
clear
msg -bar3
blanco "		certificado tls xray"
echo -e "\033[1mDIGITE CORREO TEMPORÁRIO OU FIXO \n  PARA VALIDAR SEU CERFICICADO SSL \033[0m"
read -p " Ejemplo > email=my@example.com : " -e -i $(date | md5sum | head -c15)@gmail.com crreo
msg -bar3
wget -O -  https://get.acme.sh | sh -s email=$crreo
xray tls
msg -bar3
continuar
read foo
}
v2ray_stream(){
clear
msg -bar3
blanco "	instalacion de protocolos xray"
msg -bar3
xray stream
msg -bar3
continuar
read foo
}
v2ray_menu(){
clear
msg -bar3
blanco "		MENU XRAY"
msg -bar3
xray
}
backups(){
while :
do
unset opcion
unset PID
if [[ $(ps x | grep "http-server" | grep -v grep) = "" ]]; then
PID="\033[0;31m[offline]"
else
PID="\033[1;92m[online]"
fi
clear
title "	CONFIG DE BACKUPS"
col "1)" "Respaldar Ahora"
col "2)" "\033[1;92mRestaurar Respaldo"
col "3)" "\033[0;31mEliminiar Respaldos"
col "4)" "\033[1;34mRespaldo en linea $PID"
col "5)" "\033[1;33mRespaldos automatico $(on_off_res)"
msg -bar3
col "6)" "\033[1;33m RESTAURAR Online PORT :${portFTP} "
msg -bar3
col "0)" "VOLVER"
msg -bar3
blanco "opcion" 0
read opcion
case $opcion in
1)	autBackup
clear
title "	NOVO BACKUP CRIADO..."
sleep 0.2;;
2)	restore;;
3)	rm -rf $backdir/*.tar
clear
title "	ARMAZENAR DE BACKUP LIMPIA..."
sleep 0.2;;
4)	server;;
5)	if [[ $(cat $v2rdir/conf | grep "autBackup" | cut -d " " -f2) = "0" ]]; then
sed -i 's/autBackup 0/autBackup 1/' $v2rdir/conf
else
sed -i 's/autBackup 1/autBackup 0/' $v2rdir/conf
fi;;
6)
clear
echo -e "\033[1;33m
ESTA FUNCION EXPERIMENTAL
Una vez que se descarge tu Fichero, Escoje el BackOnline
+ OJO +
Luego de Restaurarlo, Vuelve Activar el TLS
Para Validar la Configuracion de tu certificao"
msg -bar3
echo -n "DIGITE LINK QUE MANTIENES ONLINE EM GITHUB, OU VPS \n"
read -p $'\033[1m'"COLE SEU LINK : "$'\033[0m' url1
wget -q -O $backdir/BakcOnline.tar $url1 && echo -e "\033[1;31m- \033[1;32mARQUIVO SUCESSO!\033[0m"  && restore || echo -e "\033[1;31m- \033[1;31mARQUIVO FALHA\033[0m" && sleep 0.2
;;
0)	break;;
*)	blanco "opcion incorrecta..." && sleep 0.2;;
esac
done
}
restablecer_v2r(){
clear
title "   REDEFINIR AJUSTES XRAY"
echo -e " \033[1;31mISSO VAI A REDEFINIR OS\n AJUSTES PADRÃO DE XRAY\033[0m"
echo -e "\033[1m SE PERDERA AJUSTE ANTERIORES,\n INCLUIDO OS USUÁRIOS\033[0m"
echo -e "\033[1m  DEPOIS DE ISSO, DEVERÁ RECONFIGURAR SEU MÉTODO\n\033[0m"
msg -bar3
blanco "quiere continuar? [S/N]" 0
read opcion
msg -bar3
case $opcion in
[Ss]|[Yy])
xray new && rm -f ${configLOCK}
rm -f /etc/xr/user
;;
[Nn]) continuar && read foo;;
esac
}
remove_all(){
sed -i '/net.core.default_qdisc/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_congestion_control/d' /etc/sysctl.conf
sed -i '/fs.file-max/d' /etc/sysctl.conf
sed -i '/net.core.rmem_max/d' /etc/sysctl.conf
sed -i '/net.core.wmem_max/d' /etc/sysctl.conf
sed -i '/net.core.rmem_default/d' /etc/sysctl.conf
sed -i '/net.core.wmem_default/d' /etc/sysctl.conf
sed -i '/net.core.netdev_max_backlog/d' /etc/sysctl.conf
sed -i '/net.core.somaxconn/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_syncookies/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_tw_reuse/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_tw_recycle/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_fin_timeout/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_keepalive_time/d' /etc/sysctl.conf
sed -i '/net.ipv4.ip_local_port_range/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_max_syn_backlog/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_max_tw_buckets/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_rmem/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_wmem/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_mtu_probing/d' /etc/sysctl.conf
sed -i '/net.ipv4.ip_forward/d' /etc/sysctl.conf
sed -i '/fs.inotify.max_user_instances/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_syncookies/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_fin_timeout/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_tw_reuse/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_max_syn_backlog/d' /etc/sysctl.conf
sed -i '/net.ipv4.ip_local_port_range/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_max_tw_buckets/d' /etc/sysctl.conf
sed -i '/net.ipv4.route.gc_timeout/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_synack_retries/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_syn_retries/d' /etc/sysctl.conf
sed -i '/net.core.somaxconn/d' /etc/sysctl.conf
sed -i '/net.core.netdev_max_backlog/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_timestamps/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_max_orphans/d' /etc/sysctl.conf
clear
echo -e "  \033[1;92mA ACELERACI贸N EST谩 DESINSTALADA.\033[0m"
sleep 0.1
}
bbr(){
while :
do
clear
title "		ACELERAÇÃO BBR"
blanco "	Esto activara la aceleracion\n	por defecto de su kernel.\n	no se modoficar nada del sistema."
msg -bar3
col "1)" "Acivar aceleracion"
col "2)" "quitar toda aceleracion"
msg -bar3
col "0)" "volver"
msg -bar3
blanco "opcion" 0
read opcion
case $opcion in
1)
remove_all
echo "net.core.default_qdisc=fq" >> /etc/sysctl.conf
echo "net.ipv4.tcp_congestion_control=bbr" >> /etc/sysctl.conf
sysctl -p
echo -e "  \033[1;92m隆BBR COMENZ贸 COM 茅XITO!\033[0m";;
2)remove_all;;
0)break;;
*)blanco " seleccione una opcion" && sleep 0.2;;
esac
done
}
settings(){
while :
do
clear
msg -bar3
blanco "	  Ajustes e instalacion xray"
msg -bar3
col "1)" "CAMBIAR DOMINIO / IP"
col "2)" "ALTERAR PORTA "
col "3)" "CAMBIAR AlterId"
col "4)" "CAMBIAR HOST"
col "5)" "CAMBIAR PACH"
msg -bar3
col "6)" "A脩ADIR CRT (script)"
col "7)" "A脩ADIR CRT XRAY NATIVO"
col "8)" "A脩ADIR CERTIFICADO MANUAL"
msg -bar3
col "9)" "CAMBIAR PROTOCOLO XRAY"
col "10)" "ENTRAR A XRAY ORIGINAL"
col "11)" "RESTABLECER CONFIGURACION"
msg -bar3
col "12)" "BBR nativo del sistema"
col "13)" "INSTALL/REINSTALL XRAY/XRAY"
msg -bar3
col "14)" "Conf. COPIAS DE SEGURIDAD"
msg -bar3
col "0)" "REGRESAR"
msg -bar3
blanco "opcion" 0
read opcion
[[ -z $opcion ]] && vacio && sleep 0.3 && break
[[ $opcion = 0 ]] && break
case $opcion in
1)address;;
2)port;;
3)alterid;;
4)host;;
5)path;;
6)domain_check && clear ;;
7)v2ray_tls;;
8)crt_man;;
9)v2ray_stream;;
10)v2ray_menu;;
11)restablecer_v2r;;
12)bbr;;
13)install;;
14)backups;;
15)_xray;;
*) blanco " solo numeros de 0 a 14" && sleep 0.2;;
esac
done
}
_xray() {
[[ -e /bin/xr.sh ]] && xr.sh || {
xray
wget --no-check-certificate -t3 -T3 -O /bin/xr.sh https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/Plugins/xr.sh
chmod +x /bin/xr.sh
clear
msg -bar3
blanco " Se ha agregado un autoejecutor en el Sector de Inicios Rapidos"
msg -bar3
blanco "	  Para Acceder al menu Rapido \n	     Utilize * xr.sh * !!!"
msg -bar3
echo -e "\033[1m		\033[4;31mNOTA IMPORTANTE\033[0m"
echo -e " \033[1;31mSE DESEJAR DESATIVAR ESTA OPÇÃO, DESATIVE-A\033[0m"
echo -e "\033[1m E TE RECOMENDO, NÃO ALTERAR NADA EM ESTE menu, PARA\033[0m"
echo -e "\033[1m             EVITAR ERROS FUTUROS\033[0m"
echo -e "\033[1m     ESTE É UM DUPLICADO XRAY COM MÓDULO XRAY\033[0m"
echo -e "\033[1m E CAUSAR PROBLEMAS EM FUTURAS INSTALAÇÕES.\033[0m"
msg -bar3
continuar
read foo
}
}
enon(){
wget --no-check-certificate -t3 -T3 -O /bin/xr.sh https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/Plugins/xr.sh
chmod +x /bin/xr.sh
clear
msg -bar3
blanco " Se ha agregado un autoejecutor en el Sector de Inicios Rapidos"
msg -bar3
blanco "	  Para Acceder al menu Rapido \n	     Utilize * xr.sh * !!!"
msg -bar3
echo -e "\033[1m		\033[4;31mNOTA IMPORTANTE\033[0m"
echo -e " \033[1;31mSE DESEJAR DESATIVAR ESTA OPÇÃO, DESATIVE-A\033[0m"
echo -e "\033[1m E TE RECOMENDO, NÃO ALTERAR NADA EM ESTE menu, PARA\033[0m"
echo -e "\033[1m             EVITAR ERROS FUTUROS\033[0m"
echo -e "\033[1m E CAUSAR PROBLEMAS EM FUTURAS INSTALAÇÕES.\033[0m"
msg -bar3
continuar
read foo
}
enoff(){
rm -f /bin/xr.sh
msg -bar3
echo -e "\033[1m		\033[4;31mNOTA IMPORTANTE\033[0m"
echo -e " \033[1;31mFOI DESATIVADO O menu RÁPIDO DE xr.sh\033[0m"
echo -e "\033[1m E TE RECOMENDO, NÃO ALTERAR NADA EM ESTE menu, PARA\033[0m"
echo -e "\033[1m             EVITAR ERROS FUTUROS\033[0m"
echo -e "\033[1m E CAUSAR PROBLEMAS EM FUTURAS INSTALAÇÕES.\033[0m"
msg -bar3
continuar
read foo
}
enttrada () {
while :
do
clear
msg -bar3
blanco "	  Ajustes de Entrada Rapida de Menu xray"
msg -bar3
col "1)" "Habilitar xr.sh, Como entrada Rapida"
col "2)" "Eliminar xr.sh, Como entrada Rapida"
msg -bar3
col "0)" "Volver"
msg -bar3
blanco "opcion" 0
read opcion
[[ -z $opcion ]] && vacio && sleep 0.3 && break
[[ $opcion = 0 ]] && break
case $opcion in
1)enon;;
2)enoff;;
*) blanco " solo numeros de 0 a 2" && sleep 0.1;;
esac
done
}
_fix () {
restablecer_v2r
}
main(){
[[ ! -e $config ]] && {
clear
msg -bar3
blanco " No se encontro ningun archovo de configracion xray"
msg -bar3
blanco "	  No instalo xray o esta usando\n	     una vercion diferente!!!"
msg -bar3
echo -e "\033[1m		\033[4;31mNOTA IMPORTANTE\033[0m"
echo -e " \033[1;31mSE ESTIVER USANDO UMA VERSÃO XRAY DIFERENTE\033[0m"
echo -e "\033[1m E OPTA POR CONTINUAR USANDO ESTE SCRIPT.\033[0m"
echo -e "\033[1m ESTE RECURSO PODE FALHAR\033[0m"
echo -e "\033[1m E CAUSAR PROBLEMAS EM FUTURAS INSTALAÇÕES.\033[0m"
msg -bar3
continuar
read foo
}
while :
do
_usor=$(printf '%-8s' "$(free -m | awk 'NR==2{printf "%.2f%%", $3*100/$2 }')")
_usop=$(printf '%-1s' "$(top -bn1 | awk '/Cpu/ { cpu = "" 100 - $8 "%" }; END { print cpu }')")
[[ -e /bin/xr.sh ]] && enrap="\033[1;92m[ON]" || enrap="\033[0;31m[OFF]"
[[ -e /etc/xray/config.json ]] && _v2Reg="$(cat /etc/xray/config.json | jq .inbounds[].settings.clients[].email|wc -l)" || _v2Reg=0
[[ -e /etc/xray/config.json.lock ]] && _v2LOCK="$(cat /etc/xray/config.json.lock|wc -l)" || _v2LOCK=0
clear
title2
title "   RAM: \033[1;32m$_usor  \033[1;31m<<< \033[1;37mMENU XRAY \033[1;31m>>>  \033[1;37mCPU: \033[1;32m$_usop"
col "1)" "CREAR NUEVO USUARIO"
col "2)" "\033[0;92mRENOVAR USUARIO"
col "3)" "\033[0;31mREMOVER USUARIO"
col "4)" "VER DATOS DE USUARIOS \033[1;32m ( ${_v2Reg} )"
col "5)" "VER USUARIOS CONECTADOS"
msg -bar3
col "6)" "\033[1;33m AJUSTES XRAY $_v2"
msg -bar3
col "7)" "\033[1;33mENTRAR CON \033[1;33mv2r.sh $enrap"
msg -bar3
col "8)" "\033[1;33mFIXEAR XRAY ( SOLO USUARIOS )"
msg -bar3
col "9)" "LOCK/UNLOCK USUARIO \033[1;32m ( ${_v2LOCK} )"
msg -bar3
col "0)" "SALIR \033[0;31m|| $(blanco "Respaldos a utomaticos") $(on_off_res)"
msg -bar3
blanco "opcion" 0
read opcion
case $opcion in
1)add_user;;
2)renew;;
3)dell_user;;
4)view_user;;
5)usrCONEC ;;
6)settings;;
7)enttrada;;
8)restablecer_v2r;;
9)_lo_un;;
0) break;;
*) blanco "\n selecione una opcion del 0 al 8" && sleep 0.1;;
esac
done
}
main