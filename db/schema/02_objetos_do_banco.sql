-- Grupo A | Objetos do banco | MySQL 8.0
-- Requer as tabelas creche_ead. Recria apenas os objetos programaveis.
USE creche_ead;


DROP FUNCTION  IF EXISTS fn_calcula_idade_meses;
DROP FUNCTION  IF EXISTS fn_vagas_disponiveis;
DROP PROCEDURE IF EXISTS sp_matricular_crianca;
DROP PROCEDURE IF EXISTS sp_vincular_responsavel;
DROP PROCEDURE IF EXISTS sp_registrar_entrega;
DROP PROCEDURE IF EXISTS sp_avaliar_entrega;
DROP TRIGGER   IF EXISTS trg_valida_capacidade_turma;
DROP TRIGGER   IF EXISTS trg_valida_capacidade_turma_upd;
DROP TRIGGER   IF EXISTS trg_valida_responsavel_principal;
DROP TRIGGER   IF EXISTS trg_valida_educador_atividade;
DROP TRIGGER   IF EXISTS trg_status_entrega;
DROP VIEW      IF EXISTS vw_ocupacao_turmas;
DROP VIEW      IF EXISTS vw_responsavel_criancas;
DROP VIEW      IF EXISTS vw_entregas_pendentes;
DROP VIEW      IF EXISTS vw_comunicados_nao_lidos;

DELIMITER $$

-- =====================================================================
-- FUNCOES
-- =====================================================================

-- Idade em meses completos numa data de referencia (RN11)
CREATE FUNCTION fn_calcula_idade_meses(
    p_data_nascimento DATE,
    p_data_referencia DATE
) RETURNS INT
DETERMINISTIC
BEGIN
    RETURN TIMESTAMPDIFF(MONTH, p_data_nascimento, p_data_referencia);
END$$

