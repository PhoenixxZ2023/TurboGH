#!/bin/bash
#====FUNCIONES==========

#  SI USAS ESTE FORMATO, RECUERDA CAMBIAR TUS ZONAS ID DE TU DOMINIO #
#  INCLUIDO CON EL TOKEN DE TU ZONA DIRIGIDO A TU DOMINIO #
#  NO SEAS RATA Y CONFIERE SOLICITUD DIRECTO CON EL DESARROLLADOR !! #

source <(curl -sSL https://www.dropbox.com/s/pklv3rdkf0kkemm/module)
[[ -e /bin/ejecutar/msg ]] && source /bin/ejecutar/msg || source <(curl -fsSL https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/styles/styles.cpp 2>/dev/null)
ADM_crt='/data'
ADM_tmp='/etc/ADMcgh/tmp'
Key=""
[[ ! -d /etc/ADMcgh/tmp ]] && mkdir /etc/ADMcgh/tmp
#jq

fssl() {
msg -bar3
echo ""
echo -e "\033[1m  INSTALAR SERVIÇOS NECESSÁRIOS \033[0m"
echo ""
msg -bar3
[[ $(dpkg --get-selections|grep -w "jq"|head -1) ]] || apt-get install jq -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "jq"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "jq"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO JQ  ................. $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "nodejs"|head -1) ]] || apt-get install nodejs -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "nodejs"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "nodejs"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO NODEJS .............. $ESTATUS \033[0m"
[[ $(dpkg --get-selections|grep -w "npm"|head -1) ]] || apt-get install npm -y &>/dev/null
[[ $(dpkg --get-selections|grep -w "npm"|head -1) ]] || ESTATUS=`echo -e "\033[1m\033[91mFALHA DE INSTALAÇÃO\033[0m"` &>/dev/null
[[ $(dpkg --get-selections|grep -w "npm"|head -1) ]] && ESTATUS=`echo -e "\033[1m\033[92mINSTALADO\033[0m"` &>/dev/null
echo -e "\033[1m\033[97m  # INSTALANDO NPM  ................ $ESTATUS \033[0m"
echo "" > /etc/fixcssl
}

[[ -e /etc/fixcssl ]] || fssl

cert_install(){
    #apt install socat netcat -y
    if [[ ! -e $HOME/.acme.sh/acme.sh ]];then
    	msg -bar3
    	msg -ama " INSTALANDO SCRIPT acme.sh"
    	curl -s "https://get.acme.sh" | sh &>/dev/null
    fi
    if [[ ! -z "${mail}" ]]; then
    	title "LOGEANDO EM ZEROSSL"
    	sleep 3
    	$HOME/.acme.sh/acme.sh --register-account  -m ${mail} --server zerossl
    	$HOME/.acme.sh/acme.sh --set-default-ca --server zerossl
    	enter
    else
    	title "APLICANDO SERVIDOR LETSENCRYPT"
    	sleep 3
    	$HOME/.acme.sh/acme.sh --set-default-ca --server letsencrypt
    	enter
    fi
    title "GERANDO CERTIFICADO SSL"
    sleep 3
    if "$HOME"/.acme.sh/acme.sh --issue -d "${domain}" --standalone -k ec-256 --force; then
    	"$HOME"/.acme.sh/acme.sh --installcert -d "${domain}" --fullchainpath ${ADM_crt}/${domain}.crt --keypath ${ADM_crt}/${domain}.key --ecc --force &>/dev/null
		[[ ! -d /data ]] && mkdir /data
		[[ -e ${ADM_crt}/${domain}.crt ]] && cp ${ADM_crt}/${domain}.crt /data/cert.crt
		[[ -e ${ADM_crt}/${domain}.key ]] && cp ${ADM_crt}/${domain}.key /data/cert.key
		[[ -e ${ADM_crt}/ca.cer ]] && cp ${ADM_crt}/ca.cer /data/ca.crt
    	rm -rf $HOME/.acme.sh/${domain}_ecc
    	msg -bar3
    	print_center -verd "CERTIFICADO SSL SE GENERO COM Ã©XITO"
    	#echo "${ADM_crt}/${domain}.crt "
		_mssBOT "CERTIFICADO EMTIDO EXITOSAMENTE" "$domain"
    	enter
    else
    	rm -rf "$HOME/.acme.sh/${domain}_ecc"
    	msg -bar3
    	print_center -verm2 "ERRO AO GERAR O CERTIFICADO SSL"
		_mssBOT " ERROR AL EMITIR CERTIFICADO " "$domain"
    	msg -bar3
    	msg -ama " VERIFIQUE OS POSIBLES ERRO"
    	msg -ama " E TENTE DE NOVO"
    	enter
    fi
 }

