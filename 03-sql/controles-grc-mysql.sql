-- =====================================================================
-- controles-grc-mysql.sql
-- Cria o banco controles_grc no MySQL a partir da planilha
-- controles-grc-ficticios.xlsx (base fictícia, nenhum dado real).
--
-- Como rodar no MySQL Workbench:
--   File > Open SQL Script... > escolha este arquivo
--   clique no raio (Execute) ou aperte Ctrl+Shift+Enter
-- Pode rodar de novo quando quiser: ele apaga e recria tudo do zero.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS controles_grc
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE controles_grc;

DROP VIEW IF EXISTS vw_indicadores;
DROP VIEW IF EXISTS vw_controles_powerbi;
DROP VIEW IF EXISTS controles_limpos;
DROP TABLE IF EXISTS controles_grc;
DROP TABLE IF EXISTS responsaveis;

-- ---------------------------------------------------------------------
-- 1. Tabela de referência (aba Responsaveis)
-- ---------------------------------------------------------------------
CREATE TABLE responsaveis (
  responsavel VARCHAR(50) NOT NULL PRIMARY KEY,
  area        VARCHAR(30) NOT NULL
);

INSERT INTO responsaveis (responsavel, area) VALUES
  ('Ana', 'Financeiro'),
  ('Bruno', 'TI'),
  ('Carla', 'Jurídico'),
  ('Diego', 'Financeiro'),
  ('Elisa', 'TI'),
  ('Felipe', 'Jurídico');

-- ---------------------------------------------------------------------
-- 2. Base bruta (aba Controles_GRC), do jeito que está na planilha,
--    COM as 2 linhas duplicadas e o responsável em branco.
--    A coluna "linha" numera cada registro, porque id_controle se repete.
-- ---------------------------------------------------------------------
CREATE TABLE controles_grc (
  linha            INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
  id_controle      VARCHAR(10)  NOT NULL,
  controle         VARCHAR(100) NOT NULL,
  categoria        VARCHAR(30)  NOT NULL,
  area             VARCHAR(30)  NOT NULL,
  responsavel      VARCHAR(50)  NULL,
  risco            VARCHAR(10)  NOT NULL,
  status           VARCHAR(20)  NOT NULL,
  data_abertura    DATE         NOT NULL,
  prazo            DATE         NOT NULL,
  data_conclusao   DATE         NULL,
  evidencia        VARCHAR(3)   NOT NULL,
  horas_estimadas  INT          NOT NULL,
  prioridade       VARCHAR(10)  NOT NULL,
  area_responsavel VARCHAR(30)  NULL,
  INDEX ix_id_controle (id_controle)
);

INSERT INTO controles_grc
  (id_controle, controle, categoria, area, responsavel, risco, status,
   data_abertura, prazo, data_conclusao, evidencia, horas_estimadas,
   prioridade, area_responsavel)
