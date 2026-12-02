#!/usr/bin/env bash
# Restaura um backup FULL e, opcionalmente, reaplica binlogs até um instante (PITR).
# Uso: ./scripts/restore.sh /backup/full/arquivo.sql.gz.gpg ["2026-12-01 14:30:00"]
set -euo pipefail
ARQ=${1:?informe o arquivo de backup}; ATE=${2:-}
sha256sum -c "$ARQ.sha256"                       # 1. integridade
gpg --decrypt "$ARQ" | gunzip | mysql --defaults-file=/etc/mysql/dba.cnf   # 2. full
if [ -n "$ATE" ]; then                            # 3. PITR com os binlogs
  mkdir -p /tmp/binlogs
  for b in /backup/binlog/mysql-bin.*.gpg; do
    gpg --batch --decrypt --output "/tmp/binlogs/$(basename "${b%.gpg}")" "$b"
  done
  mysqlbinlog --stop-datetime="$ATE" /tmp/binlogs/mysql-bin.[0-9]* | mysql --defaults-file=/etc/mysql/dba.cnf
  rm -rf /tmp/binlogs
fi
echo "Concluído. Valide: contagem das tabelas, vw_ocupacao_turmas e login de teste."