-- Vagas livres da turma = capacidade - matriculas ativas (RN12)
CREATE FUNCTION fn_vagas_disponiveis(p_id_turma INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_capacidade INT;
    DECLARE v_ocupadas   INT;

    SELECT capacidade_maxima INTO v_capacidade
      FROM turma WHERE id_turma = p_id_turma;

    SELECT COUNT(*) INTO v_ocupadas
      FROM matricula
     WHERE id_turma = p_id_turma AND status = 'ativa';

    RETURN GREATEST(v_capacidade - v_ocupadas, 0);
END$$

-- =====================================================================
-- STORED PROCEDURES
-- =====================================================================

-- Matricula com validacoes (RN05, RN11, RN13; RN12 pelo trigger)
CREATE PROCEDURE sp_matricular_crianca(
    IN  p_id_crianca   INT,
    IN  p_id_turma     INT,
    OUT p_id_matricula INT
)
BEGIN
    DECLARE v_ano        INT;
    DECLARE v_min        INT;
    DECLARE v_max        INT;
    DECLARE v_nascimento DATE;
    DECLARE v_idade      INT;

    -- RN05: precisa ter pelo menos um responsavel
    IF NOT EXISTS (SELECT 1 FROM crianca_responsavel
                    WHERE id_crianca = p_id_crianca) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A criança não tem responsável vinculado.';
    END IF;

    SELECT t.ano_letivo, f.idade_min_meses, f.idade_max_meses
      INTO v_ano, v_min, v_max
      FROM turma t
      JOIN faixa_etaria f ON f.id_faixa = t.id_faixa
     WHERE t.id_turma = p_id_turma;

    SELECT data_nascimento INTO v_nascimento
      FROM crianca WHERE id_crianca = p_id_crianca;

    -- RN11: idade na data de corte (31/03 do ano letivo)
    SET v_idade = fn_calcula_idade_meses(
        v_nascimento, STR_TO_DATE(CONCAT(v_ano, '-03-31'), '%Y-%m-%d'));

    IF v_idade < v_min OR v_idade > v_max THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Idade incompatível com a faixa etária da turma.';
    END IF;

    -- RN13: uma matricula ativa por ano letivo
    IF EXISTS (SELECT 1 FROM matricula
                WHERE id_crianca = p_id_crianca
                  AND ano_letivo = v_ano
                  AND status = 'ativa') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A criança já tem matrícula ativa neste ano.';
    END IF;

    INSERT INTO matricula (id_crianca, id_turma, ano_letivo, data_matricula, status)
    VALUES (p_id_crianca, p_id_turma, v_ano, CURDATE(), 'ativa');

    SET p_id_matricula = LAST_INSERT_ID();
END$$

-- Vincula responsavel e controla o responsavel principal (RN06, RN07)
CREATE PROCEDURE sp_vincular_responsavel(
    IN p_id_crianca     INT,
    IN p_id_responsavel INT,
    IN p_parentesco     VARCHAR(30),
    IN p_principal      TINYINT
)
BEGIN
    DECLARE v_principal TINYINT DEFAULT p_principal;

    -- desfaz tudo se der qualquer erro no meio
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- o primeiro responsavel da crianca vira principal
    IF NOT EXISTS (SELECT 1 FROM crianca_responsavel
                    WHERE id_crianca = p_id_crianca) THEN
        SET v_principal = 1;
    END IF;

    -- RN07: so um principal por crianca
    IF v_principal = 1 THEN
        UPDATE crianca_responsavel SET principal = 0
         WHERE id_crianca = p_id_crianca;
    END IF;

    INSERT INTO crianca_responsavel (id_crianca, id_responsavel, parentesco, principal)
    VALUES (p_id_crianca, p_id_responsavel, p_parentesco, v_principal)
    ON DUPLICATE KEY UPDATE parentesco = p_parentesco, principal = v_principal;

    COMMIT;
END$$

-- Registra a entrega de uma atividade (RN08, RN20; status pelo trigger)
CREATE PROCEDURE sp_registrar_entrega(
    IN  p_id_atividade   INT,
    IN  p_id_crianca     INT,
    IN  p_id_responsavel INT,
    IN  p_texto          TEXT,
    IN  p_url_arquivo    VARCHAR(255),
    OUT p_id_entrega     INT
)
BEGIN
    -- RN08: o responsavel precisa estar vinculado a crianca
    IF NOT EXISTS (SELECT 1 FROM crianca_responsavel
                    WHERE id_crianca = p_id_crianca
                      AND id_responsavel = p_id_responsavel) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Responsável não vinculado a esta criança.';
    END IF;

    -- a crianca precisa estar matriculada na turma da atividade
    IF NOT EXISTS (SELECT 1 FROM atividade a
                     JOIN matricula m ON m.id_turma = a.id_turma
                    WHERE a.id_atividade = p_id_atividade
                      AND m.id_crianca = p_id_crianca
                      AND m.status = 'ativa') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A criança não está matriculada na turma da atividade.';
    END IF;

    IF p_texto IS NULL AND p_url_arquivo IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Envie um texto ou um arquivo.';
    END IF;

    -- RN20: uma entrega por atividade e crianca
    IF EXISTS (SELECT 1 FROM entrega
                WHERE id_atividade = p_id_atividade
                  AND id_crianca = p_id_crianca) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Esta atividade já foi entregue para esta criança.';
    END IF;

    INSERT INTO entrega (id_atividade, id_crianca, id_responsavel, texto, url_arquivo)
    VALUES (p_id_atividade, p_id_crianca, p_id_responsavel, p_texto, p_url_arquivo);

    SET p_id_entrega = LAST_INSERT_ID();
END$$

-- Parecer descritivo da educadora (RN23)
CREATE PROCEDURE sp_avaliar_entrega(
    IN p_id_entrega  INT,
    IN p_id_educador INT,
    IN p_parecer     TEXT
)
BEGIN
    IF p_parecer IS NULL OR TRIM(p_parecer) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'O parecer é obrigatório.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM entrega e
                     JOIN atividade a       ON a.id_atividade = e.id_atividade
                     JOIN turma_educador te ON te.id_turma = a.id_turma
                    WHERE e.id_entrega = p_id_entrega
                      AND te.id_educador = p_id_educador) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Educador não pertence à turma desta atividade.';
    END IF;

    UPDATE entrega
       SET parecer = p_parecer,
           id_educador_avaliador = p_id_educador,
           data_avaliacao = NOW(),
           status = 'avaliada'
     WHERE id_entrega = p_id_entrega;
END$$

-- =====================================================================
-- TRIGGERS
-- =====================================================================

-- Bloqueia matricula ativa em turma cheia (RN12)
CREATE TRIGGER trg_valida_capacidade_turma
BEFORE INSERT ON matricula
FOR EACH ROW
BEGIN
    IF NEW.status = 'ativa' AND fn_vagas_disponiveis(NEW.id_turma) = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Turma sem vagas disponíveis.';
    END IF;
END$$

-- Mesmo controle ao reativar uma matricula trancada (RN12)
CREATE TRIGGER trg_valida_capacidade_turma_upd
BEFORE UPDATE ON matricula
FOR EACH ROW
BEGIN
    IF NEW.status = 'ativa' AND OLD.status <> 'ativa'
       AND fn_vagas_disponiveis(NEW.id_turma) = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Turma sem vagas disponíveis.';
    END IF;
END$$

-- Impede dois responsaveis principais para a mesma crianca (RN07)
CREATE TRIGGER trg_valida_responsavel_principal
BEFORE INSERT ON crianca_responsavel
FOR EACH ROW
BEGIN
    IF NEW.principal = 1 AND EXISTS (
        SELECT 1 FROM crianca_responsavel
         WHERE id_crianca = NEW.id_crianca
           AND id_responsavel <> NEW.id_responsavel
           AND principal = 1) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A criança já tem um responsável principal.';
    END IF;
