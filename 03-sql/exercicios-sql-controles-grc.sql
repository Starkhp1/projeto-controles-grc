-- =====================================================================
-- exercicios-sql-controles-grc.sql
-- Prática de SQL (MySQL) com a mesma base do Excel e do Power BI.
-- Rode antes o controles-grc-mysql.sql.
--
-- Regra do jogo: escreva a sua consulta embaixo de cada pergunta,
-- rode (Ctrl+Enter roda só a linha/consulta onde está o cursor) e
-- confira com o número esperado. O gabarito está no fim do arquivo:
-- só desça até lá depois de tentar.
--
-- Use sempre a view controles_limpos (60 controles), a não ser que a
-- pergunta peça a base bruta controles_grc (62 linhas).
-- =====================================================================
USE controles_grc;


-- =====================================================================
-- BLOCO 1 - Os indicadores do dashboard (COUNT + WHERE)
-- No Excel isso foi CONT.SE; no Power BI, CALCULATE. Aqui é WHERE.
-- =====================================================================

-- 1.1 Quantos controles existem?                                   -> 60
SELECT COUNT(*) AS total FROM controles_limpos;
-- 1.2 Quantos estão com status Atrasado?                           -> 15
select count(*) AS atrasados from controles_limpos where status = 'Atrasado';
-- 1.3 Quantos estão sem evidência (evidencia = 'Não')?             -> 20
select count(*) AS evidência from controles_limpos where evidencia = 'Não';
-- 1.4 Quantos são de risco Alto ou Crítico? (use IN)               -> 29
select count(*) AS risco_alto_critico from controles_limpos where risco IN ('Alto', 'Crítico');
-- 1.5 Quantos são urgentes (Crítico E Atrasado)?                   -> 7
SELECT COUNT(*) AS urgentes FROM controles_limpos WHERE risco = 'Crítico' AND status = 'Atrasado';

-- =====================================================================
-- BLOCO 2 - Agrupar (GROUP BY = tabela dinâmica = gráfico de barras)
-- =====================================================================

-- 2.1 Controles por área.                    -> Financeiro 20, Jurídico 20, TI 20
SELECT area, COUNT(*) AS total FROM controles_limpos GROUP BY area;
-- 2.2 Controles por risco, do mais grave para o mais leve.
--     Dica: ORDER BY com CASE, ou use a coluna risco_ordem da
--     view vw_controles_powerbi.         -> Crítico 14, Alto 15, Médio 16, Baixo 15
SELECT risco, COUNT(*) AS total
FROM controles_limpos
GROUP BY risco
ORDER BY FIELD(risco, 'Crítico', 'Alto', 'Médio', 'Baixo');
-- 2.3 Atrasados por responsável, do maior para o menor.
--     -> Carla 5, Elisa 5, Ana 4, e 1 sem responsável (NULL)
select responsavel, count(*) AS atrasados from controles_limpos where status = 'atrasado' group by responsavel order by atrasados DESC, responsavel;
-- 2.4 A tabela "Detalhes por categoria" do dashboard: por categoria,
--     total, atrasados, sem evidência e urgentes numa consulta só.
--     Dica: SUM(condição) conta as linhas onde a condição é verdadeira.
--     -> Ativos: 7 total, 7 atrasados, 3 sem evidência, 7 urgentes
select categoria, count(*) AS total, sum(status = 'Atrasado') AS atrasados, sum(evidencia = 'Não') AS sem_evidência, sum(risco = 'Crítico' AND status = 'atrasado') as urgentes from controles_limpos group by categoria order by atrasados DESC, categoria;

-- =====================================================================
-- BLOCO 3 - Filtrar grupos (HAVING) e somar
-- =====================================================================

-- 3.1 Quantas horas estimadas somam todos os controles?            -> 384
--     E só os atrasados?                                          -> 96
select sum(horas_estimadas) as horas_total from controles_limpos;
-- 3.2 Quais categorias têm 7 ou mais controles de risco Alto ou
--     Crítico? (WHERE filtra linhas, HAVING filtra grupos)
--     -> Segurança 8, Ativos 7, Privacidade 7, Terceiros 7
select categoria, count(*) as alto_critico from controles_limpos where risco in ('Alto', 'Crítico') 
GROUP BY categoria having count(*) >= 7 order by alto_critico DESC, categoria;

-- =====================================================================
-- BLOCO 4 - Datas (prazo, atraso, "a vencer")
-- CURDATE() é a data de hoje. DATEDIFF(a, b) = dias entre a e b.
-- Os números abaixo valem para 16/12/2026; em outro dia eles mudam.
-- =====================================================================

