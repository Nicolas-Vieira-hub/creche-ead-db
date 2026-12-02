#!/usr/bin/env bash
# Backup DIFERENCIAL (quarta 02:00): TODOS os binlogs desde o último full (cumulativo).
set -euo pipefail
DEST=/backup/diff; DATA=$(date +%F); mkdir -p "$DEST"
ULTIMO_FULL=$(ls -t /backup/full/creche_ead_full_*.gpg | head -1)
mysql --defaults-file=/etc/mysql/backup.cnf -e "FLUSH BINARY LOGS;"
find /var/lib/mysql-binlog -name 'mysql-bin.[0-9]*' -newer "$ULTIMO_FULL" -print0 \
  | tar --null -czf - -T - | gpg --batch --yes --encrypt --recipient dba@creche.example \
  --output "$DEST/creche_ead_diff_$DATA.tar.gz.gpg"
find "$DEST" -name 'creche_ead_diff_*' -mtime +35 -delete
logger -t backup_creche "DIFERENCIAL ok"
