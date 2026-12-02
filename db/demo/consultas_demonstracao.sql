-- Consultas de demonstração sem alteração de dados
USE creche_ead;
SELECT fn_calcula_idade_meses('2024-05-10','2026-03-31') AS idade_meses;
SELECT id_turma, nome, fn_vagas_disponiveis(id_turma) AS vagas FROM turma;
SELECT * FROM vw_ocupacao_turmas;
SELECT * FROM vw_responsavel_criancas;
SELECT * FROM vw_entregas_pendentes;
SELECT * FROM vw_comunicados_nao_lidos;
-- Inspeção das procedures e triggers, sem executar operações de escrita.
SHOW CREATE PROCEDURE sp_matricular_crianca;
SHOW CREATE PROCEDURE sp_vincular_responsavel;
SHOW CREATE PROCEDURE sp_registrar_entrega;
SHOW CREATE PROCEDURE sp_avaliar_entrega;
SHOW CREATE TRIGGER trg_valida_capacidade_turma;
SHOW CREATE TRIGGER trg_valida_capacidade_turma_upd;
SHOW CREATE TRIGGER trg_valida_responsavel_principal;
SHOW CREATE TRIGGER trg_valida_educador_atividade;
SHOW CREATE TRIGGER trg_status_entrega;