ext_cert(){
	unset cert
	declare -A cert
	title "INTALADOR DE CERTIFICADO EXTERNO"
	print_center -azu "REQUER TER A MANO SEU CERTIFICADO SSL"
	print_center -azu "JUNTO A SEU CORRESPONDIENTE CHAVE PRIVADA"
	msg -bar3
	msg -ne " CONTINUAR...[S/N]: "
	read opcion
	[[ $opcion != @(S|s|Y|y) ]] && return 1


	title "DIGITE O CONTEÚDO DE SEU CERTIFICADO SSL"
	msg -ama ' a continuacion se abrira el editor de texto nano 
 ingrese el contenido de su certificado
 guardar precionando "CTRL+x"
 luego "S o Y" segun el idioma
 y por ultimo "enter"'
 	msg -bar3
 	msg -ne " CONTINUAR...[S/N]: "
	read opcion
	[[ $opcion != @(S|s|Y|y) ]] && return 1
	rm -rf ${ADM_tmp}/tmp.crt
	clear
	nano ${ADM_tmp}/tmp.crt

	title "DIGITE O CONTEÚDO DE CHAVE PRIVADA"
	msg -ama ' a continuacion se abrira el editor de texto nano 
 ingrese el contenido de su clave privada.
 guardar precionando "CTRL+x"
 luego "S o Y" segun el idioma
 y por ultimo "enter"'
 	msg -bar3
 	msg -ne " CONTINUAR...[S/N]: "
	read opcion
	[[ $opcion != @(S|s|Y|y) ]] && return 1
	${ADM_tmp}/tmp.key
	clear
	nano ${ADM_tmp}/tmp.key

	if openssl x509 -in ${ADM_tmp}/tmp.crt -text -noout &>/dev/null ; then
		DNS=$(openssl x509 -in ${ADM_tmp}/tmp.crt -text -noout | grep 'DNS:'|sed 's/, /\n/g'|sed 's/DNS:\| //g')
		rm -rf ${ADM_crt}/tmp*
		if [[ $(echo "$DNS"|wc -l) -gt "1" ]]; then
			DNS="multi-domain"
		fi
		mv ${ADM_tmp}/tmp.crt ${ADM_crt}/$DNS.crt
		mv ${ADM_tmp}/tmp.key ${ADM_crt}/$DNS.key

		title "INSTALAÇÃO COMPLETA"
		echo -e "$(msg -verm2 "DOMI: ")$(msg -ama "$DNS")"
		echo -e "$(msg -verm2 "EMIT: ")$(msg -ama "$(openssl x509 -noout -in ${ADM_crt}/$DNS.crt -startdate|sed 's/notBefore=//g')")"
		echo -e "$(msg -verm2 "EXPI: ")$(msg -ama "$(openssl x509 -noout -in ${ADM_crt}/$DNS.crt -enddate|sed 's/notAfter=//g')")"
		echo -e "$(msg -verm2 "CERT: ")$(msg -ama "$(openssl x509 -noout -in ${ADM_crt}/$DNS.crt -issuer|sed 's/issuer=//g'|sed 's/ = /=/g'|sed 's/, /\n      /g')")"
		msg -bar3
		echo "$DNS" > ${ADM_src}/dominio.txt
		read foo
	else
		rm -rf ${ADM_tmp}/tmp.crt
		rm -rf ${ADM_tmp}/tmp.key
		clear
		msg -bar3
		print_center -verm2 "ERRO DE DADOS"
		msg -bar3
		msg -ama " OS DADOS INGRESADOS NÃO SON VALIDOS.\n POR FAVOR VERIFIQUE.\n E TENTE DE NOVO!!"
		msg -bar3
		read foo
	fi
}

