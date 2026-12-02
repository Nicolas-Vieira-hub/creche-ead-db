#!/usr/bin/env bash
# Exporta a estrutura atual do banco para arquivos .sql versionáveis (db/export/).
# Uso: ./scripts/export_schema.sh [usuario] [host]   (senha pedida no prompt)
set -euo pipefail
U=${1:-root}; H=${2:-127.0.0.1}; DB=creche_ead; OUT=db/export
mkdir -p "$OUT"/{tabelas,views,routines,triggers}
M="mysql -u$U -h$H -p -N -B $DB"
D="mysqldump -u$U -h$H -p --no-data --skip-comments --skip-add-drop-table"

# Tabelas (uma por arquivo, sem AUTO_INCREMENT corrente para diffs limpos)
for t in $($M -e "SELECT table_name FROM information_schema.tables WHERE table_schema='$DB' AND table_type='BASE TABLE'"); do
  $D --skip-triggers "$DB" "$t" | sed 's/ AUTO_INCREMENT=[0-9]*//' > "$OUT/tabelas/$t.sql"
done
# Views
for v in $($M -e "SELECT table_name FROM information_schema.views WHERE table_schema='$DB'"); do
  $M -e "SHOW CREATE VIEW \`$v\`\G" | sed -n 's/^.*Create View: //p' > "$OUT/views/$v.sql"
done
# Procedures e funções
$D --routines --no-create-info --skip-triggers "$DB" > "$OUT/routines/rotinas.sql"
# Triggers
$D --triggers --no-create-info "$DB" > "$OUT/triggers/triggers.sql"
echo "Exportado em $OUT. Agora: git add -A && git commit -m 'chore(db): export do esquema'"