-- 4.1 Quantos controles estão VENCIDOS (não concluídos e com prazo
--     antes de hoje), qualquer que seja o status digitado?          -> 39
select count(*) as vencidos from controles_limpos where status <> 'Concluído' and prazo < curdate();
-- 4.2 Compare com o 1.2: por que dá 39 e não 15? Liste os vencidos
--     cujo status NÃO é 'Atrasado' (o status está desatualizado).   -> 26 linhas
--     (e repare: 2 dos 15 "Atrasados" ainda estão dentro do prazo)
select id_controle, controle, status, prazo from controles_limpos where status <> 'Concluído' and prazo < curdate() and status <> 'atrasado' order by prazo;
select id_controle, controle, status, prazo from controles_limpos where prazo < curdate() and status not in ('Concluído', 'Atrasado');
-- 4.3 Para cada vencido, mostre id, controle, responsável, prazo e
--     dias de atraso, do mais antigo para o mais recente.
--     (é a tabela da página Pendências)            -> 1º CTL-025, 66 dias
select id_controle, controle, responsavel, prazo, DATEDIFF(CURDATE(), prazo) as dias_atraso from controles_limpos where status <> 'Concluído' and prazo < curdate() order by prazo;
-- 4.4 Dos concluídos, quantos foram entregues até o prazo?         -> 12 de 15 (80%)
select sum(data_conclusao <= prazo) as no_prazo, count(*) as concluidos, round(sum(data_conclusao <= prazo) / count(*) * 100, 0) as pct_no_prazo from controles_limpos where status = 'Concluído';
-- 4.5 Quantos controles não concluídos vencem nos próximos 30 dias? -> 6
SELECT COUNT(*) AS a_vencer_30_dias
FROM controles_limpos
WHERE status <> 'Concluído'
  AND prazo BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY);
-- =====================================================================
-- BLOCO 5 - Qualidade de dados (o que um auditor procuraria)
-- =====================================================================

-- 5.1 Na base BRUTA (controles_grc), quais id_controle aparecem mais
--     de uma vez?                                   -> CTL-005 e CTL-019
SELECT id_controle, COUNT(*) AS vezes
FROM controles_grc
GROUP BY id_controle
HAVING COUNT(*) > 1;
-- 5.2 Qual controle está sem responsável? (IS NULL, não = NULL)    -> CTL-030
SELECT id_controle, controle
FROM controles_limpos
WHERE responsavel IS NULL;
-- 5.3 Algum controle concluído está sem data de conclusão, ou algum
--     não concluído tem data de conclusão preenchida?               -> 0 linhas
SELECT id_controle, status, data_conclusao
FROM controles_limpos
WHERE (status = 'Concluído' AND data_conclusao IS null)
   OR (status <> 'Concluído' AND data_conclusao IS not null);
-- =====================================================================
-- BLOCO 6 - Juntar tabelas (JOIN = PROCV/XLOOKUP = relacionamento)
-- =====================================================================

-- 6.1 Traga a área de cadastro do responsável (tabela responsaveis)
--     ao lado de cada controle. Use LEFT JOIN: o CTL-030 tem que
--     continuar aparecendo, com a área vazia.              -> 60 linhas
SELECT c.id_controle,
       c.responsavel,
       c.area AS area_controle,
       r.area AS area_cadastro
FROM controles_limpos c
LEFT JOIN responsaveis r
  ON c.responsavel = r.responsavel;
-- 6.2 Troque para INNER JOIN e veja quantas linhas sobram. Por quê?
--                                                          -> 59 linhas
SELECT c.id_controle, c.responsavel, r.area AS area_cadastro
FROM controles_limpos c
INNER JOIN responsaveis r ON c.responsavel = r.responsavel;

-- =====================================================================
-- BLOCO 7 - Desafio (funções de janela e views)
-- =====================================================================

-- 7.1 Para cada área, o controle vencido há mais tempo.
--     Dica: ROW_NUMBER() OVER (PARTITION BY area ORDER BY prazo).
SELECT area, id_controle, prazo,
       ROW_NUMBER() OVER (PARTITION BY area ORDER BY prazo) AS posicao
FROM controles_limpos
WHERE status <> 'Concluído' AND prazo < CURDATE();

SELECT area, id_controle, prazo, DATEDIFF(CURDATE(), prazo) AS dias_vencido
FROM (
    SELECT area, id_controle, prazo,
           ROW_NUMBER() OVER (PARTITION BY area ORDER BY prazo) AS posicao
    FROM controles_limpos
    WHERE status <> 'Concluído' AND prazo < CURDATE()
) AS t
WHERE posicao = 1
ORDER BY area;
-- 7.2 Crie a view vw_pendencias com a consulta do 4.3. Depois, no
--     Power BI, dá para importar essa view direto, como a
--     vw_controles_powerbi.

CREATE OR REPLACE VIEW vw_pendencias AS
SELECT id_controle, controle, area, responsavel, risco, status, prazo,
       DATEDIFF(CURDATE(), prazo) AS dias_atraso
FROM controles_limpos
WHERE status <> 'Concluído' and prazo < curdate();

SELECT * FROM vw_pendencias ORDER BY dias_atraso DESC;














-- =====================================================================
-- =====================================================================
--                              GABARITO
--             (existem outras respostas certas; estas são
--              só uma forma de chegar nos números)
-- =====================================================================
-- =====================================================================