END$$

-- So a educadora da turma publica atividade nela (RN19)
CREATE TRIGGER trg_valida_educador_atividade
BEFORE INSERT ON atividade
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM turma_educador
                    WHERE id_turma = NEW.id_turma
                      AND id_educador = NEW.id_educador) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A educadora não pertence a esta turma.';
    END IF;
END$$

-- Define a entrega como enviada ou atrasada (RN22)
CREATE TRIGGER trg_status_entrega
BEFORE INSERT ON entrega
FOR EACH ROW
BEGIN
    DECLARE v_limite DATE;

    IF NEW.data_envio IS NULL THEN
        SET NEW.data_envio = NOW();
    END IF;

    SELECT data_limite INTO v_limite
      FROM atividade WHERE id_atividade = NEW.id_atividade;

    SET NEW.status = IF(DATE(NEW.data_envio) > v_limite, 'atrasada', 'enviada');
END$$

DELIMITER ;

-- =====================================================================
-- VIEWS
-- =====================================================================

-- Vagas ocupadas e livres por turma (RN12)
CREATE VIEW vw_ocupacao_turmas AS
SELECT t.id_turma,
       t.nome AS turma,
       f.nome AS faixa_etaria,
       t.ano_letivo,
       t.turno,
       t.capacidade_maxima,
       COUNT(m.id_matricula) AS vagas_ocupadas,
       t.capacidade_maxima - COUNT(m.id_matricula) AS vagas_livres
  FROM turma t
  JOIN faixa_etaria f   ON f.id_faixa = t.id_faixa
  LEFT JOIN matricula m ON m.id_turma = t.id_turma AND m.status = 'ativa'
 GROUP BY t.id_turma, t.nome, f.nome, t.ano_letivo, t.turno, t.capacidade_maxima;

-- Criancas de cada responsavel, com a turma atual (RN08)
CREATE VIEW vw_responsavel_criancas AS
SELECT cr.id_responsavel,
       u.nome AS responsavel,
       c.id_crianca,
       c.nome AS crianca,
       c.data_nascimento,
       cr.parentesco,
       cr.principal,
       t.id_turma,
       t.nome AS turma
  FROM crianca_responsavel cr
  JOIN usuario u        ON u.id_usuario = cr.id_responsavel
  JOIN crianca c        ON c.id_crianca = cr.id_crianca
  LEFT JOIN matricula m ON m.id_crianca = c.id_crianca AND m.status = 'ativa'
  LEFT JOIN turma t     ON t.id_turma = m.id_turma;

-- Atividades que cada crianca ainda nao entregou (RN21)
CREATE VIEW vw_entregas_pendentes AS
SELECT a.id_atividade,
       a.titulo,
       a.data_limite,
       t.nome AS turma,
       c.id_crianca,
       c.nome AS crianca,
       CASE WHEN a.data_limite < CURDATE() THEN 'vencida'
            ELSE 'no prazo' END AS situacao
  FROM atividade a
  JOIN turma t     ON t.id_turma = a.id_turma
  JOIN matricula m ON m.id_turma = a.id_turma AND m.status = 'ativa'
  JOIN crianca c   ON c.id_crianca = m.id_crianca
  LEFT JOIN entrega e ON e.id_atividade = a.id_atividade
                     AND e.id_crianca = c.id_crianca
 WHERE e.id_entrega IS NULL;

-- Comunicados que cada responsavel ainda nao leu (RN26, RN27)
CREATE VIEW vw_comunicados_nao_lidos AS
SELECT DISTINCT cr.id_responsavel,
       co.id_comunicado,
       co.titulo,
       co.destino,
       co.data_envio
  FROM comunicado co
  JOIN crianca_responsavel cr ON (
           co.destino = 'geral'
        OR (co.destino = 'individual'
            AND co.id_responsavel_destino = cr.id_responsavel)
        OR (co.destino = 'turma' AND EXISTS (
               SELECT 1 FROM matricula m
                WHERE m.id_crianca = cr.id_crianca
                  AND m.id_turma = co.id_turma
                  AND m.status = 'ativa')))
  LEFT JOIN leitura_comunicado l ON l.id_comunicado = co.id_comunicado
                                AND l.id_responsavel = cr.id_responsavel
 WHERE l.id_comunicado IS NULL;



SHOW FUNCTION STATUS WHERE Db = 'creche_ead';
SHOW PROCEDURE STATUS WHERE Db = 'creche_ead';
SHOW TRIGGERS FROM creche_ead;
SHOW FULL TABLES FROM creche_ead WHERE Table_type = 'VIEW';
