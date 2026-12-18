#!/bin/sh
# Media type Zabbix "Script" : ajoute une ligne horodatee par alerte
# $1 = destinataire ({ALERT.SENDTO}), $2 = sujet ({ALERT.SUBJECT}), $3 = message ({ALERT.MESSAGE})
LOG=/var/log/zabbix/alerts.log
printf '%s | %s | %s | %s\n' "$(date '+%F %T')" "$1" "$2" "$(printf '%s' "$3" | tr '\n' ' ')" >> "$LOG"
