-- 03_faixas_etarias.sql - Dados de referência (faixas etárias, RN10)
-- Necessário para sp_matricular_crianca (RN11). Rode após 01 e 02.
-- Valores em meses, calculados na data de corte de 31/03 do ano letivo.
-- Se o grupo já tiver seus próprios dados de teste, confira se as faixas coincidem.
USE creche_ead;
INSERT INTO faixa_etaria (nome, idade_min_meses, idade_max_meses) VALUES
  ('Berçário',    0,  11),
  ('Maternal I',  12, 23),
  ('Maternal II', 24, 35),
  ('Jardim I',    36, 47),
  ('Jardim II',   48, 71);