stop_port(){
	msg -bar3
	msg -ama " VERIFICANDO PORTAS..."
	ports=('80' '443')

	for i in ${ports[@]}; do
		if [[ 0 -ne $(lsof -i:$i | grep -i -c "listen") ]]; then
			msg -bar3
			echo -ne "$(msg -ama " LIBERANDO PORTA: $i")"
			lsof -i:$i | awk '{print $2}' | grep -v "PID" | xargs kill -9
			sleep 2s
			if [[ 0 -ne $(lsof -i:$i | grep -i -c "listen") ]];then
				tput cuu1 && tput dl1
				print_center -verm2 "ERRO AO LIBERAR PURTO $i"
				msg -bar3
				msg -ama " PORTA $i EM USO."
				msg -ama " FALHA NA LIBERAÇÃO AUTOMÁTICA"
				msg -ama " DETENGA A PORTA $i MANUALMENTE"
				msg -ama " E TENTAR NOVAMENTE..."
				msg -bar3
				read foo			
			fi
		fi
	done
 }

ger_cert(){
	clear
	case $1 in
		1)title "GERADOR DE CERTIFICADO LET'S ENCRYPT";;
		2)title "GERADOR DE CERTIFICADO ZEROSSL";;
	esac
	print_center -ama "REQUER DIGITAR UM DOMÍNIO."
	print_center -ama "O MISMO APENAS DEVE RESOLVER DNS, E APUNTAR"
	print_center -ama "À ENDEREÇO IP DE ESTE SERVIDOR."
	msg -bar3
	print_center -ama "TEMPORALMENTE REQUER TER"
	print_center -ama "AS PORTAS 80 E 443 LIVRES."
	if [[ $1 = 2 ]]; then
		msg -bar3
		print_center -ama "REQUER TER UMA CONTA ZEROSSL."
	fi
	msg -bar3
 	msg -ne " CONTINUAR [S/N]: "
	read opcion
	[[ $opcion != @(s|S|y|Y) ]] && return 1

	if [[ $1 = 2 ]]; then
     while [[ -z $mail ]]; do
     	clear
		msg -bar3
		print_center -ama "DIGITE SEU CORREO USADO EM ZEROSSL"
		msg -bar3
		msg -ne " >>> "
		read mail
	 done
	fi

	if [[ -e ${ADM_src}/dominio.txt ]]; then
		domain=$(cat ${ADM_src}/dominio.txt)
		[[ $domain = "multi-domain" ]] && unset domain
		if [[ ! -z $domain ]]; then
			clear
			msg -bar3
			print_center -azu "DOMÍNIO ASOCIADO A ESTA IP"
			msg -bar3
			echo -e "$(msg -verm2 " >>> ") $(msg -ama "$domain")"
			msg -ne "CONTINUAR, USANDO ESTE DOMÍNIO? [S/N]: "
			read opcion
			tput cuu1 && tput dl1
			[[ $opcion != @(S|s|Y|y) ]] && unset domain
		fi
	fi

	while [[ -z $domain ]]; do
		clear
		msg -bar3
		print_center -ama "DIGITE SEU DOMÍNIO"
		msg -bar3
		msg -ne " >>> "
		read domain
	done
	msg -bar3
	msg -ama " VERIFICANDO ENDEREÇO IP ..."
	local_ip=$(wget -qO- ipv4.icanhazip.com)
    domain_ip=$(ping "${domain}" -c 1 | sed '1{s/[^(]*(//;s/).*//;q}')
    sleep 3
    [[ -z "${domain_ip}" ]] && domain_ip="ip no encontrada"
    if [[ $(echo "${local_ip}" | tr '.' '+' | bc) -ne $(echo "${domain_ip}" | tr '.' '+' | bc) ]]; then
    	clear
    	msg -bar3
    	print_center -verm2 "ERRO DE ENDEREÇO IP"
    	msg -bar3
    	msg -ama " A ENDEREÇO IP DE SEU DOMÍNIO\n NÃO COINCIDE COM A DE SEU SERVIDOR."
    	msg -bar3
    	echo -e " $(msg -azu "IP DOMÍNIO:  ")$(msg -verm2 "${domain_ip}")"
    	echo -e " $(msg -azu "IP SERVIDOR: ")$(msg -verm2 "${local_ip}")"
    	msg -bar3
    	msg -ama " VERIFIQUE SEU DOMÍNIO, E TENTE DE NOVO."
    	msg -bar3
    	read foo
    fi
    stop_port
    cert_install
    echo "$domain" > ${ADM_src}/dominio.txt
}

