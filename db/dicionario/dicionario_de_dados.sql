-- Grupo A | Dicionário de dados | MySQL 8.0
-- Somente consultas: não altera tabelas nem dados.
USE creche_ead;

-- 1. Campos, tipos, nulabilidade, padrões, chaves e significado.
WITH descricoes (tabela, campo, descricao) AS (
SELECT 'usuario', 'id_usuario', 'Identificador de usuario'
UNION ALL
SELECT 'usuario', 'nome', 'Nome de identificação'
UNION ALL
SELECT 'usuario', 'cpf', 'CPF com 11 dígitos'
UNION ALL
SELECT 'usuario', 'email', 'Endereço de e-mail'
UNION ALL
SELECT 'usuario', 'telefone', 'Telefone de contato'
UNION ALL
SELECT 'usuario', 'senha_hash', 'Hash da senha, não a senha em texto puro'
UNION ALL
SELECT 'usuario', 'perfil', 'Perfil de acesso do usuário'
UNION ALL
SELECT 'usuario', 'ativo', 'Indicador de usuário ativo (1) ou inativo (0)'
UNION ALL
SELECT 'usuario', 'data_cadastro', 'Data e hora do cadastro'
UNION ALL
SELECT 'responsavel', 'id_responsavel', 'Identificador de responsavel'
UNION ALL
SELECT 'responsavel', 'endereco', 'Endereço do responsável'
UNION ALL
SELECT 'responsavel', 'profissao', 'Profissão do responsável'
UNION ALL
SELECT 'educador', 'id_educador', 'Identificador de educador'
UNION ALL
SELECT 'educador', 'formacao', 'Formação profissional do educador'
UNION ALL
SELECT 'educador', 'data_admissao', 'Data de admissão do educador'
UNION ALL
SELECT 'crianca', 'id_crianca', 'Identificador de crianca'
UNION ALL
SELECT 'crianca', 'nome', 'Nome de identificação'
UNION ALL
SELECT 'crianca', 'data_nascimento', 'Data de nascimento da criança'
UNION ALL
SELECT 'crianca', 'sexo', 'Sexo cadastrado (F ou M)'
UNION ALL
SELECT 'crianca', 'alergias_restricoes', 'Alergias e restrições da criança'
UNION ALL
SELECT 'crianca', 'observacoes', 'Observações sobre a criança'
UNION ALL
SELECT 'crianca_responsavel', 'id_crianca', 'Identificador de crianca'
UNION ALL
SELECT 'crianca_responsavel', 'id_responsavel', 'Identificador de responsavel'
UNION ALL
SELECT 'crianca_responsavel', 'parentesco', 'Parentesco do responsável com a criança'
UNION ALL
SELECT 'crianca_responsavel', 'principal', 'Indicador de responsável principal (1 ou 0)'
UNION ALL
SELECT 'faixa_etaria', 'id_faixa', 'Identificador de faixa'
UNION ALL
SELECT 'faixa_etaria', 'nome', 'Nome de identificação'
UNION ALL
SELECT 'faixa_etaria', 'idade_min_meses', 'Idade mínima em meses'
UNION ALL
SELECT 'faixa_etaria', 'idade_max_meses', 'Idade máxima em meses'
UNION ALL
SELECT 'turma', 'id_turma', 'Identificador de turma'
UNION ALL
SELECT 'turma', 'id_faixa', 'Identificador de faixa'
UNION ALL
SELECT 'turma', 'nome', 'Nome de identificação'
UNION ALL
SELECT 'turma', 'ano_letivo', 'Ano letivo de referência'
UNION ALL
SELECT 'turma', 'turno', 'Turno da turma'
UNION ALL
SELECT 'turma', 'capacidade_maxima', 'Número máximo de matrículas ativas'
UNION ALL
SELECT 'turma_educador', 'id_turma', 'Identificador de turma'
UNION ALL
SELECT 'turma_educador', 'id_educador', 'Identificador de educador'
UNION ALL
SELECT 'matricula', 'id_matricula', 'Identificador de matricula'
UNION ALL
SELECT 'matricula', 'id_crianca', 'Identificador de crianca'
UNION ALL
SELECT 'matricula', 'id_turma', 'Identificador de turma'
UNION ALL
SELECT 'matricula', 'ano_letivo', 'Ano letivo de referência'
UNION ALL
SELECT 'matricula', 'data_matricula', 'Data da matrícula'
UNION ALL
SELECT 'matricula', 'status', 'Situação do registro'
UNION ALL
SELECT 'atividade', 'id_atividade', 'Identificador de atividade'
UNION ALL
SELECT 'atividade', 'id_turma', 'Identificador de turma'
UNION ALL
SELECT 'atividade', 'id_educador', 'Identificador de educador'
UNION ALL
SELECT 'atividade', 'titulo', 'Título do conteúdo'
UNION ALL
SELECT 'atividade', 'descricao', 'Descrição do registro'
UNION ALL
SELECT 'atividade', 'campo_experiencia', 'Campo de experiência da BNCC'
UNION ALL
SELECT 'atividade', 'data_publicacao', 'Data de publicação da atividade'
UNION ALL
SELECT 'atividade', 'data_limite', 'Prazo final da atividade'
UNION ALL
SELECT 'material', 'id_material', 'Identificador de material'
UNION ALL
SELECT 'material', 'id_atividade', 'Identificador de atividade'
UNION ALL
SELECT 'material', 'tipo', 'Tipo de material de apoio'
UNION ALL
SELECT 'material', 'titulo', 'Título do conteúdo'
UNION ALL
SELECT 'material', 'url', 'Link externo do material'
UNION ALL
SELECT 'entrega', 'id_entrega', 'Identificador de entrega'
UNION ALL
SELECT 'entrega', 'id_atividade', 'Identificador de atividade'
UNION ALL
SELECT 'entrega', 'id_crianca', 'Identificador de crianca'
UNION ALL
SELECT 'entrega', 'id_responsavel', 'Identificador de responsavel'
UNION ALL
SELECT 'entrega', 'id_educador_avaliador', 'Identificador de educador avaliador'
UNION ALL
SELECT 'entrega', 'data_envio', 'Data e hora do envio'
UNION ALL
SELECT 'entrega', 'texto', 'Comentário do responsável'
UNION ALL
SELECT 'entrega', 'url_arquivo', 'Link do arquivo da entrega'
UNION ALL
SELECT 'entrega', 'status', 'Situação do registro'
UNION ALL
SELECT 'entrega', 'parecer', 'Parecer descritivo do educador'
UNION ALL
SELECT 'entrega', 'data_avaliacao', 'Data e hora da avaliação'
UNION ALL
SELECT 'acompanhamento', 'id_acompanhamento', 'Identificador de acompanhamento'
UNION ALL
SELECT 'acompanhamento', 'id_crianca', 'Identificador de crianca'
UNION ALL
SELECT 'acompanhamento', 'id_educador', 'Identificador de educador'
UNION ALL
SELECT 'acompanhamento', 'periodo', 'Período do acompanhamento'
UNION ALL
SELECT 'acompanhamento', 'descricao', 'Descrição do registro'
UNION ALL
SELECT 'acompanhamento', 'data_registro', 'Data do registro de acompanhamento'
UNION ALL
SELECT 'encontro', 'id_encontro', 'Identificador de encontro'
UNION ALL
SELECT 'encontro', 'id_turma', 'Identificador de turma'
UNION ALL
SELECT 'encontro', 'data_hora', 'Data e hora do encontro'
UNION ALL
SELECT 'encontro', 'tema', 'Tema do encontro'
UNION ALL
SELECT 'encontro', 'link', 'Link do encontro ao vivo'
UNION ALL
SELECT 'frequencia', 'id_crianca', 'Identificador de crianca'
UNION ALL
SELECT 'frequencia', 'id_encontro', 'Identificador de encontro'
UNION ALL
SELECT 'frequencia', 'presente', 'Indicador de presença (1 ou 0)'
UNION ALL
SELECT 'comunicado', 'id_comunicado', 'Identificador de comunicado'
UNION ALL
SELECT 'comunicado', 'id_autor', 'Identificador de autor'
UNION ALL
SELECT 'comunicado', 'id_turma', 'Identificador de turma'
UNION ALL
SELECT 'comunicado', 'id_responsavel_destino', 'Identificador de responsavel destino'
UNION ALL
SELECT 'comunicado', 'titulo', 'Título do conteúdo'
UNION ALL
SELECT 'comunicado', 'mensagem', 'Conteúdo do comunicado'
UNION ALL
SELECT 'comunicado', 'data_envio', 'Data e hora do envio'
UNION ALL
SELECT 'comunicado', 'destino', 'Tipo de destinatário do comunicado'
UNION ALL
SELECT 'leitura_comunicado', 'id_comunicado', 'Identificador de comunicado'
UNION ALL
SELECT 'leitura_comunicado', 'id_responsavel', 'Identificador de responsavel'
UNION ALL
SELECT 'leitura_comunicado', 'data_leitura', 'Data e hora da leitura'
)
SELECT c.TABLE_NAME AS tabela, c.ORDINAL_POSITION AS ordem,
       c.COLUMN_NAME AS campo, c.COLUMN_TYPE AS tipo,
       c.IS_NULLABLE AS aceita_nulo, c.COLUMN_DEFAULT AS valor_padrao,
       c.COLUMN_KEY AS chave, c.EXTRA AS extra, d.descricao
