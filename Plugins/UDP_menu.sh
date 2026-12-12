#By @ChumoGH|Plus
rm -rf /tmp/* &>/dev/null
#script_name=$(basename "$0")
#rm -f $(pwd)/${script_name}
clear&&clear

source <(curl -sSL https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/styles/styles.cpp)

function chekKEY {
    return 0
}

RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
PLAIN="\033[0m"

APP_IMPORT_GUIDE="  Open 'HTTP Injector' \n  app -> Tunnel Type set 'Hysteria' -> \n  Settings -> Hysteria -> \n Pegue el URI de configuración de Hysteria2 para importar \n "

ip=$(cat < /bin/ejecutar/IPcgh) || ip=$(curl -s4m8 ip.sb -k)

red(){
    echo -e "\033[31m\033[01m$1\033[0m"
}

green(){
    echo -e "\033[32m\033[01m$1\033[0m"
}

yellow(){
    echo -e "\033[33m\033[01m$1\033[0m"
}



zip_udp(){
systemctl stop zivpn.service 1> /dev/null 2> /dev/null
[[ $(uname -m 2> /dev/null) != x86_64 ]] && {
authSSH="https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/aarch64/authSSH"

} || local authSSH="https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/x86_64/authSSH"
local _config='/etc/zivpn/config.json'
[[ -d /etc/zivpn ]] || mkdir /etc/zivpn
openssl req -new -newkey rsa:4096 -days 365 -nodes -x509 -subj "/C=US/ST=@ChumoGH/L=ADMcgh/O=Example Corp/OU=IT Department/CN=zivpn" -keyout "/etc/zivpn/zivpn.key" -out "/etc/zivpn/zivpn.crt" &>/dev/null
sysctl -w net.core.rmem_max=16777216 1> /dev/null 2> /dev/null
sysctl -w net.core.wmem_max=16777216 1> /dev/null 2> /dev/null
clear&&clear
figlet " ZIVPN UDP " | boxes -d stone -p a2v1 | lolcat
[[ $(uname -m 2> /dev/null) != x86_64 ]] && { 
print_center -verm2 'NOTA !!!\nPARA ARM64 SELECIONE A OPC 2 \n'
}
msg -bar3
  echo -e "\033[1;35m [${cor[2]}01\033[1;35m]\033[1;33m ${flech}${cor[3]}ZIVPN V1 ( USUÁRIO SSH 5667 ) \033[0m"
  echo -e "\033[1;35m [${cor[2]}02\033[1;35m]\033[1;33m ${flech}${cor[3]}ZIVPN V2 ( USUÁRIO JSON 5667 ) \033[1;32m[RECOMENDADO]  \033[0m"
  echo -e "\033[1;35m [${cor[2]}03\033[1;35m]\033[1;33m ${flech}${cor[3]}ZIVPN V1 ( USUÁRIO JSON 5666 ) \033[0m"
  echo -e "\033[1;35m [${cor[2]}04\033[1;35m]\033[1;33m ${flech}${cor[3]}ZIVPN V2 ( USUÁRIO JSON 5666 ) \033[0m"
  msg -bar3
  echo -ne "$(msg -verd "  [0]") $(msg -verm2 "=>>") " && msg -bra "\033[1;41m VOLTAR "
  msg -bar3
  local Vopcion=$(selection_fun 4)
  case $Vopcion in
  1)
  local _nport='5667'
  local _enviorement="ExecStart=/bin/ZipVPN -config ${_config} server"
  local _enviorementPATCH='Environment="PATH=/etc/zivpn:/usr/bin:/bin"'
  local _linkC='https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/UDP/ZipVPN/config/configv1.json'
  local _linkB='https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/UDP/ZipVPN/udp-x64_v1.bin'
  msg -nama '     COMPILANDO BINÁRIO DE AUTENTICAÇÃO SSH V2'
	if wget --no-check-certificate -t3 -T3 -O /etc/ADMcgh/bin/authSSH https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/$(uname -m 2> /dev/null)/authSSH &>/dev/null ; then
			chmod +x /etc/ADMcgh/bin/authSSH
			[[ -e /bin/authSSH ]] && rm -f /bin/authSSH
			ln -s /etc/ADMcgh/bin/authSSH /bin/authSSH &>/dev/null
			msg -verd ' OK'
		else
			msg -verm2 ' FALHA '
			rm -rf /bin/authSSH
	fi
	sleep 2s && del 1
  ;;
  2)
  local _nport='5667'
  local _enviorement="ExecStart=/bin/ZipVPN server -c ${_config}"
  local _enviorementPATCH='Environment=ZIVPN_LOG_LEVEL=info'
  [[ $(uname -m 2> /dev/null) != x86_64 ]] && local _linkB='https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/UDP/ZipVPN/udp-arm64.bin' || local _linkB='https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/UDP/ZipVPN/udp-x64_v2.bin'
  local _linkC='https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/UDP/ZipVPN/config/configv2.json'
  msg -bar3
echo -e "\033[1m ESTÁ CHAVES SERAN FIJAS, NÃO CADUCARAN!!\033[0m"
echo -e "\033[1m SIM DESEJA CAMBIARLAS, EDITA O ARQUIVO\033[0m"
echo -e "        ${_config}"
msg -bar3
echo -e "\033[1mZIVPN UDP USERNAMES/PASSWORDS\033[0m"
read -p "Ingresa tus Claves separadas por COMAS, 
   Ejemplo: user1,user2,user3,etc 
(Press enter for Default 'admcgh'): " input_config
if [ -n "$input_config" ]; then
    IFS=',' read -r -a config <<< "$input_config"
    if [ ${#config[@]} -eq 1 ]; then
        config+=(${config[0]})
    fi
else
    config=("admcgh")
fi

new_config_str="\"config\": [$(printf "\"%s\"," "${config[@]}" | sed 's/,$//')]"
  ;;
  3)
  local _nport='5666'
  local _enviorement="ExecStart=/bin/ZipVPN -config ${_config} server"
  local _enviorementPATCH='Environment="PATH=/etc/zivpn:/usr/bin:/bin"'
  local _linkC='https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/UDP/ZipVPN/config/configv3.json'
  local _linkB='https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/UDP/ZipVPN/udp-x64_v1.bin'
  msg -nama '     COMPILANDO BINÁRIO DE AUTENTICAÇÃO SSH V2'
  sleep 2s && del 1
  ;;
  4)
  local _nport='5666'
  local _enviorement="ExecStart=/bin/ZipVPN server -c ${_config}"
  local _enviorementPATCH='Environment=ZIVPN_LOG_LEVEL=info'
  [[ $(uname -m 2> /dev/null) != x86_64 ]] && local _linkB='https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/UDP/ZipVPN/udp-arm64.bin' || local _linkB='https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/UDP/ZipVPN/udp-x64_v2.bin'
  local _linkC='https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/UDP/ZipVPN/config/configv4.json'
  msg -bar3
  echo -e "\033[1m ESTÁ CHAVES SERAN FIJAS, NÃO CADUCARAN!!\033[0m"
  echo -e "\033[1m SIM DESEJA CAMBIARLAS, EDITA O ARQUIVO\033[0m"
  echo -e "        ${_config}"
  msg -bar3
  echo -e "\033[1mZIVPN UDP USERNAMES/PASSWORDS\033[0m"
  read -p "Ingresa tus Claves separadas por COMAS, 
   Ejemplo: user1,user2,user3,etc 
(Press enter for Default 'admcgh'): " input_config
if [ -n "$input_config" ]; then
    IFS=',' read -r -a config <<< "$input_config"
    if [ ${#config[@]} -eq 1 ]; then
        config+=(${config[0]})
    fi
else
    config=("admcgh")
fi

new_config_str="\"config\": [$(printf "\"%s\"," "${config[@]}" | sed 's/,$//')]"
  ;;
  0)break;;
  esac  

msg -bar3
msg -nama "     DOWNLOADER BIN ZIPVPN. V${Vopcion}.0"
if wget -O /etc/ADMcgh/bin/ZipVPN ${_linkB} &>/dev/null ; then
		chmod +x /etc/ADMcgh/bin/ZipVPN
		[[ -e /bin/ZipVPN ]] && rm -f /bin/ZipVPN
		ln -s /etc/ADMcgh/bin/ZipVPN /bin/ZipVPN &>/dev/null
		msg -verd ' OK'
	else
		msg -verm2 ' FALHA '
		rm -f /bin/ZipVPN
fi
#chmod +x /bin/ZipVPN
echo " IP : $(cat < /bin/ejecutar/IPcgh)" > /etc/zivpn/data
[[ ${Vopcion} = 1 ]] && echo " Usuarios SSH del sistema !!" >> /etc/zivpn/data
echo " PUERTO : ${_nport}" >> /etc/zivpn/data
echo " CONFIRA O FORMATO DO USUÁRIO E DA SENHA" >> /etc/zivpn/data
[[ ${Vopcion} = 1 ]] && echo " FORMATO SSH EN APP : miusuario" >> /etc/zivpn/data
echo " FORMATO SSH EN APP : miusuario" >> /etc/zivpn/data
echo -e " \n 	Power By @ChumoGH" >> /etc/zivpn/data
#sed -i "s/${_PA}/${_col}/" /etc/zivpn/data
if wget -O ${_config} ${_linkC} &>/dev/null ; then
		chmod +x ${_config}
		msg -verd ' OK'
	else
		msg -verm2 ' FALHA '
		rm -f ${_config}
fi
echo " IP : $(cat < /bin/ejecutar/IPcgh)" > /etc/zivpn/data
[[ ${Vopcion} = 1 ]] && echo " FORMATO SSH EN APP : miusuario" >> /etc/zivpn/data || {
echo " Usuarios ${new_config_str}" >> /etc/zivpn/data
sed -i -E "s/\"config\": ?\[[[:space:]]*\"zi\"[[:space:]]*\]/${new_config_str}/g" ${_config}
}
echo " PUERTO : ${_nport}" >> /etc/zivpn/data
echo -e " \n 	Power By @ChumoGH" >> /etc/zivpn/data
msg -bar3
systemctl daemon-reload &>/dev/null
cat <<EOF > /etc/systemd/system/zivpn.service
[Unit]
Description=ZipVPN Power By @ChumoGH VPN Server
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/etc/zivpn
${_enviorement}
Restart=always
RestartSec=3
${_enviorementPATCH}
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE CAP_NET_RAW
AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE CAP_NET_RAW
NoNewPrivileges=true

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload &> /dev/null
systemctl enable zivpn.service &>/dev/null
systemctl start zivpn.service &>/dev/null
msg -bar3
cat /etc/zivpn/data
rm -f zi.*
[[ $(ps aux | grep ZipVPN | grep -v grep) ]] && {
iptables -t nat -A PREROUTING -i $(ip -4 route ls|grep default|grep -Po '(?<=dev )(\S+)'|head -1) -p udp --dport 6000:19999 -j DNAT --to-destination :${_nport}
ufw allow 6000:19999/udp &>/dev/null
ufw allow ${_nport}/udp &>/dev/null
echo -e "$(msg -verd 'SERVIÇO UDP-ZIPVPN INICIADO EXITOSAMENTE')"
} || echo -e "$(msg -verm2 'SERVIÇO UDP-ZIPVPN NO INICIADO')"
msg -bar3
echo ""
[[ ${Vopcion} = 1 ]] && echo $'\033[1m'"LEMBRE-SE CRIAR UM USUÁRIO SSH PARA SEU CONEXÃO!!!"$'\033[0m'
echo ""
read -p "$(green "ZipVPN Modulos UDP By @ChumoGH Finalizado ")"
msg -bar3
}




starthysteria(){
    systemctl start hysteria-server &>/dev/null
    systemctl enable hysteria-server &>/dev/null 2>&1
}

stophysteria(){
    systemctl stop hysteria-server &>/dev/null
    systemctl disable hysteria-server &>/dev/null 2>&1
}

showConf(){
    #yellow "Hysteria 2 client YML configuration file hy-client.yaml is as follows and saved to /root/hy/hy-client.yaml"
    #red "$(cat /root/hy/hy-client.yaml)"
    #yellow "Hysteria 2 client JSON configuration file hy-client.json is as follows and saved to /root/hy/hy-client.json"
    #red "$(cat /root/hy/hy-client.json)"
    green "$APP_IMPORT_GUIDE"
    yellow "Hysteria 2 config URI (with port hop) is as follows and saved to /root/hy/url.txt"
    red "$(cat /root/hy/url.txt)"
    yellow "Hysteria 2 config URI (without port hop) is as follows and saved to /root/hy/url-nohop.txt"
    red "$(cat /root/hy/url-nohop.txt)"
}



inst_port(){
    iptables -t nat -F PREROUTING &>/dev/null 2>&1
	msg -bar3
	echo -e "\033[1mCONFIGURE A PORTA Hysteria2 ENTRE [1-65535] \033[0m"
    read -p $'\033[1m'" (ENTER PARA PORTA ALEATORIO) : "$'\033[0m' port
    [[ -z $port ]] && port=$(shuf -i 2000-65535 -n 1)
    until [[ -z $(ss -tunlp | grep -w udp | awk '{print $5}' | sed 's/.*://g' | grep -w "$port") ]]; do
        if [[ -n $(ss -tunlp | grep -w udp | awk '{print $5}' | sed 's/.*://g' | grep -w "$port") ]]; then
            echo -e "\033[1m${RED} $port ${PLAIN} A PORTA JÁ ESTA OCUPADO POR OUTRO PROGRAMA, CAMBIE A PORTA E INTÉNTELO DE NOVO! \033[0m"
            echo -e "\033[1mCONFIGURE A PORTA Hysteria2 ENTRE [1-65535] \033[0m"
			read -p $'\033[1m'" (ENTER PARA PORTA ALEATORIO) : "$'\033[0m' port
            [[ -z $port ]] && port=$(shuf -i 2000-65535 -n 1)
        fi
    done
    inst_jump
}

inst_jump(){
    green "El modo de uso del puerto Hysteria 2 es el siguiente:"
    echo ""
    echo -e "\033[1m ${GREEN}1.${PLAIN} PORTA UNICO ${YELLOW}（PADRÃO）${PLAIN}\033[0m"
    echo -e "\033[1m ${GREEN}2.${PLAIN} PORTA RANGOS/RAMDOM (INÍCIO-FIM )\033[0m"
    echo ""
    read -rp $'\033[1m'"ESCOLHA [1-2]: "$'\033[0m' jumpInput
    if [[ $jumpInput == 2 ]]; then
        read -p $'\033[1m'"CONFIGURE A PORTA DE INÍCIO DA PORTA DE RANGO (RECOMENDADO ENTRE 10000-65535):"$'\033[0m' firstport
        read -p $'\033[1m'"CONFIGURE A PORTA FINAL DE UMA PORTA DE RANGO (RECOMENDADO ENTRE 10000-65535, DEVE SER MAIS GRANDE QUE A PORTA DE INÍCIO ANTERIOR):"$'\033[0m' endport
        if [[ $firstport -ge $endport ]]; then
            until [[ $firstport -le $endport ]]; do
                if [[ $firstport -ge $endport ]]; then
                    red "El puerto de inicio que configuró es menor que el puerto final; vuelva a ingresar el puerto inicial y final"
                    read -p $'\033[1m'"CONFIGURE A PORTA DE INÍCIO DA PORTA DE RANGO (RECOMENDADO ENTRE 10000-65535): "$'\033[0m' firstport
                    read -p ":" endport
                fi
            done
        fi
        iptables -t nat -A PREROUTING -p udp --dport $firstport:$endport  -j DNAT --to-destination :$port
        ip6tables -t nat -A PREROUTING -p udp --dport $firstport:$endport  -j DNAT --to-destination :$port
        netfilter-persistent save &>/dev/null 2>&1
    else
        red " DEFAULD MODO UNICO PUERTO"
    fi
}


install_bin(){
clear&&clear
msg -bar3
NAME=hysteria
VERSION=$(curl -fsSL https://api.github.com/repos/apernet/hysteria/releases/latest | grep -w tag_name |sed -e 's/[^v.0-9 -]//ig'| tr -d '[:space:]')
[[ $(uname -m 2> /dev/null) != x86_64 ]] && TARBALL="$NAME-linux-arm64" || TARBALL="$NAME-linux-amd64"
msg -nama "     BAIXANDO MÓDULO ${VERSION}.(EVOZI)."
#if wget -O /bin/Hysteria2 https://github.com/apernet/hysteria/releases/download/app/${VERSION}/${TARBALL} &>/dev/null ; then
if wget -O /bin/Hysteria2 https://github.com/rudi9999/UDPMOD/raw/main/hysteria-v2-linux-amd64 &>/dev/null ; then
		chmod +x /bin/Hysteria2
		msg -verd ' OK'
	else
		msg -verm2 ' FALHA '
		rm -f /bin/Hysteria2
fi
echo "
[Unit]
Description=Hysteria2 Server Service ChumoGH
After=network.target

[Service]
Type=simple
ExecStart=/bin/Hysteria2 server --config /etc/adm-lite/HYSTERIA/config.yaml
WorkingDirectory=~
User=root
Group=root
Environment=HYSTERIA_LOG_LEVEL=info
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE CAP_NET_RAW
AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE CAP_NET_RAW
NoNewPrivileges=true

[Install]
WantedBy=multi-user.target
" > /hysteria-server.service
chmod +x /hysteria-server.service
install -Dm644 /hysteria-server.service /etc/systemd/system
#systemctl disable hysteria-server.service &>/dev/null
#systemctl start hysteria-server.service &>/dev/null
#systemctl enable hysteria-server.service &>/dev/null
#rm -f /hysteria-server.service 
}

inst_pwd(){
    read -p $'\033[1m'"DEFINIR SENHA DE Hysteria2 (DIGITE PARA OBTENER UMA SENHA ALEATORIA): "$'\033[0m' auth_pwd
    [[ -z $auth_pwd ]] && auth_pwd=$(date +%s%N | md5sum | cut -c 1-8)
}

inst_site(){
msg -bar3
echo -e "\033[1mDIGITE SEU SNI ( HOST FAKE ) \033[0m"
msg -bar3
    echo -e "Ingrese su Sitio WEB Falso A Hysteria 2 (elimine https://) "
	read -rp  $'\033[1m'" [PADRÃO : plus.admcgh.ONLINE]: "$'\033[0m' proxysite
    [[ -z $proxysite ]] && proxysite='plus.admcgh.online'
}

inst_cert(){
msg -bar3
echo -ne "\033[1m DIGITE SEU DOMÍNIO ENLAZADO A ESTE IP ( OMITE COM ENTER ) :\033[0m"
read -p " " domainH2
[[ -z ${domainH2} ]] && domainH2='Hysteria2'
        cert_path="/etc/hysteria/cert.crt"
        key_path="/etc/hysteria/private.key"
        openssl ecparam -genkey -name prime256v1 -out /etc/hysteria/private.key
        openssl req -new -x509 -days 36500 -key /etc/hysteria/private.key -out /etc/hysteria/cert.crt -subj "/CN=${domainH2}"
        chmod 777 /etc/hysteria/cert.crt
        chmod 777 /etc/hysteria/private.key
        hy_domain=$domainH2
        domain=$domainH2
}

_hysteria2(){
[[ -d /etc/hysteria ]] || mkdir /etc/hysteria
[[ -d /etc/adm-lite/HYSTERIA ]] || mkdir /etc/adm-lite/HYSTERIA/
    install_bin
	clear&&clear
    # Ask user for Hysteria configuration
    inst_cert
	clear&&clear
    inst_port
	clear&&clear
    inst_pwd
	clear&&clear
    inst_site
	clear&&clear
    # Set up the Hysteria configuration file
#cat << EOF > /etc/hysteria/config.yaml
cat << EOF > /etc/adm-lite/HYSTERIA/config.yaml
listen: :$port

tls:
  cert: $cert_path
  key: $key_path

obfs:
  type: salamander
  salamander:
    password: $auth_pwd

quic:
  initStreamReceiveWindow: 16777216
  maxStreamReceiveWindow: 16777216
  initConnReceiveWindow: 33554432
  maxConnReceiveWindow: 33554432

auth:
  type: password
  password: $auth_pwd

masquerade:
  type: proxy
  proxy:
    url: https://$proxysite
    rewriteHost: true
EOF

    # Determine the final inbound port range
    if [[ -n $firstport ]]; then
        last_port="$port,$firstport-$endport"
    else
        last_port=$port
    fi

    # Add brackets to the IPv6 address
    if [[ -n $(echo $ip | grep ":") ]]; then
        last_ip="[$ip]"
    else
        last_ip=$ip
    fi

    mkdir /root/hy
    cat << EOF > /root/hy/hy-client.yaml
server: $ip:$last_port

auth: $auth_pwd

tls:
  sni: $hy_domain
  insecure: true

obfs: $auth_pwd

quic:
  initStreamReceiveWindow: 16777216
  maxStreamReceiveWindow: 16777216
  initConnReceiveWindow: 33554432
  maxConnReceiveWindow: 33554432

fastOpen: true

socks5:
  listen: 127.0.0.1:5080

transport:
  udp:
    hopInterval: 30s 
EOF
    cat << EOF > /root/hy/hy-client.json
{
  "server": "$ip:$last_port",
  "auth": "$auth_pwd",
  "tls": {
    "sni": "$hy_domain",
    "insecure": true
  },
  "obfs": "$auth_pwd",
  "quic": {
    "initStreamReceiveWindow": 16777216,
    "maxStreamReceiveWindow": 16777216,
    "initConnReceiveWindow": 33554432,
    "maxConnReceiveWindow": 33554432
  },
  "fastOpen": true,
  "socks5": {
    "listen": "127.0.0.1:5080"
  },
  "transport": {
    "udp": {
      "hopInterval": "30s"
    }
  }
}
EOF
echo " IP : $(cat < /bin/ejecutar/IPcgh)" > /etc/adm-lite/HYSTERIA/data.yaml
echo " DOMINIO : ${domainH2}" >> /etc/adm-lite/HYSTERIA/data.yaml
echo " Authentication : ${auth_pwd}" >> /etc/adm-lite/HYSTERIA/data.yaml
echo " PUERTO : ${port}" >> /etc/adm-lite/HYSTERIA/data.yaml
echo " SNI : ${proxysite}" >> /etc/adm-lite/HYSTERIA/data.yaml
echo " RANGO DE PUERTOS : 10000:65000" >> /etc/adm-lite/HYSTERIA/data.yaml
echo -e " \n 	Power By @ChumoGH" >> /etc/adm-lite/HYSTERIA/data.yaml
    url="hy2://$auth_pwd@$ip:$last_port/?insecure=1&sni=$hy_domain&obfs=salamander&obfs-password=$auth_pwd#HttpInjector-hysteria2"
    echo $url > /root/hy/url.txt
    nohopurl="hy2://$auth_pwd@$ip:$port/?insecure=1&sni=$hy_domain&obfs=salamander&obfs-password=$auth_pwd#HttpInjector-hysteria2"
    echo $nohopurl > /root/hy/url-nohop.txt
    systemctl daemon-reload &>/dev/null
    systemctl enable hysteria-server &>/dev/null
    systemctl start hysteria-server &>/dev/null
    if [[ -n $(systemctl status hysteria-server 2>/dev/null | grep -w active) && -f '/etc/adm-lite/HYSTERIA/config.yaml' ]]; then
        green " Servicio Hysteria2 Iniciado Exitosamente"
    else
        red "ERROR, NO SE PUDO EJECUTAR EL SERVICIO DE HYSTERIA2 , \n\nEjecute systemctl status hysteria-server para ver el estado del servicio"
    fi
    #yellow "Hysteria 2 client YML configuration file hy-client.yaml is as follows and saved to /root/hy/hy-client.yaml"
    #red "$(cat /root/hy/hy-client.yaml)"
    #yellow "Hysteria 2 client JSON configuration file hy-client.json is as follows and saved to /root/hy/hy-client.json"
    #red "$(cat /root/hy/hy-client.json)"
msg -bar3
cat /etc/adm-lite/HYSTERIA/data.yaml
msg -bar3
    green "$APP_IMPORT_GUIDE"
    yellow "El URI de configuración de Hysteria 2 (con salto de puerto) "
    red "$(cat /root/hy/url.txt)"
    yellow "El URI de configuración de Hysteria 2 (sin salto de puerto) "
    red "$(cat /root/hy/url-nohop.txt)"
read -p "$(green "Hysteria 2 Modulos UDP By @ChumoGH Finalizado ") "
}

_hysteria(){
clear&&clear
[[ ! -d /etc/adm-lite/HYSTERIA ]] && mkdir /etc/adm-lite/HYSTERIA
NAME=hysteria
#VERSION=$(curl -fsSL https://api.github.com/repos/HyNetwork/hysteria/releases/latest | grep tag_name | sed -E 's/.*"v(.*)".*/\1/')
VERSION=$(curl -fsSL https://api.github.com/repos/HyNetwork/hysteria/releases/latest | grep -w tag_name |sed -e 's/[^v.0-9 -]//ig'| tr -d '[:space:]')
[[ $(uname -m 2> /dev/null) != x86_64 ]] && TARBALL="$NAME-linux-arm64" || TARBALL="$NAME-linux-amd64"
interfas="$(ip -4 route ls|grep default|grep -Po '(?<=dev )(\S+)'|head -1)"
#https://github.com/apernet/hysteria/releases/download/app%2Fv2.0.2/hysteria-linux-amd64

sys="$(which sysctl)"

ip4t=$(which iptables)
ip6t=$(which ip6tables)

#OBFS=$(head /dev/urandom | tr -dc 'a-zA-Z0-9' | head -c 10)
OBFS='ADMcghPLUS'

msg -nama '   DIGITE SEU SUBDOMINIO/DOMÍNIO  \n'
#msg -nama '              Prederteminado ( ENTER )\n'
read -p $'\033[1m'"               DOMÍNIO : "$'\033[0m' domain
[[ -z ${domain} ]] && domain='ADMcgh'
sleep 2s

del 1
msg -nama "     COMPIANDO CERTIFICADO SSL (UDP). . . . "
[[ -e /etc/adm-lite/HYSTERIA/udpmod.ca.key && -e /etc/adm-lite/HYSTERIA/udpmod.server.crt ]] && {
msg -verd ' OK'
} || {
#(
#openssl genrsa -out /etc/adm-lite/HYSTERIA/udpmod.ca.key 2048  2048
#openssl req -new -x509 -days 3650 -key /etc/adm-lite/HYSTERIA/udpmod.ca.key -subj "/C=CN/ST=GD/L=SZ/O=ChumoGH, Inc./CN=ChumoGH Root CA" -out /etc/adm-lite/HYSTERIA/udpmod.ca.crt
#openssl req -newkey rsa:2048 -nodes -keyout /etc/adm-lite/HYSTERIA/udp.server.key -subj "/C=CN/ST=GD/L=SZ/O=ChumoGH, Inc./CN=${domain}" -out /etc/adm-lite/HYSTERIA/udpmod.server.csr
#openssl x509 -req -extfile <(printf "subjectAltName=DNS:${domain},DNS:${domain}") -days 3650 -in /etc/adm-lite/HYSTERIA/udpmod.server.csr -CA /etc/adm-lite/HYSTERIA/udpmod.ca.crt -CAkey /etc/adm-lite/HYSTERIA/udpmod.ca.key -CAcreateserial -out /etc/adm-lite/HYSTERIA/udp.server.crt
#
(openssl genpkey -algorithm RSA -out /etc/adm-lite/HYSTERIA/udpmod.ca.key
openssl req -x509 -new -nodes -key /etc/adm-lite/HYSTERIA/udpmod.ca.key -days 3650 -out /etc/adm-lite/HYSTERIA/udpmod.ca.crt -subj "/C=CN/ST=GD/L=SZ/O=ChumoGH, Inc./CN=ChumoGH Root CA"
openssl req -newkey rsa:2048 -nodes -keyout /etc/adm-lite/HYSTERIA/udp.server.key -subj "/C=CN/ST=GD/L=SZ/O=ChumoGH, Inc./CN=${domain}" -out /etc/adm-lite/HYSTERIA/udpmod.server.csr
openssl x509 -req -extfile <(printf "subjectAltName=DNS:${domain}") -days 3650 -in /etc/adm-lite/HYSTERIA/udpmod.server.csr -CA /etc/adm-lite/HYSTERIA/udpmod.ca.crt -CAkey /etc/adm-lite/HYSTERIA/udpmod.ca.key -CAcreateserial -out /etc/adm-lite/HYSTERIA/udp.server.crt
) &>/dev/null && msg -verd ' OK'

}
del 1
[[ -e /etc/adm-lite/HYSTERIA/udp.server.crt ]] && chmod +x /etc/adm-lite/HYSTERIA/udp.server.crt
[[ -e /etc/adm-lite/HYSTERIA/udp.server.key ]] && chmod +x /etc/adm-lite/HYSTERIA/udp.server.key
msg -nama "     BAIXANDO BINÁRIO  V${VERSION}.(FAKE). "
#if wget -O /bin/hysteria https://github.com/apernet/hysteria/releases/download/app%2F${VERSION}/${TARBALL} &>/dev/null ; then
if wget -O /bin/hysteria https://github.com/apernet/hysteria/releases/download/v1.3.5/${TARBALL} &>/dev/null ; then
#if wget -O /bin/hysteria https://github.com/rudi9999/UDPMOD/raw/main/hysteria-v1-linux-amd64 &>/dev/null ; then
		chmod +x /bin/hysteria
		msg -verd ' OK'
	else
		msg -verm2 ' FALHA '
		rm -f /bin/hysteria
fi
sleep 4s && del 1
msg -nama '     BAIXANDO MOTOR JSON . . . . '
if wget -O /etc/adm-lite/HYSTERIA/config.json https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/Plugins/config.json &>/dev/null ; then
		chmod +x /etc/adm-lite/HYSTERIA/config.json
		sed -i "s/setobfs/${OBFS}/" /etc/adm-lite/HYSTERIA/config.json
		msg -verd ' OK'
	else
		msg -verm2 ' FALHA '
		rm -rf /etc/adm-lite/HYSTERIA/config.json
fi
sleep 4s && del 1
msg -nama '     COMPILANDO GOLANG AUTHSSH '
#if wget -O /bin/authSSH https://raw.githubusercontent.com/ChumoGH/ADMcgh/main/Plugins/authSSH &>/dev/null ; then
	if wget -O /etc/ADMcgh/bin/authSSH https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/$(uname -m 2> /dev/null)/authSSH &>/dev/null ; then
			chmod +x /etc/ADMcgh/bin/authSSH
			[[ -e /bin/authSSH ]] && rm -f /bin/authSSH
			ln -s /etc/ADMcgh/bin/authSSH /bin/authSSH &>/dev/null
			msg -verd ' OK'
	else
		msg -verm2 ' FALHA '
		rm -rf /bin/authSSH
fi
sleep 4s && del 1
msg -nama '     COMPILANDO BINÁRIO DE SYSTEMA . . . . '
if wget -O /etc/adm-lite/HYSTERIA/hysteria.service https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/Plugins/hysteria.service &>/dev/null ; then
		chmod +x /etc/adm-lite/HYSTERIA/hysteria.service
		systemctl disable hysteria.service &>/dev/null
		#rm -f /etc/systemd/system/hysteria.service
		
		msg -verd ' OK'
	else
		msg -verm2 ' FALHA '
		rm -f /etc/adm-lite/HYSTERIA/hysteria.service
fi
sleep 4s && del 1
		sed -i "s%sysb%${sys}%g" /etc/adm-lite/HYSTERIA/hysteria.service
		sed -i "s%ip4tbin%${ip4t}%g" /etc/adm-lite/HYSTERIA/hysteria.service
		sed -i "s%ip6tbin%${ip6t}%g" /etc/adm-lite/HYSTERIA/hysteria.service
		sed -i "s%iptb%${interfas}%g" /etc/adm-lite/HYSTERIA/hysteria.service
		
install -Dm644 /etc/adm-lite/HYSTERIA/hysteria.service /etc/systemd/system

systemctl start hysteria &>/dev/null
systemctl enable hysteria &>/dev/null
rm -f /etc/adm-lite/HYSTERIA/hysteria.service /etc/adm-lite/HYSTERIA/udpmod*
echo " IP : $(cat < /bin/ejecutar/IPcgh)" > /etc/adm-lite/HYSTERIA/data
echo " DOMINIO : ${domain}" >> /etc/adm-lite/HYSTERIA/data
echo " OBFS : ${OBFS}" >> /etc/adm-lite/HYSTERIA/data
echo " PUERTO : 36712" >> /etc/adm-lite/HYSTERIA/data
echo " ALPN : h3" >> /etc/adm-lite/HYSTERIA/data
echo " RANGO DE PUERTOS : 10000:65000" >> /etc/adm-lite/HYSTERIA/data
echo -e " \n 	Power By @ChumoGH" >> /etc/adm-lite/HYSTERIA/data
msg -bar3
echo ""
echo $'\033[1m'" --- SEUS DADOS DE SERVIÇO SON ---"$'\033[0m'
msg -bar3
figlet -p -f smslant Hysteria | lolcat
msg -bar3
cat /etc/adm-lite/HYSTERIA/data
msg -bar3
enter
[[ $(ps x | grep hysteria| grep -v grep) ]] && echo -e "$(msg -verd 'SERVIÇO HYSTERIA INICIADO EXITOSAMENTE')" || echo -e "$(msg -verm2 'SERVIÇO HYSTERIA NO INICIADO')"
_menuH
}

