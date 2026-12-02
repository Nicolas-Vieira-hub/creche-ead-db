-- #####################################################################
--
--   PROJETO FINAL DE BANCO DE DADOS - PLATAFORMA EAD CRECHE (GRUPO A)
--   MODELO FISICO
--   Testado no MySQL 8.0
--
-- #####################################################################
--
--   O QUE E ESTE ARQUIVO
--   --------------------
--   A traducao do Modelo Logico para o MySQL 8.0: o banco creche_ead
--   com as 17 tabelas e todas as constraints (PRIMARY KEY, FOREIGN KEY,
--   UNIQUE, CHECK, NOT NULL, DEFAULT, AUTO_INCREMENT), os indices e os
--   ajustes feitos com ALTER TABLE.
--
--   Este arquivo cria so a ESTRUTURA (banco vazio). Os dados de teste,
--   as funcoes/procedures/triggers/views e as consultas ficam nos
--   outros arquivos do grupo e sao rodados depois deste.
--
--   COMO USAR
--   ---------
--   1. Abra no MySQL Workbench (File > Open SQL Script).
--   2. Rode o arquivo inteiro: raio simples ou Ctrl+Shift+Enter.
--   3. No final aparecem 3 abas de conferencia (tabelas, constraints
--      e indices).
--   4. Schemas > botao direito > Refresh All: aparece o banco creche_ead.
--
--   ATENCAO: o comeco do arquivo APAGA e recria o banco creche_ead.
--
--   O QUE TEM EM CADA PARTE
--   -----------------------
--   PARTE 1 - Banco de dados (CREATE DATABASE)
--   PARTE 2 - Tabelas e constraints (CREATE TABLE)
--   PARTE 3 - Indices (CREATE INDEX)
--   PARTE 4 - Ajustes de estrutura (ALTER TABLE)
--   PARTE 5 - Conferencia (consultas no information_schema)
--
--   DECISOES DO MODELO FISICO
--   -------------------------
--   SGBD ......... MySQL 8.0, engine InnoDB (suporta FK e transacoes)
--   Charset ...... utf8mb4 (acentos e emojis nas mensagens)
--   PKs .......... INT AUTO_INCREMENT
--   CPF .......... CHAR(11) (texto para nao perder zero a esquerda)
--   Sim/nao ...... TINYINT(1) + CHECK (0, 1)
--   Listas fixas . VARCHAR + CHECK (em vez de ENUM: portavel e com nome)
--   Arquivos ..... VARCHAR(255) com a URL (o arquivo fica fora do banco)
--   FKs .......... sem ON DELETE: o InnoDB usa NO ACTION (= RESTRICT),
--                  que bloqueia apagar registro com historico (RN04)
--
--   PADRAO DE NOMES
--   ---------------
--   PK id_<tabela> | fk_ chave estrangeira | uq_ unico | ck_ check
--   idx_ indice
--
-- #####################################################################


-- #####################################################################
-- PARTE 1 - BANCO DE DADOS
-- #####################################################################

DROP DATABASE IF EXISTS creche_ead;
CREATE DATABASE creche_ead CHARACTER SET utf8mb4;
USE creche_ead;

-- #####################################################################
-- PARTE 2 - TABELAS E CONSTRAINTS
-- As tabelas sao criadas na ordem das dependencias: uma tabela so e
-- criada depois das tabelas que as FKs dela referenciam.
-- #####################################################################

-- ---------------------------------------------------------------------
-- USUARIO (generalizacao de responsavel, educador e coordenacao)
-- RN01, RN02, RN03, RN04
-- ---------------------------------------------------------------------
CREATE TABLE usuario (
    id_usuario     INT AUTO_INCREMENT PRIMARY KEY,
    nome           VARCHAR(100) NOT NULL,
    cpf            CHAR(11)     NOT NULL,
    email          VARCHAR(120) NOT NULL,
    telefone       VARCHAR(15),
    senha_hash     VARCHAR(255) NOT NULL,
    perfil         VARCHAR(15)  NOT NULL,
    ativo          TINYINT(1)   NOT NULL DEFAULT 1,
    data_cadastro  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_usuario_cpf   UNIQUE (cpf),
    CONSTRAINT uq_usuario_email UNIQUE (email),
    CONSTRAINT ck_usuario_perfil CHECK (perfil IN ('responsavel', 'educador', 'coordenacao')),
    CONSTRAINT ck_usuario_ativo  CHECK (ativo IN (0, 1))
);

