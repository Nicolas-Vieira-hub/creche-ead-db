-- #####################################################################
--
--   PROJETO FINAL DE BANCO DE DADOS - PLATAFORMA EAD CRECHE (GRUPO A)
--   MODELO LOGICO
--   Testado no MySQL 8.0
--
-- #####################################################################
--
--   O QUE E ESTE ARQUIVO
--   --------------------
--   O modelo logico em SQL: as 17 tabelas com colunas, tipos de dados,
--   chaves primarias (PK), chaves estrangeiras (FK) e obrigatoriedade
--   (NULL / NOT NULL), mais a normalizacao (1FN, 2FN, 3FN) comentada
--   em cada tabela.
--
--   Ficam de FORA de proposito (sao detalhes do MODELO FISICO):
--   AUTO_INCREMENT, DEFAULT, CHECK, UNIQUE, indices e ALTER TABLE.
--
--   COMO USAR
--   ---------
--   Abra no MySQL Workbench e rode o arquivo inteiro (raio simples ou
--   Ctrl+Shift+Enter). Ele cria um banco SEPARADO, creche_ead_logico,
--   para nao apagar o banco de verdade (creche_ead).
--   Para ver o diagrama: Database > Reverse Engineer > creche_ead_logico.
--
--   RESUMO
--   ------
--   17 tabelas = 13 entidades do MER + 4 tabelas associativas (N:N)
--   92 colunas | 17 PKs (13 simples, 4 compostas) | 26 FKs
--
--   REGRAS DE MAPEAMENTO (MER -> LOGICO)
--   ------------------------------------
--   Entidade ............ vira tabela; o identificador vira PK (id_...)
--   Atributo ............ vira coluna; opcional no MER -> aceita NULL
--   Relacionamento 1:N .. a PK do lado 1 vai como FK para o lado N
--   1:N com (0,1) ....... a FK aceita NULL
--   Relacionamento N:N .. vira tabela associativa com PK composta
--                         pelas duas FKs + atributos do relacionamento
--   Especializacao ...... uma tabela por subtipo; a PK do subtipo
--                         tambem e FK para o supertipo (usuario)
--   Coordenacao nao tem tabela: e um usuario com perfil 'coordenacao'.
--
--   NORMALIZACAO
--   ------------
--   1FN: toda tabela tem PK, cada coluna guarda um so valor e nao ha
--        grupos repetidos (listas viraram tabelas associativas).
--   2FN: nas 4 tabelas de PK composta, as colunas nao-chave dependem
--        da PK inteira. Tabelas de PK simples ja atendem.
--   3FN: nenhuma coluna nao-chave depende de outra coluna nao-chave;
--        dados de outra entidade sao buscados pela FK, nao copiados.
--        Unica excecao, documentada: matricula.ano_letivo.
--
--   ESQUEMA RELACIONAL (PK entre [ ], FK com ->)
--   ------------------------------------------
--   usuario ([id_usuario], nome, cpf, email, telefone, senha_hash, perfil,
--       ativo, data_cadastro)
--   responsavel ([id_responsavel]->usuario, endereco, profissao)
--   educador ([id_educador]->usuario, formacao, data_admissao)
--   crianca ([id_crianca], nome, data_nascimento, sexo, alergias_restricoes,
--       observacoes)
--   crianca_responsavel ([id_crianca]->crianca,
--       [id_responsavel]->responsavel, parentesco, principal)
--   faixa_etaria ([id_faixa], nome, idade_min_meses, idade_max_meses)
--   turma ([id_turma], id_faixa->faixa_etaria, nome, ano_letivo, turno,
--       capacidade_maxima)
--   turma_educador ([id_turma]->turma, [id_educador]->educador)
--   matricula ([id_matricula], id_crianca->crianca, id_turma->turma,
--       ano_letivo, data_matricula, status)
--   atividade ([id_atividade], id_turma->turma, id_educador->educador,
--       titulo, descricao, campo_experiencia, data_publicacao, data_limite)
--   material ([id_material], id_atividade->atividade, tipo, titulo, url)
--   entrega ([id_entrega], id_atividade->atividade, id_crianca->crianca,
--       id_responsavel->responsavel, id_educador_avaliador->educador,
--       data_envio, texto, url_arquivo, status, parecer, data_avaliacao)
--   acompanhamento ([id_acompanhamento], id_crianca->crianca,
--       id_educador->educador, periodo, descricao, data_registro)
--   encontro ([id_encontro], id_turma->turma, data_hora, tema, link)
--   frequencia ([id_crianca]->crianca, [id_encontro]->encontro, presente)
--   comunicado ([id_comunicado], id_autor->usuario, id_turma->turma,
--       id_responsavel_destino->responsavel, titulo, mensagem, data_envio,
--       destino)
--   leitura_comunicado ([id_comunicado]->comunicado,
--       [id_responsavel]->responsavel, data_leitura)
--
-- #####################################################################

