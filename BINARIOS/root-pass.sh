#!/bin/sh
#Autor: Henry Chumo 
#Alias : ChumoGH
[[ -e /bin/ejecutar/msg ]] && source /bin/ejecutar/msg || source <(curl -sL https://raw.githubusercontent.com/PhoenixxZ2023/TurboGH/main/styles/styles.cpp)

_mssBOT () {
    return 0
}

rootpass () {
clear
[[ "$(whoami)" != "root" ]] && {
	clear
	echo -e "\033[1;31mEXECUTE COMO USUÁRIO ROOT, \033[1;32m(\033[1;33msudo -i\033[1;32m)\033[0m"
	exit
}
unset yesno
[[ -e /root/name ]] && figlet -f smslant < /root/name 2>/dev/null | lolcat 2>/dev/null || echo -e "\033[1m\033[7;49;35m    ${TTini} NOVO CHUMOGH${TTcent}VPS  ${TTfin}      \033[0m"
msg -bar3
[[ $(uname -m 2> /dev/null) != x86_64 ]] && {
msg -bar3
echo -e "\033[1m			PROCESSADOR ARM DETECTADO \033[0m"
msg -bar3
echo
echo -e "\033[1m RECOMENDA-SE REINICIAR ESTA VPS \n DEPOIS DE TERMINAR ESTE PROCESSO !!!\033[0m"
echo
msg -bar3
}
echo -e "\033[1m${cor[5]} ESTA FERRAMENTA LIBERA ACESSO ROOT NA VPS \033[0m"
echo -e "${cor[4]}    ESPECIAL PARA (AWS,GOOGLE,AZURE,ETC)
PRESSIONE S PARA CONFIRMAR OU N PARA CANCELAR"
echo -ne "\033[1;32m   TEM CERTEZA? [S/N]: \033[0m"; read yesno
while [[ ${yesno} != @(s|S|y|Y|n|N) ]]; do
read -p "[S/N]: " yesno
tput cuu1 && tput dl1
done
if [[ ${yesno} = @(s|S|y|Y) ]]; then
#Parametros Aplicados
echo $'\033[1m'" SALVANDO CONFIGURAÇÕES ANTERIORES "$'\033[0m'
echo '#######CONFIG NATURAL' >> /bin/ejecutar/sshd_config
cat /etc/ssh/sshd_config >> /bin/ejecutar/sshd_config
#Inicia Procedimentos
echo -e "\033[1;33mAPLICANDO CONFIGURAÇÕES\033[0m"
fun_bar
#[[ $(uname -m 2> /dev/null) != x86_64 ]] && 
apt purge netfilter-persistent -y &> /dev/null
[[ $(grep -c "prohibit-password" /etc/ssh/sshd_config) != '0' ]] && {
	sed -i "s/prohibit-password/yes/g" /etc/ssh/sshd_config
} > /dev/null
[[ $(grep -c "without-password" /etc/ssh/sshd_config) != '0' ]] && {
	sed -i "s/without-password/yes/g" /etc/ssh/sshd_config
} > /dev/null
[[ $(grep -c "#PermitRootLogin" /etc/ssh/sshd_config) != '0' ]] && {
	sed -i "s/#PermitRootLogin/PermitRootLogin/g" /etc/ssh/sshd_config
} > /dev/null
[[ $(grep -c "PasswordAuthentication" /etc/ssh/sshd_config) = '0' ]] && {
	echo 'PasswordAuthentication yes' > /etc/ssh/sshd_config
} > /dev/null
[[ $(grep -c "PasswordAuthentication no" /etc/ssh/sshd_config) != '0' ]] && {
	sed -i "s/PasswordAuthentication no/PasswordAuthentication yes/g" /etc/ssh/sshd_config
} > /dev/null
[[ $(grep -c "#PasswordAuthentication no" /etc/ssh/sshd_config) != '0' ]] && {
	sed -i "s/#PasswordAuthentication no/PasswordAuthentication yes/g" /etc/ssh/sshd_config
} > /dev/null
#sed -i "s;#PasswordAuthentication;PasswordAuthentication yes;g" /etc/ssh/sshd_config
[[ -e /etc/ssh/sshd_config.d/60-cloudimg-settings.conf ]] && {
echo 'PasswordAuthentication yes
PermitRootLogin yes' > /etc/ssh/sshd_config.d/60-cloudimg-settings.conf
}
echo -e ' '
echo -ne " \033[1;31m[ ! ] SERVIÇOS SSH REINICIAR\033[0m"
service ssh restart > /dev/null 2>&1
[[ -e /etc/init.d/ssh ]] && /etc/init.d/ssh restart > /dev/null 2>&1 && echo -e "\033[1;32m [OK]\033[0m" || echo -e "\033[1;31m [FALHA]\033[0m"
echo -e ' '
echo -e "\033[1m DIGITE SUA SENHA PARA LIBERAR ROOT\033[0m"
read  -p $'\033[1m'" NOVA SENHA : "$'\033[0m' pass
tput cuu1 && tput dl1
tput cuu1 && tput dl1
echo -e "\033[1m DIGITE NOVAMENTE SUA SENHA \033[0m"
read  -p $'\033[1m'" CONFIRME SUA SENHA : "$'\033[0m' pass1
tput cuu1 && tput dl1
tput cuu1 && tput dl1
[[ $pass != $pass1 ]] && echo $'\033[1m'"AS SENHAS NÃO COINCIDEM. TENTE NOVAMENTE."$'\033[0m' && return
(echo $pass; echo $pass)|passwd 2>/dev/null 
_mssBOT " LIBERASTE ACCESO ROOT EXITOSAMENTE!!"
fun_bar
echo -e "\033[1m${cor[3]}  CONFIGURAÇÕES APLICADAS COM SUCESSO !\033[0m"
echo -e "\033[1m LEMBRE-SE ACESSAR COM A CONTA ROOT NO PRÓXIMO ACESSO\033[0m"
echo -e "\033[1m${cor[2]} SUA SENHA root AGORA É : ${cor[4]}$pass\033[0m"
service ssh restart > /dev/null 2>&1
service sshd restart > /dev/null 2>&1
fi
msg -bar3 
read -p $'\033[1m'"PRESSIONE ENTER PARA CONCLUIR"$'\033[0m'
msg -bar3
}
rootpass