-- Especializacao: RESPONSAVEL
CREATE TABLE responsavel (
    id_responsavel INT PRIMARY KEY,
    endereco       VARCHAR(200) NOT NULL,
    profissao      VARCHAR(60),
    CONSTRAINT fk_responsavel_usuario FOREIGN KEY (id_responsavel)
        REFERENCES usuario (id_usuario)
);

-- Especializacao: EDUCADOR
CREATE TABLE educador (
    id_educador    INT PRIMARY KEY,
    formacao       VARCHAR(100) NOT NULL,
    data_admissao  DATE         NOT NULL,
    CONSTRAINT fk_educador_usuario FOREIGN KEY (id_educador)
        REFERENCES usuario (id_usuario)
);

-- ---------------------------------------------------------------------
-- CRIANCA  (RN09)
-- ---------------------------------------------------------------------
CREATE TABLE crianca (
    id_crianca          INT AUTO_INCREMENT PRIMARY KEY,
    nome                VARCHAR(100) NOT NULL,
    data_nascimento     DATE         NOT NULL,
    sexo                CHAR(1)      NOT NULL,
    alergias_restricoes VARCHAR(255),
    observacoes         VARCHAR(255),
    CONSTRAINT ck_crianca_sexo CHECK (sexo IN ('F', 'M'))
);

-- Associativa N:N  RESPONSAVEL x CRIANCA  (RN05, RN06, RN07)
CREATE TABLE crianca_responsavel (
    id_crianca     INT         NOT NULL,
    id_responsavel INT         NOT NULL,
    parentesco     VARCHAR(30) NOT NULL,
    principal      TINYINT(1)  NOT NULL DEFAULT 0,
    PRIMARY KEY (id_crianca, id_responsavel),
    CONSTRAINT fk_cr_crianca     FOREIGN KEY (id_crianca)     REFERENCES crianca (id_crianca),
    CONSTRAINT fk_cr_responsavel FOREIGN KEY (id_responsavel) REFERENCES responsavel (id_responsavel),
    CONSTRAINT ck_cr_principal CHECK (principal IN (0, 1))
);

-- ---------------------------------------------------------------------
-- FAIXA ETARIA e TURMA  (RN10, RN15)
-- ---------------------------------------------------------------------
CREATE TABLE faixa_etaria (
    id_faixa         INT AUTO_INCREMENT PRIMARY KEY,
    nome             VARCHAR(30) NOT NULL,
    idade_min_meses  INT         NOT NULL,
    idade_max_meses  INT         NOT NULL,
    CONSTRAINT uq_faixa_nome UNIQUE (nome),
    CONSTRAINT ck_faixa_idades CHECK (idade_min_meses >= 0 AND idade_max_meses >= idade_min_meses)
);

CREATE TABLE turma (
    id_turma          INT AUTO_INCREMENT PRIMARY KEY,
    id_faixa          INT         NOT NULL,
    nome              VARCHAR(50) NOT NULL,
    ano_letivo        INT         NOT NULL,
    turno             VARCHAR(10) NOT NULL,
    capacidade_maxima INT         NOT NULL,
    CONSTRAINT fk_turma_faixa FOREIGN KEY (id_faixa) REFERENCES faixa_etaria (id_faixa),
    CONSTRAINT uq_turma_nome_ano UNIQUE (nome, ano_letivo),
    CONSTRAINT ck_turma_turno CHECK (turno IN ('manha', 'tarde', 'integral')),
    CONSTRAINT ck_turma_capacidade CHECK (capacidade_maxima > 0)
);

-- Associativa N:N  EDUCADOR x TURMA  (RN15, RN19)
CREATE TABLE turma_educador (
    id_turma    INT NOT NULL,
    id_educador INT NOT NULL,
    PRIMARY KEY (id_turma, id_educador),
    CONSTRAINT fk_te_turma    FOREIGN KEY (id_turma)    REFERENCES turma (id_turma),
    CONSTRAINT fk_te_educador FOREIGN KEY (id_educador) REFERENCES educador (id_educador)
);