DROP DATABASE IF EXISTS creche_ead_logico;
CREATE DATABASE creche_ead_logico CHARACTER SET utf8mb4;
USE creche_ead_logico;


-- #####################################################################
-- PESSOAS, TURMAS E MATRICULAS
-- #####################################################################

-- ---------------------------------------------------------------------
-- USUARIO
--   Qualquer pessoa que acessa o sistema (generalização de responsável, educador e coordenação).
--   Origem no MER: Entidade Usuario (supertipo da especializacao).
--   Normalizacao: 1FN: um telefone, um e-mail e um CPF por usuario. 3FN: nome/CPF/e-mail ficam
--   so aqui; responsavel e educador nao repetem esses dados.
--   Chave(s) candidata(s), viram UNIQUE no fisico: (cpf); (email)
-- ---------------------------------------------------------------------
CREATE TABLE usuario (
    id_usuario     INT           NOT NULL,     -- PK Identificador
    nome           VARCHAR(100)  NOT NULL,     -- Nome completo
    cpf            CHAR(11)      NOT NULL,     -- CPF só com dígitos
    email          VARCHAR(120)  NOT NULL,     -- E-mail de login
    telefone       VARCHAR(15)   NULL,         -- Telefone de contato
    senha_hash     VARCHAR(255)  NOT NULL,     -- Hash bcrypt da senha
    perfil         VARCHAR(15)   NOT NULL,     -- responsavel, educador ou coordenacao
    ativo          TINYINT(1)    NOT NULL,     -- 1 = ativo, 0 = inativo (padrão 1)
    data_cadastro  DATETIME      NOT NULL,     -- Data do cadastro (padrão: agora)
    PRIMARY KEY (id_usuario)
);

-- ---------------------------------------------------------------------
-- RESPONSAVEL
--   Especialização de usuário: pai, mãe, avó ou tutor da criança.
--   Origem no MER: Especializacao de Usuario: PK tambem e FK para usuario.
--   Normalizacao: 1FN: endereco tratado como valor atomico (o sistema nao filtra por bairro/cidade).
-- ---------------------------------------------------------------------
CREATE TABLE responsavel (
    id_responsavel  INT           NOT NULL,     -- PK/FK Mesmo id do usuário
    endereco        VARCHAR(200)  NOT NULL,     -- Endereço completo
    profissao       VARCHAR(60)   NULL,         -- Profissão
    PRIMARY KEY (id_responsavel),
    FOREIGN KEY (id_responsavel) REFERENCES usuario (id_usuario)
);

-- ---------------------------------------------------------------------
-- EDUCADOR
--   Especialização de usuário: professora ou auxiliar da creche.
--   Origem no MER: Especializacao de Usuario: PK tambem e FK para usuario.
--   Normalizacao: Sem dependencias parciais nem transitivas.
-- ---------------------------------------------------------------------
CREATE TABLE educador (
    id_educador    INT           NOT NULL,     -- PK/FK Mesmo id do usuário
    formacao       VARCHAR(100)  NOT NULL,     -- Formação acadêmica
    data_admissao  DATE          NOT NULL,     -- Data de admissão
    PRIMARY KEY (id_educador),
    FOREIGN KEY (id_educador) REFERENCES usuario (id_usuario)
);