-- 1.1
SELECT COUNT(*) AS total FROM controles_limpos;
-- 1.2
SELECT COUNT(*) AS atrasados FROM controles_limpos WHERE status = 'Atrasado';
-- 1.3
SELECT COUNT(*) AS sem_evidencia FROM controles_limpos WHERE evidencia = 'Não';
-- 1.4
SELECT COUNT(*) AS risco_alto_critico FROM controles_limpos
WHERE risco IN ('Alto', 'Crítico');
-- 1.5
SELECT COUNT(*) AS urgentes FROM controles_limpos
WHERE risco = 'Crítico' AND status = 'Atrasado';

-- 2.1
SELECT area, COUNT(*) AS total FROM controles_limpos GROUP BY area ORDER BY area;
-- 2.2
SELECT risco, COUNT(*) AS total
FROM vw_controles_powerbi
GROUP BY risco, risco_ordem
ORDER BY risco_ordem;
-- 2.3
SELECT responsavel, COUNT(*) AS atrasados
FROM controles_limpos
WHERE status = 'Atrasado'
GROUP BY responsavel
ORDER BY atrasados DESC, responsavel;
-- 2.4
SELECT categoria,
       COUNT(*)                                       AS total,
       SUM(status = 'Atrasado')                       AS atrasados,
       SUM(evidencia = 'Não')                         AS sem_evidencia,
       SUM(risco = 'Crítico' AND status = 'Atrasado') AS urgentes
FROM controles_limpos
GROUP BY categoria
ORDER BY atrasados DESC, categoria;

-- 3.1
SELECT SUM(horas_estimadas) AS horas_total,
       SUM(CASE WHEN status = 'Atrasado' THEN horas_estimadas ELSE 0 END) AS horas_atrasados
FROM controles_limpos;
-- 3.2
SELECT categoria, COUNT(*) AS alto_critico
FROM controles_limpos
WHERE risco IN ('Alto', 'Crítico')
GROUP BY categoria
HAVING COUNT(*) >= 7
ORDER BY alto_critico DESC, categoria;

-- 4.1
SELECT COUNT(*) AS vencidos
FROM controles_limpos
WHERE status <> 'Concluído' AND prazo < CURDATE();
-- 4.2
SELECT id_controle, controle, status, prazo
FROM controles_limpos
WHERE status <> 'Concluído' AND prazo < CURDATE() AND status <> 'Atrasado'
ORDER BY prazo;
-- 4.3
SELECT id_controle, controle, responsavel, prazo,
       DATEDIFF(CURDATE(), prazo) AS dias_atraso
FROM controles_limpos
WHERE status <> 'Concluído' AND prazo < CURDATE()
ORDER BY dias_atraso DESC, id_controle;
-- 4.4
SELECT SUM(data_conclusao <= prazo) AS no_prazo,
       COUNT(*)                     AS concluidos,
       ROUND(SUM(data_conclusao <= prazo) / COUNT(*) * 100, 0) AS pct_no_prazo
FROM controles_limpos
WHERE status = 'Concluído';
-- 4.5
SELECT COUNT(*) AS a_vencer_30_dias
FROM controles_limpos
WHERE status <> 'Concluído'
  AND prazo BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY);

-- 5.1
SELECT id_controle, COUNT(*) AS vezes
FROM controles_grc
GROUP BY id_controle
HAVING COUNT(*) > 1;
-- 5.2
SELECT id_controle, controle FROM controles_limpos WHERE responsavel IS NULL;
-- 5.3
SELECT id_controle, status, data_conclusao
FROM controles_limpos
WHERE (status = 'Concluído' AND data_conclusao IS NULL)
   OR (status <> 'Concluído' AND data_conclusao IS NOT NULL);

-- 6.1
SELECT c.id_controle, c.controle, c.responsavel, r.area AS area_cadastro
FROM controles_limpos AS c
LEFT JOIN responsaveis AS r ON r.responsavel = c.responsavel
ORDER BY c.id_controle;
-- 6.2  (o CTL-030 some: não há par para NULL na tabela responsaveis)
SELECT COUNT(*) AS linhas
FROM controles_limpos AS c
INNER JOIN responsaveis AS r ON r.responsavel = c.responsavel;

-- 7.1
SELECT area, id_controle, controle, prazo, dias_atraso
FROM (
  SELECT area, id_controle, controle, prazo,
         DATEDIFF(CURDATE(), prazo) AS dias_atraso,
         ROW_NUMBER() OVER (PARTITION BY area ORDER BY prazo, id_controle) AS posicao
  FROM controles_limpos
  WHERE status <> 'Concluído' AND prazo < CURDATE()
) AS t
WHERE posicao = 1;
-- 7.2
CREATE OR REPLACE VIEW vw_pendencias AS
SELECT id_controle, controle, area, responsavel, risco, status, prazo,
       DATEDIFF(CURDATE(), prazo) AS dias_atraso
FROM controles_limpos
WHERE status <> 'Concluído' AND prazo < CURDATE();