-- ---------------------------------------------------------------------
-- MATRICULA  (RN11, RN12, RN13, RN14)
-- ---------------------------------------------------------------------
CREATE TABLE matricula (
    id_matricula   INT AUTO_INCREMENT PRIMARY KEY,
    id_crianca     INT         NOT NULL,
    id_turma       INT         NOT NULL,
    ano_letivo     INT         NOT NULL,
    data_matricula DATE        NOT NULL,
    status         VARCHAR(10) NOT NULL DEFAULT 'ativa',
    CONSTRAINT fk_matricula_crianca FOREIGN KEY (id_crianca) REFERENCES crianca (id_crianca),
    CONSTRAINT fk_matricula_turma   FOREIGN KEY (id_turma)   REFERENCES turma (id_turma),
    CONSTRAINT ck_matricula_status CHECK (status IN ('ativa', 'trancada', 'cancelada', 'concluida'))
);

-- ---------------------------------------------------------------------
-- ATIVIDADE e MATERIAL  (RN16, RN17, RN18, RN19)
-- ---------------------------------------------------------------------
CREATE TABLE atividade (
    id_atividade      INT AUTO_INCREMENT PRIMARY KEY,
    id_turma          INT          NOT NULL,
    id_educador       INT          NOT NULL,
    titulo            VARCHAR(100) NOT NULL,
    descricao         TEXT         NOT NULL,
    campo_experiencia VARCHAR(80)  NOT NULL,
    data_publicacao   DATE         NOT NULL,
    data_limite       DATE         NOT NULL,
    CONSTRAINT fk_atividade_turma    FOREIGN KEY (id_turma)    REFERENCES turma (id_turma),
    CONSTRAINT fk_atividade_educador FOREIGN KEY (id_educador) REFERENCES educador (id_educador),
    CONSTRAINT ck_atividade_campo CHECK (campo_experiencia IN (
        'O eu, o outro e o nos',
        'Corpo, gestos e movimentos',
        'Tracos, sons, cores e formas',
        'Escuta, fala, pensamento e imaginacao',
        'Espacos, tempos, quantidades, relacoes e transformacoes')),
    CONSTRAINT ck_atividade_datas CHECK (data_limite >= data_publicacao)
);

CREATE TABLE material (
    id_material  INT AUTO_INCREMENT PRIMARY KEY,
    id_atividade INT          NOT NULL,
    tipo         VARCHAR(10)  NOT NULL,
    titulo       VARCHAR(100) NOT NULL,
    url          VARCHAR(255) NOT NULL,
    CONSTRAINT fk_material_atividade FOREIGN KEY (id_atividade) REFERENCES atividade (id_atividade),
    CONSTRAINT ck_material_tipo CHECK (tipo IN ('video', 'pdf', 'imagem', 'audio'))
);

-- ---------------------------------------------------------------------
-- ENTREGA  (RN20, RN21, RN22, RN23)
-- ---------------------------------------------------------------------
CREATE TABLE entrega (
    id_entrega            INT AUTO_INCREMENT PRIMARY KEY,
    id_atividade          INT          NOT NULL,
    id_crianca            INT          NOT NULL,
    id_responsavel        INT          NOT NULL,
    id_educador_avaliador INT,
    data_envio            DATETIME,
    texto                 TEXT,
    url_arquivo           VARCHAR(255),
    status                VARCHAR(10)  NOT NULL DEFAULT 'enviada',
    parecer               TEXT,
    data_avaliacao        DATETIME,
    CONSTRAINT fk_entrega_atividade   FOREIGN KEY (id_atividade)          REFERENCES atividade (id_atividade),
    CONSTRAINT fk_entrega_crianca     FOREIGN KEY (id_crianca)            REFERENCES crianca (id_crianca),
    CONSTRAINT fk_entrega_responsavel FOREIGN KEY (id_responsavel)        REFERENCES responsavel (id_responsavel),
    CONSTRAINT fk_entrega_avaliador   FOREIGN KEY (id_educador_avaliador) REFERENCES educador (id_educador),
    CONSTRAINT uq_entrega_atividade_crianca UNIQUE (id_atividade, id_crianca),
    CONSTRAINT ck_entrega_status CHECK (status IN ('enviada', 'atrasada', 'avaliada'))
);