-- ---------------------------------------------------------------------
-- CRIANCA
--   Aluno da creche, de 0 a 5 anos.
--   Origem no MER: Entidade Crianca.
--   Normalizacao: 1FN: os responsaveis NAO ficam numa lista dentro da crianca; foram para
--   crianca_responsavel (uma linha por vinculo).
-- ---------------------------------------------------------------------
CREATE TABLE crianca (
    id_crianca           INT           NOT NULL,     -- PK Identificador
    nome                 VARCHAR(100)  NOT NULL,     -- Nome completo
    data_nascimento      DATE          NOT NULL,     -- Data de nascimento
    sexo                 CHAR(1)       NOT NULL,     -- F ou M
    alergias_restricoes  VARCHAR(255)  NULL,         -- Alergias e restrições (RN09)
    observacoes          VARCHAR(255)  NULL,         -- Observações gerais
    PRIMARY KEY (id_crianca)
);

-- ---------------------------------------------------------------------
-- CRIANCA_RESPONSAVEL
--   Associativa N:N entre criança e responsável (relacionamento "é responsável por").
--   Origem no MER: Relacionamento N:N "e responsavel por" (Responsavel x Crianca).
--   Os atributos do relacionamento (parentesco, principal) viram colunas.
--   Normalizacao: 2FN: PK composta. parentesco e principal dependem do PAR (crianca, responsavel),
--   nao de um so. Nomes de crianca/responsavel nao ficam aqui (seriam dependencia parcial).
-- ---------------------------------------------------------------------
CREATE TABLE crianca_responsavel (
    id_crianca      INT          NOT NULL,     -- PK/FK Criança
    id_responsavel  INT          NOT NULL,     -- PK/FK Responsável
    parentesco      VARCHAR(30)  NOT NULL,     -- Mãe, Pai, Avó...
    principal       TINYINT(1)   NOT NULL,     -- 1 = responsável principal
    PRIMARY KEY (id_crianca, id_responsavel),
    FOREIGN KEY (id_crianca) REFERENCES crianca (id_crianca),
    FOREIGN KEY (id_responsavel) REFERENCES responsavel (id_responsavel)
);

-- ---------------------------------------------------------------------
-- FAIXA_ETARIA
--   Agrupamento por idade: Berçário, Maternal I e II, Jardim I e II.
--   Origem no MER: Entidade Faixa etaria.
--   Normalizacao: 3FN: idades minima e maxima ficam so aqui, e nao repetidas em cada turma.
--   Chave(s) candidata(s), viram UNIQUE no fisico: (nome)
-- ---------------------------------------------------------------------
CREATE TABLE faixa_etaria (
    id_faixa         INT          NOT NULL,     -- PK Identificador
    nome             VARCHAR(30)  NOT NULL,     -- Nome da faixa
    idade_min_meses  INT          NOT NULL,     -- Idade mínima em meses
    idade_max_meses  INT          NOT NULL,     -- Idade máxima em meses
    PRIMARY KEY (id_faixa)
);

-- ---------------------------------------------------------------------
-- TURMA
--   Grupo de crianças de uma faixa etária num ano letivo.
--   Origem no MER: Entidade Turma. FK de "classifica" (Faixa etaria 1 : N Turma).
--   Normalizacao: 3FN: guarda so id_faixa. Nome e idades da faixa dependem de id_faixa, nao de id_turma.
--   Chave(s) candidata(s), viram UNIQUE no fisico: (nome, ano_letivo)
-- ---------------------------------------------------------------------
CREATE TABLE turma (
    id_turma           INT          NOT NULL,     -- PK Identificador
    id_faixa           INT          NOT NULL,     -- FK Faixa etária da turma
    nome               VARCHAR(50)  NOT NULL,     -- Nome (único por ano letivo)
    ano_letivo         INT          NOT NULL,     -- Ano letivo
    turno              VARCHAR(10)  NOT NULL,     -- manha, tarde ou integral
    capacidade_maxima  INT          NOT NULL,     -- Número máximo de crianças
    PRIMARY KEY (id_turma),
    FOREIGN KEY (id_faixa) REFERENCES faixa_etaria (id_faixa)
);

