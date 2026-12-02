#!/usr/bin/env bash
# Backup INCREMENTAL: copia os binlogs fechados (diário 02:00; de hora em hora para RPO de 1h).
set -euo pipefail
BINDIR=/var/lib/mysql-binlog; DEST=/backup/binlog; mkdir -p "$DEST"
mysql --defaults-file=/etc/mysql/backup.cnf -e "FLUSH BINARY LOGS;"
ATUAL=$(mysql --defaults-file=/etc/mysql/backup.cnf -Nse "SHOW MASTER STATUS" | awk '{print $1}')
for f in "$BINDIR"/mysql-bin.[0-9]*; do
  b=$(basename "$f"); [ "$b" = "$ATUAL" ] && continue
  [ -f "$DEST/$b.gpg" ] || gpg --batch --yes --encrypt --recipient dba@creche.example --output "$DEST/$b.gpg" "$f"
done
find "$DEST" -name 'mysql-bin.*.gpg' -mtime +30 -delete
logger -t backup_creche "INCREMENTAL ok"
