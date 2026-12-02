-- 04_usuarios_permissoes.sql - Roles, contas de serviço e permissões | versão 1.0.0
-- ATENÇÃO: as senhas abaixo são PLACEHOLDERS. Troque antes de executar e
-- NUNCA versione senhas reais (use cofre de segredos / variáveis de ambiente).
USE creche_ead;

-- ---------- Roles (perfis de acesso) ---------------------------------
CREATE ROLE IF NOT EXISTS 'r_dba', 'r_coordenacao', 'r_educador', 'r_responsavel', 'r_leitura', 'r_backup';

-- DBA: administra apenas o banco da plataforma
GRANT ALL PRIVILEGES ON creche_ead.* TO 'r_dba';

-- Coordenação: cadastros, matrículas, comunicados; sem DDL e sem DELETE
GRANT SELECT, INSERT, UPDATE ON creche_ead.usuario             TO 'r_coordenacao';
GRANT SELECT, INSERT, UPDATE ON creche_ead.responsavel         TO 'r_coordenacao';
GRANT SELECT, INSERT, UPDATE ON creche_ead.educador            TO 'r_coordenacao';
GRANT SELECT, INSERT, UPDATE ON creche_ead.crianca             TO 'r_coordenacao';
GRANT SELECT, INSERT, UPDATE ON creche_ead.crianca_responsavel TO 'r_coordenacao';
GRANT SELECT, INSERT, UPDATE ON creche_ead.faixa_etaria        TO 'r_coordenacao';
GRANT SELECT, INSERT, UPDATE ON creche_ead.turma               TO 'r_coordenacao';
GRANT SELECT, INSERT, UPDATE ON creche_ead.turma_educador      TO 'r_coordenacao';
GRANT SELECT, INSERT, UPDATE ON creche_ead.matricula           TO 'r_coordenacao';
GRANT SELECT, INSERT, UPDATE ON creche_ead.comunicado          TO 'r_coordenacao';
GRANT SELECT                 ON creche_ead.atividade           TO 'r_coordenacao';
GRANT SELECT                 ON creche_ead.entrega             TO 'r_coordenacao';
GRANT SELECT                 ON creche_ead.encontro            TO 'r_coordenacao';
GRANT SELECT                 ON creche_ead.frequencia          TO 'r_coordenacao';
GRANT SELECT                 ON creche_ead.vw_ocupacao_turmas  TO 'r_coordenacao';
GRANT EXECUTE ON PROCEDURE creche_ead.sp_matricular_crianca    TO 'r_coordenacao';
GRANT EXECUTE ON PROCEDURE creche_ead.sp_vincular_responsavel  TO 'r_coordenacao';
GRANT EXECUTE ON FUNCTION  creche_ead.fn_vagas_disponiveis     TO 'r_coordenacao';
GRANT EXECUTE ON FUNCTION  creche_ead.fn_calcula_idade_meses   TO 'r_coordenacao';

-- Educador: publica atividades, avalia, registra acompanhamento e frequência
GRANT SELECT ON creche_ead.crianca        TO 'r_educador';
GRANT SELECT ON creche_ead.matricula      TO 'r_educador';
GRANT SELECT ON creche_ead.turma          TO 'r_educador';
GRANT SELECT ON creche_ead.turma_educador TO 'r_educador';
GRANT SELECT ON creche_ead.faixa_etaria   TO 'r_educador';
GRANT SELECT, INSERT, UPDATE ON creche_ead.atividade      TO 'r_educador';
GRANT SELECT, INSERT, UPDATE ON creche_ead.material       TO 'r_educador';
GRANT SELECT                 ON creche_ead.entrega        TO 'r_educador';
GRANT SELECT, INSERT, UPDATE ON creche_ead.acompanhamento TO 'r_educador';
GRANT SELECT, INSERT, UPDATE ON creche_ead.encontro       TO 'r_educador';
GRANT SELECT, INSERT, UPDATE ON creche_ead.frequencia     TO 'r_educador';
GRANT SELECT, INSERT         ON creche_ead.comunicado     TO 'r_educador';
GRANT SELECT ON creche_ead.vw_entregas_pendentes          TO 'r_educador';
GRANT EXECUTE ON PROCEDURE creche_ead.sp_avaliar_entrega  TO 'r_educador';