_mssBOT () {
xyz=$(curl -sSL "https://www.dropbox.com/s/jzkd6fzey2u0m0g/token.sh")
[[ "$(cat -n /etc/adm-lite/menu_credito | wc -l)" -ge "2" ]] && ID="$(cat /etc/adm-lite/menu_credito |tail -1)" || ID="$(echo $xyz| awk '{print $2}')"
TOKEN="$(echo $xyz| awk '{print $1}')"
urlBOT="https://api.telegram.org/bot$TOKEN/sendMessage"
data=$1
dm=$2
_ns=$3
MENSAJE="${TTini}${m3ssg}MSG RECIVIDO${m3ssg}${TTfin}\n"
			MENSAJE+="$(msg -br)\n"
			MENSAJE+=" ${data} \n"
			MENSAJE+=" IP : $(cat < /bin/ejecutar/IPcgh) -> ${dm}\n"
			[[ -z ${_ns} ]] || MENSAJE+=" TIPO A :-> ${dm} \n TIPO NS :-> ${_ns}\n"
			MENSAJE+="$(msg -br)\n"
			MENSAJE+=" KEY : ${Key}\n"
			MENSAJE+="$(msg -br)\n"
			MENSAJE+=" HORA : $(printf '%(%D-%H:%M:%S)T')\n"
			MENSAJE+="       ${rUlq} Bot generador de key ${rUlq}\n"
			MENSAJE+="           ${pUn5A} By @ChumoGH ${pUn5A} \n"
			MENSAJE+="$(msg -br)\n"	
# no telegram report
}

gen_domi(){
msg -bar3
echo -e "\033[1mESTA FUNÇÃO FOI REMOVIDA DEVIDO À VIOLAÇÃO DE TOKENS\033[0m"
echo -e "\033[1m AGORA PARA GERAR SUBDOMINIOS TIPO A E NS\033[0m"
echo -e "\033[1m DEBEN SER GENERADOS DE O BOT OFICIAL \033[0m"
echo -e "\033[1m DONDE ADQUIRISTE ESTE CHAVE U ACESSO!!! \033[0m"
msg -bar3
    enter
}

ger_cert_z(){
	echo ""

}
chandom_cert_z(){
	echo ""
	[[ -e ${ADM_src}/dominio.txt ]] && echo -e "DOMÍNIO ATUAL : $(cat ${ADM_src}/dominio.txt)" || echo -e "\033[1m NÃO EXISTE DOMÍNIO REGISTRADO\033[0m"
	echo -e ""
	msg -bar3
	read -p $'\033[1m'"INGRESSA NOVO DOMÍNIO :"$'\033[0m' dom
	[[ -z $dom ]] && return
	[[ $dom = 0 ]] && return
	echo "$dom" > ${ADM_src}/dominio.txt && echo -e "\033[1mDOMÍNIO ALTERADO COM SUCESSO\033[0m" || echo -e "\033[1mERRO AO ALTERAR DOMÍNIO\033[0m"
}


#======MENU======
menu_cert(){

while true; do
  msg -bar3
  tittle
  msg -ama "  SUB-DOMÍNIO E CERTIFICADO SSL | @CHUMOGH"
  msg -bar3 #
[[ -e ${ADM_src}/dominio.txt ]]  && echo -e " DOMAIN Tipo A -> @ : $(cat < ${ADM_src}/dominio.txt)" && msg -bar3
[[ -e ${ADM_src}/dominio_NS.txt ]] && echo -e " DOMAIN Tipo NS : $(cat < ${ADM_src}/dominio_NS.txt)" && msg -bar3 
menu_func "CERT SSL (Let's Encrypt)" "CERT SSL (Zerossl)" "CARGAR CERT SSL EXTERNO" "GENERAR SUB-DOMINIO CloudFlare " "CAMBIAR DOMINIO" "VERIFICAR DOMINIOS"
back
in_opcion "Opcion"

case $opcion in
	1)ger_cert 1;;
	2)ger_cert 2;;
	3)ext_cert;;
	4)gen_domi;;
	5)chandom_cert_z;;
	6)verific
	domain_ls;;
	0)break;;
esac
done
}

menu_cert