VALUES
  ('CTL-001', 'Revisão de acessos', 'IAM', 'TI', 'Bruno', 'Baixo', 'Em andamento', '2026-10-04', '2026-10-14', NULL, 'Sim', 4, 'Normal', 'TI'),
  ('CTL-002', 'Aprovação de pagamento', 'Financeiro', 'Jurídico', 'Carla', 'Médio', 'Atrasado', '2026-10-07', '2026-10-22', NULL, 'Sim', 6, 'Normal', 'Jurídico'),
  ('CTL-003', 'Backup testado', 'Continuidade', 'Financeiro', 'Diego', 'Médio', 'Não iniciado', '2026-10-10', '2026-10-30', NULL, 'Não', 8, 'Normal', 'Financeiro'),
  ('CTL-004', 'Registro de incidente', 'Segurança', 'TI', 'Elisa', 'Alto', 'Concluído', '2026-10-13', '2026-11-12', '2026-10-20', 'Sim', 12, 'Normal', 'TI'),
  ('CTL-005', 'Treinamento LGPD', 'Privacidade', 'Jurídico', 'Felipe', 'Alto', 'Em andamento', '2026-10-16', '2026-10-21', NULL, 'Sim', 2, 'Normal', 'Jurídico'),
  ('CTL-006', 'Inventário de ativos', 'Ativos', 'Financeiro', 'Ana', 'Crítico', 'Atrasado', '2026-10-19', '2026-10-29', NULL, 'Não', 4, 'Urgente', 'Financeiro'),
  ('CTL-007', 'Revisão de fornecedor', 'Terceiros', 'TI', 'Bruno', 'Crítico', 'Não iniciado', '2026-10-22', '2026-11-06', NULL, 'Sim', 6, 'Normal', 'TI'),
  ('CTL-008', 'Atualização de política', 'Governança', 'Jurídico', 'Carla', 'Baixo', 'Concluído', '2026-10-25', '2026-11-14', '2026-11-05', 'Sim', 8, 'Normal', 'Jurídico'),
  ('CTL-009', 'Revisão de acessos', 'IAM', 'Financeiro', 'Diego', 'Baixo', 'Em andamento', '2026-10-28', '2026-11-27', NULL, 'Não', 12, 'Normal', 'Financeiro'),
  ('CTL-010', 'Aprovação de pagamento', 'Financeiro', 'TI', 'Elisa', 'Médio', 'Atrasado', '2026-10-31', '2026-11-05', NULL, 'Sim', 2, 'Normal', 'TI'),
  ('CTL-011', 'Backup testado', 'Continuidade', 'Jurídico', 'Felipe', 'Médio', 'Não iniciado', '2026-11-03', '2026-11-13', NULL, 'Sim', 4, 'Normal', 'Jurídico'),
  ('CTL-012', 'Registro de incidente', 'Segurança', 'Financeiro', 'Ana', 'Alto', 'Concluído', '2026-11-06', '2026-11-21', '2026-11-09', 'Não', 6, 'Normal', 'Financeiro'),
  ('CTL-013', 'Treinamento LGPD', 'Privacidade', 'TI', 'Bruno', 'Alto', 'Em andamento', '2026-11-09', '2026-11-29', NULL, 'Sim', 8, 'Normal', 'TI'),
  ('CTL-014', 'Inventário de ativos', 'Ativos', 'Jurídico', 'Carla', 'Crítico', 'Atrasado', '2026-11-12', '2026-12-12', NULL, 'Sim', 12, 'Urgente', 'Jurídico'),
  ('CTL-015', 'Revisão de fornecedor', 'Terceiros', 'Financeiro', 'Diego', 'Crítico', 'Não iniciado', '2026-11-15', '2026-11-20', NULL, 'Não', 2, 'Normal', 'Financeiro'),
  ('CTL-016', 'Atualização de política', 'Governança', 'TI', 'Elisa', 'Baixo', 'Concluído', '2026-11-18', '2026-11-28', '2026-11-25', 'Sim', 4, 'Normal', 'TI'),
  ('CTL-017', 'Revisão de acessos', 'IAM', 'Jurídico', 'Felipe', 'Baixo', 'Em andamento', '2026-11-21', '2026-12-06', NULL, 'Sim', 6, 'Normal', 'Jurídico'),
  ('CTL-018', 'Aprovação de pagamento', 'Financeiro', 'Financeiro', 'Ana', 'Médio', 'Atrasado', '2026-11-24', '2026-12-14', NULL, 'Não', 8, 'Normal', 'Financeiro'),
  ('CTL-019', 'Backup testado', 'Continuidade', 'TI', 'Bruno', 'Médio', 'Não iniciado', '2026-11-27', '2026-12-27', NULL, 'Sim', 12, 'Normal', 'TI'),
  ('CTL-020', 'Registro de incidente', 'Segurança', 'Jurídico', 'Carla', 'Alto', 'Concluído', '2026-11-30', '2026-12-05', '2026-12-11', 'Sim', 2, 'Normal', 'Jurídico'),
  ('CTL-021', 'Treinamento LGPD', 'Privacidade', 'Financeiro', 'Diego', 'Alto', 'Em andamento', '2026-12-03', '2026-12-13', NULL, 'Não', 4, 'Normal', 'Financeiro'),
  ('CTL-022', 'Inventário de ativos', 'Ativos', 'TI', 'Elisa', 'Crítico', 'Atrasado', '2026-12-06', '2026-12-21', NULL, 'Sim', 6, 'Urgente', 'TI'),
  ('CTL-023', 'Revisão de fornecedor', 'Terceiros', 'Jurídico', 'Felipe', 'Crítico', 'Não iniciado', '2026-12-09', '2026-12-29', NULL, 'Sim', 8, 'Normal', 'Jurídico'),
  ('CTL-024', 'Atualização de política', 'Governança', 'Financeiro', 'Ana', 'Baixo', 'Concluído', '2026-10-03', '2026-11-02', '2026-10-06', 'Não', 12, 'Normal', 'Financeiro'),
  ('CTL-025', 'Revisão de acessos', 'IAM', 'TI', 'Bruno', 'Baixo', 'Em andamento', '2026-10-06', '2026-10-11', NULL, 'Sim', 2, 'Normal', 'TI'),
  ('CTL-026', 'Aprovação de pagamento', 'Financeiro', 'Jurídico', 'Carla', 'Médio', 'Atrasado', '2026-10-09', '2026-10-19', NULL, 'Sim', 4, 'Normal', 'Jurídico'),
  ('CTL-027', 'Backup testado', 'Continuidade', 'Financeiro', 'Diego', 'Médio', 'Não iniciado', '2026-10-12', '2026-10-27', NULL, 'Não', 6, 'Normal', 'Financeiro'),
  ('CTL-028', 'Registro de incidente', 'Segurança', 'TI', 'Elisa', 'Alto', 'Concluído', '2026-10-15', '2026-11-04', '2026-10-22', 'Sim', 8, 'Normal', 'TI'),
  ('CTL-029', 'Treinamento LGPD', 'Privacidade', 'Jurídico', 'Felipe', 'Alto', 'Em andamento', '2026-10-18', '2026-11-17', NULL, 'Sim', 12, 'Normal', 'Jurídico'),
  ('CTL-030', 'Inventário de ativos', 'Ativos', 'Financeiro', NULL, 'Crítico', 'Atrasado', '2026-10-21', '2026-10-26', NULL, 'Não', 2, 'Urgente', 'Sem responsável'),
  ('CTL-031', 'Revisão de fornecedor', 'Terceiros', 'TI', 'Bruno', 'Crítico', 'Não iniciado', '2026-10-24', '2026-11-03', NULL, 'Sim', 4, 'Normal', 'TI'),
  ('CTL-032', 'Atualização de política', 'Governança', 'Jurídico', 'Carla', 'Baixo', 'Concluído', '2026-10-27', '2026-11-11', '2026-11-07', 'Sim', 6, 'Normal', 'Jurídico'),
  ('CTL-033', 'Revisão de acessos', 'IAM', 'Financeiro', 'Diego', 'Baixo', 'Em andamento', '2026-10-30', '2026-11-19', NULL, 'Não', 8, 'Normal', 'Financeiro'),
  ('CTL-034', 'Aprovação de pagamento', 'Financeiro', 'TI', 'Elisa', 'Médio', 'Atrasado', '2026-11-02', '2026-12-02', NULL, 'Sim', 12, 'Normal', 'TI'),
  ('CTL-035', 'Backup testado', 'Continuidade', 'Jurídico', 'Felipe', 'Médio', 'Não iniciado', '2026-11-05', '2026-11-10', NULL, 'Sim', 2, 'Normal', 'Jurídico'),
  ('CTL-036', 'Registro de incidente', 'Segurança', 'Financeiro', 'Ana', 'Alto', 'Concluído', '2026-11-08', '2026-11-18', '2026-11-11', 'Não', 4, 'Normal', 'Financeiro'),
  ('CTL-037', 'Treinamento LGPD', 'Privacidade', 'TI', 'Bruno', 'Alto', 'Em andamento', '2026-11-11', '2026-11-26', NULL, 'Sim', 6, 'Normal', 'TI'),
  ('CTL-038', 'Inventário de ativos', 'Ativos', 'Jurídico', 'Carla', 'Crítico', 'Atrasado', '2026-11-14', '2026-12-04', NULL, 'Sim', 8, 'Urgente', 'Jurídico'),
  ('CTL-039', 'Revisão de fornecedor', 'Terceiros', 'Financeiro', 'Diego', 'Crítico', 'Não iniciado', '2026-11-17', '2026-12-17', NULL, 'Não', 12, 'Normal', 'Financeiro'),
  ('CTL-040', 'Atualização de política', 'Governança', 'TI', 'Elisa', 'Baixo', 'Concluído', '2026-11-20', '2026-11-25', '2026-11-27', 'Sim', 2, 'Normal', 'TI'),
  ('CTL-041', 'Revisão de acessos', 'IAM', 'Jurídico', 'Felipe', 'Baixo', 'Em andamento', '2026-11-23', '2026-12-03', NULL, 'Sim', 4, 'Normal', 'Jurídico'),
  ('CTL-042', 'Aprovação de pagamento', 'Financeiro', 'Financeiro', 'Ana', 'Médio', 'Atrasado', '2026-11-26', '2026-12-11', NULL, 'Não', 6, 'Normal', 'Financeiro'),
  ('CTL-043', 'Backup testado', 'Continuidade', 'TI', 'Bruno', 'Médio', 'Não iniciado', '2026-11-29', '2026-12-19', NULL, 'Sim', 8, 'Normal', 'TI'),
  ('CTL-044', 'Registro de incidente', 'Segurança', 'Jurídico', 'Carla', 'Alto', 'Concluído', '2026-12-02', '2027-01-01', '2026-12-13', 'Sim', 12, 'Normal', 'Jurídico'),
  ('CTL-045', 'Treinamento LGPD', 'Privacidade', 'Financeiro', 'Diego', 'Alto', 'Em andamento', '2026-12-05', '2026-12-10', NULL, 'Não', 2, 'Normal', 'Financeiro'),
  ('CTL-046', 'Inventário de ativos', 'Ativos', 'TI', 'Elisa', 'Crítico', 'Atrasado', '2026-12-08', '2026-12-18', NULL, 'Sim', 4, 'Urgente', 'TI'),
  ('CTL-047', 'Revisão de fornecedor', 'Terceiros', 'Jurídico', 'Felipe', 'Crítico', 'Não iniciado', '2026-10-02', '2026-10-17', NULL, 'Sim', 6, 'Normal', 'Jurídico'),
  ('CTL-048', 'Atualização de política', 'Governança', 'Financeiro', 'Ana', 'Baixo', 'Concluído', '2026-10-05', '2026-10-25', '2026-10-08', 'Não', 8, 'Normal', 'Financeiro'),
  ('CTL-049', 'Revisão de acessos', 'IAM', 'TI', 'Bruno', 'Baixo', 'Em andamento', '2026-10-08', '2026-11-07', NULL, 'Sim', 12, 'Normal', 'TI'),
  ('CTL-050', 'Aprovação de pagamento', 'Financeiro', 'Jurídico', 'Carla', 'Médio', 'Atrasado', '2026-10-11', '2026-10-16', NULL, 'Sim', 2, 'Normal', 'Jurídico'),
  ('CTL-051', 'Backup testado', 'Continuidade', 'Financeiro', 'Diego', 'Médio', 'Não iniciado', '2026-10-14', '2026-10-24', NULL, 'Não', 4, 'Normal', 'Financeiro'),
  ('CTL-052', 'Registro de incidente', 'Segurança', 'TI', 'Elisa', 'Alto', 'Concluído', '2026-10-17', '2026-11-01', '2026-10-24', 'Sim', 6, 'Normal', 'TI'),
  ('CTL-053', 'Treinamento LGPD', 'Privacidade', 'Jurídico', 'Felipe', 'Alto', 'Em andamento', '2026-10-20', '2026-11-09', NULL, 'Sim', 8, 'Normal', 'Jurídico'),
  ('CTL-054', 'Inventário de ativos', 'Ativos', 'Financeiro', 'Ana', 'Crítico', 'Atrasado', '2026-10-23', '2026-11-22', NULL, 'Não', 12, 'Urgente', 'Financeiro'),
  ('CTL-055', 'Revisão de fornecedor', 'Terceiros', 'TI', 'Bruno', 'Crítico', 'Não iniciado', '2026-10-26', '2026-10-31', NULL, 'Sim', 2, 'Normal', 'TI'),
  ('CTL-056', 'Atualização de política', 'Governança', 'Jurídico', 'Carla', 'Baixo', 'Concluído', '2026-10-29', '2026-11-08', '2026-11-09', 'Sim', 4, 'Normal', 'Jurídico'),
  ('CTL-057', 'Revisão de acessos', 'IAM', 'Financeiro', 'Diego', 'Baixo', 'Em andamento', '2026-11-01', '2026-11-16', NULL, 'Não', 6, 'Normal', 'Financeiro'),
  ('CTL-058', 'Aprovação de pagamento', 'Financeiro', 'TI', 'Elisa', 'Médio', 'Atrasado', '2026-11-04', '2026-11-24', NULL, 'Sim', 8, 'Normal', 'TI'),
  ('CTL-059', 'Backup testado', 'Continuidade', 'Jurídico', 'Felipe', 'Médio', 'Não iniciado', '2026-11-07', '2026-12-07', NULL, 'Sim', 12, 'Normal', 'Jurídico'),
  ('CTL-060', 'Registro de incidente', 'Segurança', 'Financeiro', 'Ana', 'Alto', 'Concluído', '2026-11-10', '2026-11-15', '2026-11-13', 'Não', 2, 'Normal', 'Financeiro'),
  ('CTL-005', 'Treinamento LGPD', 'Privacidade', 'Jurídico', 'Felipe', 'Alto', 'Em andamento', '2026-10-16', '2026-10-21', NULL, 'Sim', 2, 'Normal', 'Jurídico'),
  ('CTL-019', 'Backup testado', 'Continuidade', 'TI', 'Bruno', 'Médio', 'Não iniciado', '2026-11-27', '2026-12-27', NULL, 'Sim', 12, 'Normal', 'TI');