_menuH(){
clear&&clear
msg -bar3
cat /etc/adm-lite/HYSTERIA/data
msg -bar3
unset op
[[ $(cat /etc/adm-lite/HYSTERIA/config.json | grep -w '//"alpn"') ]] && _ap='\033[0;31mOFF' || _ap='\033[0;32mON'
menu_func "ALTERAR PORTA" "CAMBIAR OBFS" "ALPN (http injector)  \033[0;32m[ ${_ap}\033[0;32m ]" "REINICIAR SERVICIO" "\033[0;31mREMOVER SERVICIO"
msg -bar3
  selecy=$(selection_fun 5)  
case $selecy in
1)
clear&&clear
unset _col
msg -bar3
echo  -e "\033[1mDIGITE A NOVA PORTA DE SERVIÇO \033[0m"
read -p $'\033[1m'" PORTA : "$'\033[0m' _col
#_PA=$(cat /etc/adm-lite/HYSTERIA/config.json | grep -i listen |cut -d '"' -f4 |sed -e 's/[^0-9]//ig')
_PA=$(cat /etc/adm-lite/HYSTERIA/config.json |jq -r .listen |sed -e 's/[^0-9]//ig')
  #sed -i "s%/bin/false%filemancgh%g" /etc/adm-lite/HYSTERIA/config.json
