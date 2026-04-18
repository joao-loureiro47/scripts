#!/bin/bash

LOG="auditoria_$(date +%Y-%m-%d_%H-%M-%S).log"

echo "Iniciando auditoria de segurança..." | tee $LOG
echo "Data: $(date)" | tee -a $LOG
echo "Sistema: $(uname -a)" | tee -a $LOG
echo "----------------------------------------" | tee -a $LOG

echo -e "\n[1] Processos suspeitos" | tee -a $LOG
ps aux --sort=-%cpu | head -n 25 | tee -a $LOG

echo -e "\n[2] Processos consumindo mais memória" | tee -a $LOG
ps aux --sort=-%mem | head -n 25 | tee -a $LOG

echo -e "\n[3] Conexões de rede ativas" | tee -a $LOG
ss -tulnp | tee -a $LOG

echo -e "\n[4] Processos com conexão externa" | tee -a $LOG
lsof -i -P -n | tee -a $LOG

echo -e "\n[5] Pacotes instalados recentemente" | tee -a $LOG
grep installed /var/log/pacman.log | tail -n 50 | tee -a $LOG

echo -e "\n[6] Serviços ativos" | tee -a $LOG
systemctl list-units --type=service --state=running | tee -a $LOG

echo -e "\n[7] Cron jobs do sistema" | tee -a $LOG
cat /etc/crontab 2>/dev/null | tee -a $LOG

echo -e "\n[8] Cron jobs de usuários" | tee -a $LOG
for user in $(cut -f1 -d: /etc/passwd); do
    crontab -u $user -l 2>/dev/null
done | tee -a $LOG

echo -e "\n[9] Arquivos ocultos no /tmp" | tee -a $LOG
ls -la /tmp | tee -a $LOG

echo -e "\n[10] Arquivos executáveis suspeitos em /tmp" | tee -a $LOG
find /tmp -type f -executable 2>/dev/null | tee -a $LOG

echo -e "\n[11] Verificando rootkits (se rkhunter estiver instalado)" | tee -a $LOG
if command -v rkhunter &> /dev/null
then
    rkhunter --check --skip-keypress | tee -a $LOG
else
    echo "rkhunter não instalado" | tee -a $LOG
fi

echo -e "\n[12] Verificando chkrootkit (se instalado)" | tee -a $LOG
if command -v chkrootkit &> /dev/null
then
    chkrootkit | tee -a $LOG
else
    echo "chkrootkit não instalado" | tee -a $LOG
fi

echo -e "\n[13] Usuários do sistema" | tee -a $LOG
cut -d: -f1 /etc/passwd | tee -a $LOG

echo -e "\n[14] Grupos com sudo" | tee -a $LOG
grep -E 'sudo|wheel' /etc/group | tee -a $LOG

echo -e "\n[15] Histórico de login" | tee -a $LOG
last -n 20 | tee -a $LOG

echo -e "\nAuditoria concluída." | tee -a $LOG
echo "Arquivo gerado: $LOG"
