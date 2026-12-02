# Plataforma EAD Creche – Banco de Dados (Grupo A)

Banco de dados MySQL 8.0 da plataforma EAD de ensino infantil.
Grupo A: Willian Breves, Pedro Henrique, Daniel e Nicolas Vieira.

## Estrutura do repositório
```
db/schema/        01_modelo_fisico (17 tabelas)  e  02_objetos_do_banco (funções, procedures, triggers, views)
db/seeds/         03_faixas_etarias (dados de referência)
db/security/      04_usuarios_permissoes (roles e contas)
db/modelo_logico/ modelo_logico.sql (banco separado creche_ead_logico, só para consulta)
db/dicionario/    dicionario_de_dados.sql (consultas que geram o dicionário)
db/demo/          consultas_demonstracao.sql (consultas de conferência, sem alterar dados)
db/export/        estrutura exportada do banco (gerada por scripts/export_schema.sh)
scripts/          deploy, export_schema, backup_full/incremental/diferencial, restore
config/           my.cnf.exemplo
docs/             Versionamento_da_Estrutura e Infraestrutura_e_Operacoes_DBA (documentação) + diagrama
```

## Quem fez o quê
- Willian: Regras de Negócio e Modelo Conceitual
- Daniel: Modelo Lógico e Modelo Físico
- Pedro: Dicionário de Dados e Objetos do Banco
- Nicolas: Versionamento e Infraestrutura e Operação (DBA)

## Como criar o banco
```bash
./scripts/deploy.sh root 127.0.0.1   # roda 01, 02 e 03 (apaga e recria creche_ead)
mysql -uroot -p < db/security/04_usuarios_permissoes.sql   # após trocar as senhas
mysql -uroot -p < db/demo/consultas_demonstracao.sql       # conferência
```
No MySQL Workbench: File > Open SQL Script e execute db/schema/01, db/schema/02, db/seeds/03 e db/security/04, nesta ordem.

## Como versionar a estrutura
1. Altere o banco (ou o script em `db/schema`).
2. `./scripts/export_schema.sh` regenera `db/export/` (tabelas, views, rotinas, triggers).
3. `git add -A && git commit -m "feat(db): descrição"`; `git push`.

Fluxo: `main` (estável/entregue) ← `develop` ← `feature/<nome>`. Mensagens: `feat`, `fix`, `docs`, `chore`.
Versões marcadas com tag: `git tag -a v1.0.0 -m "Entrega final"`.

## Link do repositório
https://github.com/Nicolas-Vieira-hub/creche-ead-db   