[[ ${_col} ]] && { 
sed -i "s/${_PA}/${_col}/" /etc/adm-lite/HYSTERIA/config.json 
sed -i "s/${_PA}/${_col}/" /etc/adm-lite/HYSTERIA/data
systemctl restart hysteria &>/dev/null
}
  ;;
  2)
clear&&clear
unset _col
msg -bar3
echo  -e "\033[1mDIGITE SEU NOVO OBFS \033[0m"
read -p $'\033[1m'" OBFS : "$'\033[0m' _col
_obfs=$(cat /etc/adm-lite/HYSTERIA/config.json |jq -r .obfs)
  #sed -i "s%/bin/false%filemancgh%g" /etc/adm-lite/HYSTERIA/config.json
[[ ${_col} ]] && { 
sed -i "s/${_obfs}/${_col}/" /etc/adm-lite/HYSTERIA/config.json 
sed -i "s/${_obfs}/${_col}/" /etc/adm-lite/HYSTERIA/data
systemctl restart hysteria &>/dev/null
}
;;
3)
clear&&clear
[[ $(cat /etc/adm-lite/HYSTERIA/config.json | grep -w '//"alpn"') ]] && { 
sed -i '12d' /etc/adm-lite/HYSTERIA/config.json 
sed -i '12i\        "alpn": "h3",' /etc/adm-lite/HYSTERIA/config.json 
} || {
sed -i '12d' /etc/adm-lite/HYSTERIA/config.json 
sed -i '12i\        //"alpn": "h3",' /etc/adm-lite/HYSTERIA/config.json 
}
systemctl restart hysteria &>/dev/null
;;
4)
clear&&clear
unset _col
msg -bar3
systemctl restart hysteria &>/dev/null
;;
5)
clear&&clear
rm -f /etc/adm-lite/HYSTERIA/*
systemctl disable hysteria &>/dev/null
systemctl remove hysteria &>/dev/null
rm -f /etc/systemd/system/hysteria.service
systemctl stop hysteria &>/dev/null
break
;;
  esac  
}

_menuH3(){
clear&&clear
msg -bar3
cat /etc/zivpn/data
msg -bar3
unset op
#[[ $(cat /etc/zivpn/config.json | grep -w '//"alpn"') ]] && _ap='\033[0;31mOFF' || _ap='\033[0;32mON'
menu_func "ADMINISTRAR USUARIOS" "ALTERAR PORTA" "REINICIAR SERVICIO" "\033[0;31mREMOVER SERVICIO"
msg -bar3
selecy=$(selection_fun 5)
case $selecy in
1)
cd /etc/zivpn/
[[ $(uname -m 2> /dev/null) != x86_64 ]] && {

  print_center -nama ' BAIXANDO MÓDULO DE CONTROLE '
  if wget --no-check-certificate -t3 -T3 -O /etc/ADMcgh/bin/CjsonUSER.bin https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/Cjson_USERS.bin &>/dev/null ; then
  chmod +x /etc/ADMcgh/bin/CjsonUSER.bin
  [[ -e /bin/CjsonUSER.bin ]] && rm -f /bin/CjsonUSER.bin
  ln -s /etc/ADMcgh/bin/CjsonUSER.bin /bin/CjsonUSER.bin
  msg -verd "[OK]"    
  else    
  msg -verm "[FALHA]"
  msg -bar3
  print_center -ama "NÃO FOI POSSÍVEL BAIXAR O BINÁRIO"
  print_center -verm "INSTALAÇÃO CANCELADA"
  read -p $'\033[1m'"ENTER PARA CONTINUAR"$'\033[0m'
  exit 0   
  fi

} || {
  print_center -nama ' BAIXANDO MÓDULO DE CONTROLE '
  if wget --no-check-certificate -t3 -T3 -O /etc/ADMcgh/bin/CjsonUSER.bin https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/bin/Cjson_USERS.bin &>/dev/null ; then
  chmod +x /etc/ADMcgh/bin/CjsonUSER.bin
  [[ -e /bin/CjsonUSER.bin ]] && rm -f /bin/CjsonUSER.bin
  ln -s /etc/ADMcgh/bin/CjsonUSER.bin /bin/CjsonUSER.bin
  msg -verd "[OK]"    
  else    
  msg -verm "[FALHA]"
  msg -bar3
  print_center -ama "NÃO FOI POSSÍVEL BAIXAR O BINÁRIO"
  print_center -verm "INSTALAÇÃO CANCELADA"
  read -p $'\033[1m'"ENTER PARA CONTINUAR"$'\033[0m'
  exit 0   
  fi
}
CjsonUSER.bin 
pkill CjsonUSER.bin &>/dev/null
ps aux | grep CjsonUSER.bin  | grep -v grep | awk '{print $2}' | xargs kill -9 &>/dev/null
rm -f CjsonUSER.bin
cd $HOME
;;
2)
clear&&clear
unset _col
msg -bar3
echo  -e "\033[1mDIGITE A NOVA PORTA DE SERVIÇO \033[0m"
read -p $'\033[1m'" PORTA : "$'\033[0m' _col
#_PA=$(cat /etc/adm-lite/HYSTERIA/config.json | grep -i listen |cut -d '"' -f4 |sed -e 's/[^0-9]//ig')
_PA=$(cat /etc/zivpn/config.json |jq -r .listen |sed -e 's/[^0-9]//ig')
  #sed -i "s%/bin/false%filemancgh%g" /etc/adm-lite/HYSTERIA/config.json
[[ ${_col} ]] && { 
sed -i "s/${_PA}/${_col}/" /etc/zivpn/config.json
sed -i "s/${_PA}/${_col}/" /etc/zivpn/data
systemctl restart zivpn &>/dev/null
read -p $'\033[1m'"PRESSIONE ENTER PARA RETORNAR"$'\033[0m'
}
;;
3)
systemctl restart zivpn &>/dev/null 
read -p $'\033[1m'"PRESSIONE ENTER PARA RETORNAR"$'\033[0m'
;;
4)
clear&&clear
rm -rf /etc/zivpn
systemctl disable zivpn &>/dev/null
systemctl remove zivpn &>/dev/null
rm -f /etc/systemd/system/zivpn.service
systemctl stop zivpn &>/dev/null
iptables -t nat -F PREROUTING  &>/dev/null
read -p $'\033[1m'"PRESSIONE ENTER PARA RETORNAR"$'\033[0m'
break
;;
0)
break 
;;
esac
}

_menuH2(){
clear&&clear
msg -bar3
cat /etc/adm-lite/HYSTERIA/data.yaml
msg -bar3
green "$APP_IMPORT_GUIDE"
yellow "El URI de configuración de Hysteria 2 (con salto de puerto) "
red "$(cat /root/hy/url.txt)"
yellow "El URI de configuración de Hysteria 2 (sin salto de puerto) "
red "$(cat /root/hy/url-nohop.txt)"
msg -bar3
unset op
[[ $(cat /etc/adm-lite/HYSTERIA/config.yaml | grep -w '//"alpn"') ]] && _ap='\033[0;31mOFF' || _ap='\033[0;32mON'
menu_func "ALTERAR PORTA" "CAMBIAR CONTRASEÑA" "REINICIAR SERVICIO" "\033[0;31mREMOVER SERVICIO"
msg -bar3
  selecy=$(selection_fun 5)  
case $selecy in
1)
clear&&clear
unset _col
msg -bar3
    oldport=$(cat /etc/adm-lite/HYSTERIA/config.yaml 2>/dev/null | sed -n 1p | awk '{print $2}' | awk -F ":" '{print $2}')    
	echo  -e "\033[1mDIGITE A NOVA PORTA DE SERVIÇO \033[0m"
	read -p $'\033[1m'"PORTA [1-65535] (PORTA RAMDOM ENTER): "$'\033[0m' port
    [[ -z $port ]] && port=$(shuf -i 2000-65535 -n 1)
    until [[ -z $(ss -tunlp | grep -w udp | awk '{print $5}' | sed 's/.*://g' | grep -w "$port") ]]; do
        if [[ -n $(ss -tunlp | grep -w udp | awk '{print $5}' | sed 's/.*://g' | grep -w "$port") ]]; then
            echo -e "\033[1m${RED} $port ${PLAIN} PORTA OCUPADA , REINTENTE NOVAMENTE!  \033[0m"
            read -p $'\033[1m'"PORTA [1-65535] (PORTA RAMDOM ENTER): "$'\033[0m' port
            [[ -z $port ]] && port=$(shuf -i 2000-65535 -n 1)
        fi
    done
    sed -i "1s#$oldport#$port#g" /etc/adm-lite/HYSTERIA/config.yaml
    sed -i "1s#$oldport#$port#g" /root/hy/hy-client.yaml
    sed -i "2s#$oldport#$port#g" /root/hy/hy-client.json
    sed -i "s#$oldport#$port#g" /root/hy/url.txt
    stophysteria && starthysteria
    green "Su puerto fue modificado Exitosamente : $port"
    cat /root/hy/url.txt
  ;;
  2)
clear&&clear
unset _col
msg -bar3
    oldpasswd=$(cat /etc/adm-lite/HYSTERIA/config.yaml 2>/dev/null | sed -n 20p | awk '{print $2}')
    oldobfs=$(cat /etc/adm-lite/HYSTERIA/config.yaml 2>/dev/null | sed -n 10p | awk '{print $2}')
	echo  -e "\033[1mDIGITE SEU NOVA CHAVE/SENHA \033[0m"
    read -p $'\033[1m'" (ENTER CHAVE RAMDON): "$'\033[0m' passwd
    [[ -z $passwd ]] && passwd=$(date +%s%N | md5sum | cut -c 1-8)

    sed -i "20s#$oldpasswd#$passwd#g" /etc/adm-lite/HYSTERIA/config.yaml
    sed -i "10s#$oldobfs#$passwd#g" /etc/adm-lite/HYSTERIA/config.yaml
    sed -i "3s#$oldpasswd#$passwd#g" /root/hy/hy-client.yaml
    sed -i "9s#$oldobfs#$passwd#g" /root/hy/hy-client.yaml
    sed -i "3s#$oldpasswd#$passwd#g" /root/hy/hy-client.json
    sed -i "8s#$oldobfs#$passwd#g" /root/hy/hy-client.json
    sed -i "s#$oldpasswd#$passwd#g" /root/hy/url.txt
    sed -i "s#$oldobfs#$passwd#g" /root/hy/url.txt
    stophysteria && starthysteria
    green "Su nueva contraseña $passwd se aplico Exitosamente"
    cat /root/hy/url.txt
;;
3)
stophysteria && starthysteria
;;
4)
clear&&clear
rm -f /etc/adm-lite/HYSTERIA/*
    systemctl stop hysteria-server.service >/dev/null 2>&1
    systemctl disable hysteria-server.service >/dev/null 2>&1
    rm -f /lib/systemd/system/hysteria-server.service /lib/systemd/system/hysteria-server@.service
    rm -rf /bin/Hysteria2 /etc/hysteria /root/hy /root/hysteria.sh
    rm -f /bin/Hysteria2
    iptables -t nat -F PREROUTING >/dev/null 2>&1
    netfilter-persistent save >/dev/null 2>&1
exit
;;
  esac  
}


OptimizedUDP(){
msg -bar3
print_center -verd "  AVISO !!! \n ESTA FUNÇÃO CONSISTE EM REMOVER SEGURANÇA \n E POTENCIADOR VELOCIDADE \n POTENCIANDO OS BUFFERS UDP \n LEMBRE-SE QUE NÃO É 100% SEGURO MANTENER ESTABILIDAD \n NOS MÉTODOS UDP "
msg -bar3

echo 0 >/proc/sys/net/ipv4/tcp_timestamps  

# Ruta al archivo que contiene el valor de tcp_max_syn_backlog
tcp_backlog_file="/proc/sys/net/ipv4/tcp_max_syn_backlog"

# Verifica si el archivo existe
if [ -f "$tcp_backlog_file" ]; then
    # Lee el valor actual de tcp_max_syn_backlog
    current_value=$(cat $tcp_backlog_file)

    # Verifica si el valor es menor a 4000
    if [ "$current_value" -lt 4000 ]; then
        echo 4096 > $tcp_backlog_file
    else
        print_center " NÃO REAJUSTADO!!"
    fi
fi
sudo systemctl restart networking &>/dev/null

read -p $'\033[1m'" PRESSIONE ENTER PARA VOLTAR!!"$'\033[0m'
}

_reglas(){
clear&&clear
msg -bar3
# Nueva interfaz de red predeterminada
INTERFAZ_RED=$(ip -4 route ls | grep default | grep -Po '(?<=dev )(\S+)' | head -1)

# Obtener las reglas actuales de la tabla nat
REGLES_NAT=$(sudo iptables -t nat -L PREROUTING  -n --line-numbers)

# Mostrar las reglas actuales
echo $'\033[1m'"REGLAS ATUAIS DA TABLA NAT:"$'\033[0m'
msg -bar3
echo "$REGLES_NAT"
msg -bar3
# Solicitar al usuario que seleccione un número de línea para editar
read -p $'\033[1m'"SELECIONE O NNMERO DE LINHA PARA EDITAR A REGRA (OU DIGITE '0' PARA SAIR): "$'\033[0m' NUMERO_LINEA

# Salir si se ingresa '0'
if [ "$NUMERO_LINEA" -eq 0 ]; then
    return
fi

# Obtener la información de la regla seleccionada
INFO_REGLA=$(echo "$REGLES_NAT" | grep "^$NUMERO_LINEA" | awk '{print $2, $9, $10, $11, $12}')

msg -bar3
echo -e "\033[1m USA O EXEMPLO \n R-INICIAL:R-FINAL N-PORTA(MISMO-PORTA)\033[0m"
msg -bar3
# Solicitar al usuario el nuevo rango y puerto de destino
read -p $'\033[1m'"DIGITE O NOVO RANGO DE PORTAS E PORTA DE DESTINO (EXEMPLO: 30000:60000 8888): "$'\033[0m' NUEVO_RANGO_PUERTOS NUEVO_PUERTO_DESTINO

# Editar la regla seleccionada con los nuevos valores
sudo iptables -t nat -R PREROUTING $NUMERO_LINEA -i $INTERFAZ_RED -p udp --dport $NUEVO_RANGO_PUERTOS -j DNAT --to-destination :$NUEVO_PUERTO_DESTINO

# Mostrar las reglas actualizadas
echo $'\033[1m'"REGLAS ACTUALIZADAS DA TABLA NAT:"$'\033[0m'
sudo iptables -t nat -L PREROUTING -n --line-numbers
read -p $'\033[1m'"ENTER PARA SAIR"$'\033[0m'
}

rm -f /tmp/*
#chekKEY &>/dev/null

unset _So _Cu _HIS _HIS2
while : 
[[ $(ps x | grep -w 'udpServer'| grep -v grep) ]] && _So="$(msg -verd 'ON')" || _So="$(msg -verm2 'OFF')"
[[ $(ps x | grep -w 'UDP-Custom'| grep -v grep) ]] && _Cu="$(msg -verd 'ON')" || _Cu="$(msg -verm2 'OFF')"
[[ $(ps x | grep -w '/bin/hysteria' | grep -v grep) ]] && _HIS="$(msg -verd 'ON')" || _HIS="$(msg -verm2 'OFF')"
[[ $(ps x | grep -w '/bin/Hysteria2'| grep -v grep) ]] && _HIS2="$(msg -verd 'ON')" || _HIS2="$(msg -verm2 'OFF')"
[[ $(ps x | grep -w 'ZipVPN'| grep -v grep) ]] && _zip="$(msg -verd 'ON')" || _zip="$(msg -verm2 'OFF')"
_MSYS=" \n$(print_center "\033[1;35mUSUÁRIOS SSH DO SISTEMA")"
_MSYS2="\n$(print_center "\033[1;35mNÃO SOPORTA USUÁRIOS DE SISTEMA")"
__MSYS2="\n$(print_center "\033[1;35mNULL")"

do
unset port
  tittle
  #menu_func " UDP-REQUEST  SocksIP    \033[0;31m[${_So}\033[0;31m]${_MSYS}" "UDP-CUSTOM HTTPCustom \033[0;31m[${_Cu}\033[0;31m]${_MSYS}" "UDP-Hysteria APPMod's \033[0;31m[${_HIS}\033[0;31m] ${_MSYS}"
  echo -e "\033[1;35m [${cor[2]}01\033[1;35m]\033[1;33m ${flech}${cor[3]}UDP-REQUEST  SOCKSIP         \033[1;31m[${_So}\033[1;31m] ${_MSYS}\033[0m"
  echo -e "\033[1;35m [${cor[2]}02\033[1;35m]\033[1;33m ${flech}${cor[3]}UDP-PERSONALIZADO HTTPCUSTOM        \033[1;31m[${_Cu}\033[1;31m] ${_MSYS}\033[0m"
  echo -e "\033[1;35m [${cor[2]}03\033[1;35m]\033[1;33m ${flech}${cor[3]}UDP-HYSTERIA APPMOD'S        \033[1;31m[${_HIS}\033[1;31m] ${_MSYS}\033[0m"
  echo -e "\033[1;35m [${cor[2]}04\033[1;35m]\033[1;33m ${flech}${cor[3]}UDP-Hysteria2 HTTP-INJECTOR  \033[1;31m[${_HIS2}\033[1;31m] ${_MSYS2}\033[0m"
  echo -e "\033[1;35m [${cor[2]}05\033[1;35m]\033[1;33m ${flech}${cor[3]}UDP-ZIPVPN APPMOD'S          \033[1;31m[${_zip}\033[1;31m] ${_MSYS2}\033[0m"
  echo -e "\033[1;35m [${cor[2]}06\033[1;35m]\033[1;33m ${flech}${cor[3]}EDITAR REGLAS UDP (${TTcent})\033[1;31m] ${__MSYS2}\033[0m"
  echo -e "\033[1;35m [${cor[2]}07\033[1;35m]\033[1;33m ${flech}${cor[3]}UDP BUFFERS VELOCIDADE ​​BOOST\033[0m"
  msg -bar3
  echo -ne "$(msg -verd "  [0]") $(msg -verm2 "=>>") " && msg -bra "\033[1;41m VOLTAR "
  msg -bar3
  opcion=$(selection_fun 7)
  case $opcion in
  1)source <(curl -sSL https://www.dropbox.com/s/vyzxgbdw7oz8fmr/UDPserver.org.sh) && break;;
  2)source <(curl -sSL https://www.dropbox.com/s/tiskirto505v3p7/udp-custom.sh) && break;;
  3)[[ $(ps x | grep -w "/bin/hysteria"| grep -v grep) ]] && _menuH || _hysteria ;;
  4)[[ $(ps x | grep -w "/bin/Hysteria2"| grep -v grep) ]] && _menuH2 || _hysteria2 ;;
  5)[[ $(ps x | grep -w "/bin/ZipVPN"| grep -v grep) ]] && _menuH3 || zip_udp ;;
  6)_reglas ;;
  7)OptimizedUDP ;;
  0)break;;
  esac  
done



pruebas(){

echo '[Unit]
Description=HysteriaUDP MOD Service BY @ChumoGH
After=network.target

[Service]
User=root
Group=root'	> /etc/adm-lite/HYSTERIA/hysteria.service
echo "ExecStartPost=${sys} net.ipv4.ip_forward=1
ExecStartPost=${sys} net.ipv4.conf.all.rp_filter=0
ExecStartPost=${sys} net.ipv4.conf.${interfas}.rp_filter=0
ExecStartPost=${ip4t} -t nat -A PREROUTING -i ${interfas} -p udp --dport 10000:65000 -j DNAT --to-destination :36712
ExecStartPost=${ip6t} -t nat -A PREROUTING -i ${interfas} -p udp --dport 10000:65000 -j DNAT --to-destination :36712
ExecStopPost=${ip4t} -t nat -D PREROUTING -i ${interfas} -p udp --dport 10000:65000 -j DNAT --to-destination :36712
ExecStopPost=${ip6t} -t nat -D PREROUTING -i ${interfas} -p udp --dport 10000:65000 -j DNAT --to-destination :36712" >> /etc/adm-lite/HYSTERIA/hysteria.service

echo 'WorkingDirectory=/etc/adm-lite/HYSTERIA
Environment="PATH=/etc/adm-lite/HYSTERIA"
ExecStart=/bin/hysteria -config /etc/adm-lite/HYSTERIA/config.json server

[Install]
WantedBy=multi-user.target
' >> /etc/adm-lite/HYSTERIA/hysteria.service
		
}