-- ---------------------------------------------------------------------
-- TURMA_EDUCADOR
--   Associativa N:N entre turma e educador (relacionamento "leciona em").
--   Origem no MER: Relacionamento N:N "leciona em" (Educador x Turma).
--   Normalizacao: 2FN: PK composta sem colunas nao-chave; atende automaticamente.
-- ---------------------------------------------------------------------
CREATE TABLE turma_educador (
    id_turma     INT  NOT NULL,     -- PK/FK Turma
    id_educador  INT  NOT NULL,     -- PK/FK Educadora
    PRIMARY KEY (id_turma, id_educador),
    FOREIGN KEY (id_turma) REFERENCES turma (id_turma),
    FOREIGN KEY (id_educador) REFERENCES educador (id_educador)
);

-- ---------------------------------------------------------------------
-- MATRICULA
--   Vínculo da criança com uma turma num ano letivo.
--   Origem no MER: Entidade Matricula. FKs de "possui" (Crianca 1:N) e "recebe" (Turma 1:N).
--   Normalizacao: 3FN com EXCECAO DOCUMENTADA: ano_letivo repete turma.ano_letivo
--   (id_matricula -> id_turma -> ano_letivo). Mantido de proposito para a RN13
--   (uma matricula ativa por ano) sem JOIN; a sp_matricular_crianca copia o ano da turma.
-- ---------------------------------------------------------------------
CREATE TABLE matricula (
    id_matricula    INT          NOT NULL,     -- PK Identificador
    id_crianca      INT          NOT NULL,     -- FK Criança matriculada
    id_turma        INT          NOT NULL,     -- FK Turma
    ano_letivo      INT          NOT NULL,     -- Ano letivo da matrícula
    data_matricula  DATE         NOT NULL,     -- Data da matrícula
    status          VARCHAR(10)  NOT NULL,     -- ativa, trancada, cancelada ou concluida
    PRIMARY KEY (id_matricula),
    FOREIGN KEY (id_crianca) REFERENCES crianca (id_crianca),
    FOREIGN KEY (id_turma) REFERENCES turma (id_turma)
);


-- #####################################################################
-- ATIVIDADES, ENTREGAS E ACOMPANHAMENTO
-- #####################################################################

-- ---------------------------------------------------------------------
-- ATIVIDADE
--   Proposta publicada pela educadora para a turma.
--   Origem no MER: Entidade Atividade. FKs de "tem" (Turma 1:N) e "publica" (Educador 1:N).
--   Normalizacao: 3FN: guarda id_turma e id_educador, e nao o nome da turma ou da educadora.
-- ---------------------------------------------------------------------
CREATE TABLE atividade (
    id_atividade       INT           NOT NULL,     -- PK Identificador
    id_turma           INT           NOT NULL,     -- FK Turma que recebe a atividade
    id_educador        INT           NOT NULL,     -- FK Educadora que publicou
    titulo             VARCHAR(100)  NOT NULL,     -- Título
    descricao          TEXT          NOT NULL,     -- Orientações para a família
    campo_experiencia  VARCHAR(80)   NOT NULL,     -- Campo de experiência da BNCC
    data_publicacao    DATE          NOT NULL,     -- Data de publicação
    data_limite        DATE          NOT NULL,     -- Prazo de entrega
    PRIMARY KEY (id_atividade),
    FOREIGN KEY (id_turma) REFERENCES turma (id_turma),
    FOREIGN KEY (id_educador) REFERENCES educador (id_educador)
);

-- ---------------------------------------------------------------------
-- MATERIAL
--   Vídeo, PDF, imagem ou áudio de apoio da atividade (guardado como link).
--   Origem no MER: Entidade Material. FK de "contem" (Atividade 1:N).
--   Normalizacao: 1FN: cada arquivo e uma linha (e nao colunas video1, pdf1...).
-- ---------------------------------------------------------------------
CREATE TABLE material (
    id_material   INT           NOT NULL,     -- PK Identificador
    id_atividade  INT           NOT NULL,     -- FK Atividade
    tipo          VARCHAR(10)   NOT NULL,     -- video, pdf, imagem ou audio
    titulo        VARCHAR(100)  NOT NULL,     -- Título do material
    url           VARCHAR(255)  NOT NULL,     -- Link do arquivo
    PRIMARY KEY (id_material),
    FOREIGN KEY (id_atividade) REFERENCES atividade (id_atividade)
);

