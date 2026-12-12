function swap(){
#echo -e "Se instalara la particion SWAP en tu vps"
echo -e "\033[1mDIGITE A QUANTIDADE DE GB, SIMILAR OU SUPERIOR A SEU MEMÓRIA RAM\033[0m"
echo -e "\033[1m     NÃO PODE EXCEDER O TAMANHO DO DISCO DURO DE SUA VPS\033[0m"
echo -e "\033[1mEXEMPLO : 4G\033[0m"
gbswap=2
echo -e "\033[1mQUANTOS GB DESEJA ADICIONAR A MEMÓRIA SWAP\033[0m"
read -p ": " gbswap
set -e
fallocate -l $gbswap /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo "/swapfile   none    swap    sw    0   0" | sudo tee -a /etc/fstab
echo -e "\033[1mPROCESSO FINALIZADO [COMPLETE]\033[0m"
echo -e "\033[1;31mPRESSIONE ENTER PARA CONTINUAR\033[0m"
read -p " "
exit
}
swap