-- ---------------------------------------------------------------------
-- ACOMPANHAMENTO  (RN24)
-- ---------------------------------------------------------------------
CREATE TABLE acompanhamento (
    id_acompanhamento INT AUTO_INCREMENT PRIMARY KEY,
    id_crianca        INT         NOT NULL,
    id_educador       INT         NOT NULL,
    periodo           VARCHAR(20) NOT NULL,
    descricao         TEXT        NOT NULL,
    data_registro     DATE        NOT NULL,
    CONSTRAINT fk_acomp_crianca  FOREIGN KEY (id_crianca)  REFERENCES crianca (id_crianca),
    CONSTRAINT fk_acomp_educador FOREIGN KEY (id_educador) REFERENCES educador (id_educador),
    CONSTRAINT uq_acomp_crianca_periodo UNIQUE (id_crianca, periodo, id_educador)
);

-- ---------------------------------------------------------------------
-- ENCONTRO (aula ao vivo) e FREQUENCIA  (RN25)
-- ---------------------------------------------------------------------
CREATE TABLE encontro (
    id_encontro INT AUTO_INCREMENT PRIMARY KEY,
    id_turma    INT          NOT NULL,
    data_hora   DATETIME     NOT NULL,
    tema        VARCHAR(100) NOT NULL,
    link        VARCHAR(255) NOT NULL,
    CONSTRAINT fk_encontro_turma FOREIGN KEY (id_turma) REFERENCES turma (id_turma)
);

CREATE TABLE frequencia (
    id_crianca  INT        NOT NULL,
    id_encontro INT        NOT NULL,
    presente    TINYINT(1) NOT NULL,
    PRIMARY KEY (id_crianca, id_encontro),
    CONSTRAINT fk_freq_crianca  FOREIGN KEY (id_crianca)  REFERENCES crianca (id_crianca),
    CONSTRAINT fk_freq_encontro FOREIGN KEY (id_encontro) REFERENCES encontro (id_encontro),
    CONSTRAINT ck_freq_presente CHECK (presente IN (0, 1))
);

-- ---------------------------------------------------------------------
-- COMUNICADO e LEITURA  (RN26, RN27)
-- ---------------------------------------------------------------------
CREATE TABLE comunicado (
    id_comunicado          INT AUTO_INCREMENT PRIMARY KEY,
    id_autor               INT          NOT NULL,
    id_turma               INT,
    id_responsavel_destino INT,
    titulo                 VARCHAR(100) NOT NULL,
    mensagem               TEXT         NOT NULL,
    data_envio             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    destino                VARCHAR(10)  NOT NULL,
    CONSTRAINT fk_comunicado_autor       FOREIGN KEY (id_autor)               REFERENCES usuario (id_usuario),
    CONSTRAINT fk_comunicado_turma       FOREIGN KEY (id_turma)               REFERENCES turma (id_turma),
    CONSTRAINT fk_comunicado_responsavel FOREIGN KEY (id_responsavel_destino) REFERENCES responsavel (id_responsavel),
    CONSTRAINT ck_comunicado_destino CHECK (destino IN ('geral', 'turma', 'individual')),
    CONSTRAINT ck_comunicado_turma CHECK (destino <> 'turma' OR id_turma IS NOT NULL),
    CONSTRAINT ck_comunicado_individual CHECK (destino <> 'individual' OR id_responsavel_destino IS NOT NULL)
);

CREATE TABLE leitura_comunicado (
    id_comunicado  INT      NOT NULL,
    id_responsavel INT      NOT NULL,
    data_leitura   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_comunicado, id_responsavel),
    CONSTRAINT fk_leitura_comunicado  FOREIGN KEY (id_comunicado)  REFERENCES comunicado (id_comunicado),
    CONSTRAINT fk_leitura_responsavel FOREIGN KEY (id_responsavel) REFERENCES responsavel (id_responsavel)
);

-- #####################################################################
-- PARTE 3 - INDICES
-- O MySQL ja cria sozinho os indices das PKs, dos UNIQUE e das FKs.
-- Estes quatro foram criados pelo grupo para as consultas mais usadas.
-- #####################################################################

-- Contar matriculas ativas por turma (RN12: vagas e capacidade)
CREATE INDEX idx_matricula_turma_status ON matricula (id_turma, status);
-- Verificar matricula ativa da crianca no ano (RN13)
CREATE INDEX idx_matricula_crianca_ano  ON matricula (id_crianca, ano_letivo);
-- Listar as atividades da turma
CREATE INDEX idx_atividade_turma        ON atividade (id_turma);
-- Listar as entregas de uma crianca
CREATE INDEX idx_entrega_crianca        ON entrega (id_crianca);

