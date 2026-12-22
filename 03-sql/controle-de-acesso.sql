-- =====================================================================
-- Controle de acesso: usuário só de leitura para o Power BI
-- Princípio do menor privilégio: o Power BI só precisa ler uma view.
--
-- NÃO salve este arquivo com a senha verdadeira. Troque na hora de rodar
-- e feche sem salvar.
-- =====================================================================

-- PASSO 1 - Rodar como administrador (root)
CREATE USER 'powerbi_leitura'@'localhost' IDENTIFIED BY 'TROQUE_ESTA_SENHA';

GRANT SELECT ON controles_grc.vw_controles_powerbi
  TO 'powerbi_leitura'@'localhost';

SHOW GRANTS FOR 'powerbi_leitura'@'localhost';
-- esperado: 2 linhas (USAGE e SELECT na view)


-- PASSO 2 - Teste do controle
-- Rodar conectado como powerbi_leitura, UMA linha por vez (Ctrl+Enter).
-- NÃO rode este passo como root: o root consegue alterar e apagar.

-- SELECT COUNT(*) FROM controles_grc.vw_controles_powerbi;
--   esperado: 60 (permitido)

-- SELECT * FROM controles_grc.controles_grc;
--   esperado: erro 1142, SELECT command denied

-- UPDATE controles_grc.vw_controles_powerbi
--    SET status = 'Concluído' WHERE id_controle = 'CTL-002';
--   esperado: erro 1142, UPDATE command denied

-- DROP VIEW controles_grc.vw_controles_powerbi;
--   esperado: erro 1142, DROP command denied

-- Evidência de 22/12/2026: evidencia-teste-acesso-powerbi-leitura.png


-- Para trocar a senha (como root):
-- ALTER USER 'powerbi_leitura'@'localhost' IDENTIFIED BY 'TROQUE_ESTA_SENHA';
