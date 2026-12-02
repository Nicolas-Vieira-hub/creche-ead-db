#!/usr/bin/env bash
# Backup COMPLETO lógico (domingo 02:00). Consistente (InnoDB) sem bloquear escrita.
set -euo pipefail
DEST=/backup/full; DATA=$(date +%F_%H%M); ARQ="$DEST/creche_ead_full_$DATA.sql.gz.gpg"
mkdir -p "$DEST"
# Credenciais em ~/.my.cnf da conta svc_backup (chmod 600), nunca na linha de comando
mysqldump --defaults-file=/etc/mysql/backup.cnf --single-transaction --routines --triggers \
  --events --set-gtid-purged=ON --flush-logs --source-data=2 creche_ead \
  | gzip -9 | gpg --batch --yes --encrypt --recipient dba@creche.example --output "$ARQ"
sha256sum "$ARQ" > "$ARQ.sha256"
# Retenção: 12 semanas de fulls
find "$DEST" -name 'creche_ead_full_*' -mtime +84 -delete
logger -t backup_creche "FULL ok: $ARQ"