-- #####################################################################
-- PARTE 4 - AJUSTES DE ESTRUTURA (ALTER TABLE)
-- CREATE TABLE cria a tabela; ALTER TABLE muda uma tabela que ja existe
-- (e que pode ja ter dados) sem apagar nada. E assim que o banco evolui
-- depois de entrar em uso. Estes ajustes reforcam no banco regras que
-- antes dependiam so da aplicacao ou das procedures.
-- #####################################################################

-- ---------------------------------------------------------------------
-- 1. CPF so com 11 digitos numericos (reforca RN02)
--    A aplicacao valida os digitos verificadores; o banco garante o
--    formato, mesmo para quem grava fora da aplicacao.
-- ---------------------------------------------------------------------
ALTER TABLE usuario
    ADD CONSTRAINT ck_usuario_cpf_formato CHECK (cpf REGEXP '^[0-9]{11}$');

-- ---------------------------------------------------------------------
-- 2. Ano letivo dentro de um intervalo valido (turma e matricula)
-- ---------------------------------------------------------------------
ALTER TABLE turma
    ADD CONSTRAINT ck_turma_ano_letivo CHECK (ano_letivo BETWEEN 2000 AND 2100);

ALTER TABLE matricula
    ADD CONSTRAINT ck_matricula_ano_letivo CHECK (ano_letivo BETWEEN 2000 AND 2100);

-- ---------------------------------------------------------------------
-- 3. Entrega precisa ter texto ou arquivo (reforca sp_registrar_entrega)
-- ---------------------------------------------------------------------
ALTER TABLE entrega
    ADD CONSTRAINT ck_entrega_conteudo
        CHECK (texto IS NOT NULL OR url_arquivo IS NOT NULL);

-- ---------------------------------------------------------------------
-- 4. Entrega avaliada precisa ter parecer, avaliador e data (RN23)
-- ---------------------------------------------------------------------
ALTER TABLE entrega
    ADD CONSTRAINT ck_entrega_avaliada CHECK (
        status <> 'avaliada'
        OR (parecer IS NOT NULL
            AND id_educador_avaliador IS NOT NULL
            AND data_avaliacao IS NOT NULL));

-- ---------------------------------------------------------------------
-- 5. Indice para a lista de comunicados (mais novos primeiro)
--    Usado pela tela de avisos e pela vw_comunicados_nao_lidos.
-- ---------------------------------------------------------------------
ALTER TABLE comunicado
    ADD INDEX idx_comunicado_destino_data (destino, data_envio);

-- ---------------------------------------------------------------------
-- 6. Comentarios nas tabelas (aparecem no Workbench e no dicionario)
-- ---------------------------------------------------------------------
ALTER TABLE usuario        COMMENT = 'Pessoas que acessam o sistema (responsavel, educador, coordenacao)';
ALTER TABLE crianca        COMMENT = 'Criancas atendidas pela creche (0 a 5 anos)';
ALTER TABLE matricula      COMMENT = 'Vinculo da crianca com uma turma num ano letivo';
ALTER TABLE entrega        COMMENT = 'Atividade feita em casa e enviada pelo responsavel';

-- #####################################################################
-- PARTE 5 - CONFERENCIA (nao altera nada)
-- Esperado: 17 tabelas; 17 PRIMARY KEY, 26 FOREIGN KEY, 6 UNIQUE e
-- 21 CHECK; 42 indices.
-- #####################################################################

SELECT table_name AS tabela, table_comment AS comentario
  FROM information_schema.tables
 WHERE table_schema = 'creche_ead' AND table_type = 'BASE TABLE'
 ORDER BY table_name;

SELECT constraint_type AS tipo, COUNT(*) AS quantidade
  FROM information_schema.table_constraints
 WHERE table_schema = 'creche_ead'
 GROUP BY constraint_type
 ORDER BY constraint_type;

SELECT table_name AS tabela, index_name AS indice,
       GROUP_CONCAT(column_name ORDER BY seq_in_index) AS colunas,
       IF(non_unique = 0, 'sim', 'nao') AS unico
  FROM information_schema.statistics
 WHERE table_schema = 'creche_ead'
 GROUP BY table_name, index_name, non_unique
 ORDER BY table_name, index_name;

-- Fim do arquivo.