-- ---------------------------------------------------------------------
-- 3. View limpa: um registro por controle (equivale ao
--    "Remover duplicatas" do Power Query). Fica a primeira ocorrência.
-- ---------------------------------------------------------------------
CREATE VIEW controles_limpos AS
SELECT id_controle, controle, categoria, area, responsavel, risco, status,
       data_abertura, prazo, data_conclusao, evidencia, horas_estimadas,
       prioridade, area_responsavel
FROM (
  SELECT c.*,
         ROW_NUMBER() OVER (PARTITION BY id_controle ORDER BY linha) AS ocorrencia
  FROM controles_grc AS c
) AS t
WHERE ocorrencia = 1;

-- ---------------------------------------------------------------------
-- 4. View que alimenta o Power BI: a base limpa + as colunas de ordem
--    que antes eram criadas no Power Query (risco_ordem, status_ordem).
--    Os nomes das colunas são os mesmos que o dashboard já usa.
-- ---------------------------------------------------------------------
CREATE VIEW vw_controles_powerbi AS
SELECT cl.*,
       CASE cl.risco
         WHEN 'Crítico' THEN 1 WHEN 'Alto' THEN 2 WHEN 'Médio' THEN 3 ELSE 4
       END AS risco_ordem,
       CASE cl.status
         WHEN 'Atrasado' THEN 1 WHEN 'Não iniciado' THEN 2
         WHEN 'Em andamento' THEN 3 ELSE 4
       END AS status_ordem