-- Responsável: só pela view filtrada (RN08) e procedures de entrega/leitura
GRANT SELECT ON creche_ead.vw_responsavel_criancas  TO 'r_responsavel';
GRANT SELECT ON creche_ead.vw_entregas_pendentes    TO 'r_responsavel';
GRANT SELECT ON creche_ead.vw_comunicados_nao_lidos TO 'r_responsavel';
GRANT SELECT ON creche_ead.atividade                TO 'r_responsavel';
GRANT SELECT ON creche_ead.material                 TO 'r_responsavel';
GRANT SELECT ON creche_ead.encontro                 TO 'r_responsavel';
GRANT SELECT ON creche_ead.entrega                  TO 'r_responsavel';
GRANT SELECT ON creche_ead.comunicado               TO 'r_responsavel';
GRANT SELECT, INSERT ON creche_ead.leitura_comunicado TO 'r_responsavel';
GRANT EXECUTE ON PROCEDURE creche_ead.sp_registrar_entrega TO 'r_responsavel';
-- A aplicação SEMPRE filtra por id_responsavel logado; ver docs/infraestrutura.

-- Leitura (BI / relatórios): somente SELECT, sem dados pessoais diretos
GRANT SELECT ON creche_ead.vw_ocupacao_turmas TO 'r_leitura';

-- Backup: privilégios mínimos para mysqldump --single-transaction
GRANT SELECT, SHOW VIEW, TRIGGER, EVENT, LOCK TABLES ON creche_ead.* TO 'r_backup';
GRANT RELOAD, REPLICATION CLIENT, PROCESS ON *.* TO 'r_backup';

-- ---------- Contas (uma por finalidade; sem acesso por '%') ----------
-- Política de senha: 90 dias, histórico de 5, bloqueio após 5 falhas por 1 dia.
CREATE USER IF NOT EXISTS 'dba_creche'@'10.0.2.%'  IDENTIFIED BY 'TROCAR_Dba#2026!'
  PASSWORD EXPIRE INTERVAL 90 DAY PASSWORD HISTORY 5 PASSWORD REUSE INTERVAL 365 DAY
  FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1 REQUIRE SSL;
CREATE USER IF NOT EXISTS 'app_coord'@'10.0.1.%'   IDENTIFIED BY 'TROCAR_Coord#2026!'
  PASSWORD EXPIRE INTERVAL 90 DAY PASSWORD HISTORY 5 FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1 REQUIRE SSL;
CREATE USER IF NOT EXISTS 'app_educador'@'10.0.1.%' IDENTIFIED BY 'TROCAR_Educ#2026!'
  PASSWORD EXPIRE INTERVAL 90 DAY PASSWORD HISTORY 5 FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1 REQUIRE SSL;
CREATE USER IF NOT EXISTS 'app_resp'@'10.0.1.%'    IDENTIFIED BY 'TROCAR_Resp#2026!'
  PASSWORD EXPIRE INTERVAL 90 DAY PASSWORD HISTORY 5 FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1 REQUIRE SSL;
CREATE USER IF NOT EXISTS 'bi_leitura'@'10.0.2.%'  IDENTIFIED BY 'TROCAR_Leitura#2026!'
  PASSWORD EXPIRE INTERVAL 90 DAY PASSWORD HISTORY 5 FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1 REQUIRE SSL;
CREATE USER IF NOT EXISTS 'svc_backup'@'localhost' IDENTIFIED BY 'TROCAR_Backup#2026!'
  PASSWORD EXPIRE NEVER REQUIRE SSL;   -- conta de serviço: rotação manual trimestral (ver doc)

GRANT 'r_dba'         TO 'dba_creche'@'10.0.2.%';
GRANT 'r_coordenacao' TO 'app_coord'@'10.0.1.%';
GRANT 'r_educador'    TO 'app_educador'@'10.0.1.%';
GRANT 'r_responsavel' TO 'app_resp'@'10.0.1.%';
GRANT 'r_leitura'     TO 'bi_leitura'@'10.0.2.%';
GRANT 'r_backup'      TO 'svc_backup'@'localhost';

SET DEFAULT ROLE ALL TO 'dba_creche'@'10.0.2.%', 'app_coord'@'10.0.1.%', 'app_educador'@'10.0.1.%',
                        'app_resp'@'10.0.1.%', 'bi_leitura'@'10.0.2.%', 'svc_backup'@'localhost';

-- Conferência
-- SHOW GRANTS FOR 'app_resp'@'10.0.1.%' USING 'r_responsavel';