-- ---------------------------------------------------------------------
-- ENTREGA
--   Atividade feita em casa e enviada pelo responsável.
--   Origem no MER: Entidade Entrega. FKs de "recebe" (Atividade), "e referente a" (Crianca),
--   "envia" (Responsavel) e "avalia" (Educador, cardinalidade 0,1 -> aceita NULL).
--   Normalizacao: 3FN: nao copia titulo nem data_limite da atividade; busca pela FK.
--   Chave(s) candidata(s), viram UNIQUE no fisico: (id_atividade, id_crianca)
-- ---------------------------------------------------------------------
CREATE TABLE entrega (
    id_entrega             INT           NOT NULL,     -- PK Identificador
    id_atividade           INT           NOT NULL,     -- FK Atividade entregue
    id_crianca             INT           NOT NULL,     -- FK Criança que fez a atividade
    id_responsavel         INT           NOT NULL,     -- FK Responsável que enviou
    id_educador_avaliador  INT           NULL,         -- FK Educadora que avaliou
    data_envio             DATETIME      NULL,         -- Data e hora do envio
    texto                  TEXT          NULL,         -- Comentário do responsável
    url_arquivo            VARCHAR(255)  NULL,         -- Link da foto, vídeo ou arquivo
    status                 VARCHAR(10)   NOT NULL,     -- enviada, atrasada ou avaliada
    parecer                TEXT          NULL,         -- Parecer descritivo (RN23)
    data_avaliacao         DATETIME      NULL,         -- Data e hora da avaliação
    PRIMARY KEY (id_entrega),
    FOREIGN KEY (id_atividade) REFERENCES atividade (id_atividade),
    FOREIGN KEY (id_crianca) REFERENCES crianca (id_crianca),
    FOREIGN KEY (id_responsavel) REFERENCES responsavel (id_responsavel),
    FOREIGN KEY (id_educador_avaliador) REFERENCES educador (id_educador)
);

-- ---------------------------------------------------------------------
-- ACOMPANHAMENTO
--   Registro do desenvolvimento da criança num período.
--   Origem no MER: Entidade Acompanhamento. FKs de "refere-se a" (Crianca) e "registra" (Educador).
--   Normalizacao: Sem dependencias parciais nem transitivas.
--   Chave(s) candidata(s), viram UNIQUE no fisico: (id_crianca, periodo, id_educador)
-- ---------------------------------------------------------------------
CREATE TABLE acompanhamento (
    id_acompanhamento  INT          NOT NULL,     -- PK Identificador
    id_crianca         INT          NOT NULL,     -- FK Criança acompanhada
    id_educador        INT          NOT NULL,     -- FK Educadora que registrou
    periodo            VARCHAR(20)  NOT NULL,     -- Período (ex.: 2026-S1)
    descricao          TEXT         NOT NULL,     -- Relato do desenvolvimento
    data_registro      DATE         NOT NULL,     -- Data do registro
    PRIMARY KEY (id_acompanhamento),
    FOREIGN KEY (id_crianca) REFERENCES crianca (id_crianca),
    FOREIGN KEY (id_educador) REFERENCES educador (id_educador)
);


-- #####################################################################
-- ENCONTROS E COMUNICADOS
-- #####################################################################

-- ---------------------------------------------------------------------
-- ENCONTRO
--   Aula ao vivo da turma.
--   Origem no MER: Entidade Encontro. FK de "agenda" (Turma 1:N).
--   Normalizacao: Sem dependencias parciais nem transitivas.
-- ---------------------------------------------------------------------
CREATE TABLE encontro (
    id_encontro  INT           NOT NULL,     -- PK Identificador
    id_turma     INT           NOT NULL,     -- FK Turma do encontro
    data_hora    DATETIME      NOT NULL,     -- Data e hora
    tema         VARCHAR(100)  NOT NULL,     -- Tema do encontro
    link         VARCHAR(255)  NOT NULL,     -- Link da sala virtual
    PRIMARY KEY (id_encontro),
    FOREIGN KEY (id_turma) REFERENCES turma (id_turma)
);

