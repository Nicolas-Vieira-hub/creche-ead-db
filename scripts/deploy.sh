#!/usr/bin/env bash
# Cria o banco do zero. ATENÇÃO: o Modelo Físico APAGA e recria o banco creche_ead.
# Uso: ./scripts/deploy.sh [usuario] [host]
set -euo pipefail
U=${1:-root}; H=${2:-127.0.0.1}
read -r -p "Isto APAGA o banco creche_ead existente. Continuar? (s/N) " R
[ "$R" = "s" ] || { echo "Cancelado."; exit 1; }
for f in db/schema/01_modelo_fisico.sql db/schema/02_objetos_do_banco.sql db/seeds/03_faixas_etarias.sql; do
  echo ">> $f"; mysql -u"$U" -h"$H" -p < "$f"
done
echo "Ok. Depois, troque as senhas e rode db/security/04_usuarios_permissoes.sql"
echo "Conferência: mysql -u$U -p < db/demo/consultas_demonstracao.sql"