FROM information_schema.COLUMNS c
JOIN descricoes d ON d.tabela = c.TABLE_NAME AND d.campo = c.COLUMN_NAME
WHERE c.TABLE_SCHEMA = 'creche_ead'
ORDER BY c.TABLE_NAME, c.ORDINAL_POSITION;

-- 2. Chaves primárias, estrangeiras e únicas (inclusive compostas).
SELECT TABLE_NAME, CONSTRAINT_NAME, COLUMN_NAME, ORDINAL_POSITION,
       REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'creche_ead'
ORDER BY TABLE_NAME, CONSTRAINT_NAME, ORDINAL_POSITION;

-- 3. Restrições CHECK.
SELECT t.TABLE_NAME, t.CONSTRAINT_NAME, c.CHECK_CLAUSE
FROM information_schema.TABLE_CONSTRAINTS t
JOIN information_schema.CHECK_CONSTRAINTS c
 ON c.CONSTRAINT_SCHEMA = t.CONSTRAINT_SCHEMA AND c.CONSTRAINT_NAME = t.CONSTRAINT_NAME
WHERE t.TABLE_SCHEMA = 'creche_ead' AND t.CONSTRAINT_TYPE = 'CHECK';

-- 4. Índices.
SELECT TABLE_NAME, INDEX_NAME, NON_UNIQUE, SEQ_IN_INDEX, COLUMN_NAME
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = 'creche_ead'
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;