FROM controles_limpos AS cl;

-- ---------------------------------------------------------------------
-- 5. Os indicadores do dashboard numa linha só, para conferência.
--    Vencidos e % no prazo usam a data de hoje (CURDATE()).
-- ---------------------------------------------------------------------
CREATE VIEW vw_indicadores AS
SELECT
  COUNT(*)                                                   AS total_controles,
  SUM(status = 'Atrasado')                                   AS atrasados,
  SUM(evidencia = 'Não')                                     AS sem_evidencia,
  SUM(risco IN ('Alto', 'Crítico'))                          AS risco_alto_critico,
  SUM(risco = 'Crítico' AND status = 'Atrasado')             AS urgentes,
  SUM(status <> 'Concluído' AND prazo < CURDATE())           AS vencidos,
  ROUND(SUM(status = 'Concluído' AND data_conclusao <= prazo)
        / NULLIF(SUM(status = 'Concluído'), 0) * 100, 0)     AS pct_no_prazo
FROM controles_limpos;

-- ---------------------------------------------------------------------
-- 6. Conferência: tem que bater com o dashboard
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS linhas_brutas FROM controles_grc;        -- 62
SELECT COUNT(*) AS controles     FROM controles_limpos;     -- 60
SELECT * FROM vw_indicadores;
-- 60 | 15 | 20 | 29 | 7 | vencidos (39 em 16/12/2026) | 80

-- ---------------------------------------------------------------------
-- 7. (Opcional, boa prática de GRC) Usuário só de leitura para o
--    Power BI, em vez de conectar com o root.
--    Troque a senha abaixo por uma sua antes de rodar estas 2 linhas.
-- ---------------------------------------------------------------------
-- CREATE USER 'powerbi_leitura'@'localhost' IDENTIFIED BY 'TROQUE_ESTA_SENHA';
-- GRANT SELECT ON controles_grc.* TO 'powerbi_leitura'@'localhost';