-- ---------------------------------------------------------------------
-- FREQUENCIA
--   Associativa N:N entre criança e encontro (presença).
--   Origem no MER: Relacionamento N:N "frequencia" (Crianca x Encontro), com o atributo presente.
--   Normalizacao: 2FN: presente depende do par (crianca, encontro). O tema do encontro NAO fica
--   aqui, porque dependeria so de id_encontro (dependencia parcial).
-- ---------------------------------------------------------------------
CREATE TABLE frequencia (
    id_crianca   INT         NOT NULL,     -- PK/FK Criança
    id_encontro  INT         NOT NULL,     -- PK/FK Encontro
    presente     TINYINT(1)  NOT NULL,     -- 1 = presente, 0 = ausente
    PRIMARY KEY (id_crianca, id_encontro),
    FOREIGN KEY (id_crianca) REFERENCES crianca (id_crianca),
    FOREIGN KEY (id_encontro) REFERENCES encontro (id_encontro)
);

-- ---------------------------------------------------------------------
-- COMUNICADO
--   Aviso da creche para todos, para uma turma ou para um responsável.
--   Origem no MER: Entidade Comunicado. FKs de "escreve" (Usuario), "e destinado a" (Turma, 0,1)
--   e "e destinatario de" (Responsavel, 0,1).
--   Normalizacao: 3FN: guarda id_autor, e nao o nome de quem escreveu.
-- ---------------------------------------------------------------------
CREATE TABLE comunicado (
    id_comunicado           INT           NOT NULL,     -- PK Identificador
    id_autor                INT           NOT NULL,     -- FK Usuário que escreveu
    id_turma                INT           NULL,         -- FK Turma de destino (destino = turma)
    id_responsavel_destino  INT           NULL,         -- FK Responsável de destino (destino = individual)
    titulo                  VARCHAR(100)  NOT NULL,     -- Título
    mensagem                TEXT          NOT NULL,     -- Texto do aviso
    data_envio              DATETIME      NOT NULL,     -- Data e hora do envio (padrão: agora)
    destino                 VARCHAR(10)   NOT NULL,     -- geral, turma ou individual
    PRIMARY KEY (id_comunicado),
    FOREIGN KEY (id_autor) REFERENCES usuario (id_usuario),
    FOREIGN KEY (id_turma) REFERENCES turma (id_turma),
    FOREIGN KEY (id_responsavel_destino) REFERENCES responsavel (id_responsavel)
);

-- ---------------------------------------------------------------------
-- LEITURA_COMUNICADO
--   Associativa N:N entre comunicado e responsável (quem leu e quando).
--   Origem no MER: Relacionamento N:N "le" (Responsavel x Comunicado), com a data da leitura.
--   Normalizacao: 2FN: data_leitura depende do par (comunicado, responsavel).
-- ---------------------------------------------------------------------
CREATE TABLE leitura_comunicado (
    id_comunicado   INT       NOT NULL,     -- PK/FK Comunicado
    id_responsavel  INT       NOT NULL,     -- PK/FK Responsável que leu
    data_leitura    DATETIME  NOT NULL,     -- Data e hora da leitura (padrão: agora)
    PRIMARY KEY (id_comunicado, id_responsavel),
    FOREIGN KEY (id_comunicado) REFERENCES comunicado (id_comunicado),
    FOREIGN KEY (id_responsavel) REFERENCES responsavel (id_responsavel)
);


-- #####################################################################
-- CONFERENCIA (nao altera nada)
-- Deve mostrar 17 tabelas e 26 chaves estrangeiras.
-- #####################################################################

SELECT table_name AS tabela,
       (SELECT COUNT(*) FROM information_schema.columns c
         WHERE c.table_schema = t.table_schema
           AND c.table_name = t.table_name) AS colunas
  FROM information_schema.tables t
 WHERE t.table_schema = 'creche_ead_logico'
 ORDER BY t.table_name;

SELECT table_name AS tabela, column_name AS coluna_fk,
       referenced_table_name AS referencia, referenced_column_name AS coluna_referenciada
  FROM information_schema.key_column_usage
 WHERE table_schema = 'creche_ead_logico'
   AND referenced_table_name IS NOT NULL
 ORDER BY table_name, column_name;

-- Fim do arquivo. O banco completo (com constraints, indices, dados e
-- objetos) e criado pelo Modelo Fisico e pelos demais arquivos do grupo.
