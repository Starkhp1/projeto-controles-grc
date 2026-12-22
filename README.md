# Controles internos: visão GRC

Projeto de estudo de Pedro Henrique Gomes e Silva. Uma única base de controles internos passa por Excel, MySQL e Power BI: dado bruto, limpeza, indicadores, dashboard e controle de acesso.

**Os dados são 100% fictícios.** É um projeto educacional de portfólio, não experiência profissional nem dado de empresa real. Foi feito com apoio de IA (Claude) como tutor e na montagem de scripts e do dashboard.

![Dashboard, página Visão geral, em 22/12/2026](02-powerbi/dashboard-visao-geral.png)

![Dashboard, página Pendências, em 22/12/2026](02-powerbi/dashboard-pendencias.png)

## Como os dados circulam

```
Planilha Excel        MySQL                                      Power BI
62 linhas brutas  ->  tabela controles_grc (62)
                      view controles_limpos (60)
                      view vw_controles_powerbi (60)  ->  dashboard de 2 páginas
                                                          (usuário só de leitura)
```

As regras de limpeza ficam no banco, nas views. O Power BI só lê o resultado.

## O que foi feito

**1. Excel**
- Indicadores com CONT.SE, tabelas dinâmicas, formatação condicional e listas suspensas
- Padronização de 4 status escritos de forma diferente, como " Não iniciado " e "não iniciado"
- PROCX para trazer a área do responsável, tratando o campo vazio como "Sem responsável"

**2. MySQL**
- Carga das 62 linhas brutas e views que removem as 2 duplicatas (CTL-005 e CTL-019)
- Consultas com GROUP BY, HAVING, datas, JOIN, ROW_NUMBER e subconsulta
- Testes de qualidade: duplicatas, campos vazios e contradição entre status e data de conclusão

**3. Power BI**
- Medidas DAX e dashboard com as páginas Visão geral e Pendências
- Fonte trocada da planilha para o MySQL, mantendo os mesmos números
- Teste de ponta a ponta: um registro alterado no banco apareceu no dashboard após atualizar, e depois foi desfeito

**4. Controle de acesso**
- Usuário `powerbi_leitura`, com permissão de leitura em uma única view
- Teste do controle, com evidência guardada

## Números de conferência

| Indicador | Excel (62 linhas) | MySQL e Power BI (60 controles) |
|---|---:|---:|
| Total | 62 | 60 |
| Atrasados | 15 | 15 |
| Sem evidência | 20 | 20 |
| Risco Alto ou Crítico | 30 | 29 |
| Urgentes (Crítico e Atrasado) | 7 | 7 |
| Concluídos no prazo | não calculado | 80% (12 de 15) |

A diferença entre as colunas vem das 2 linhas duplicadas.

**Vencidos** depende do dia da consulta: eram 42 em 21/12/2026 e 43 em 22/12/2026, sem nenhuma mudança nos dados. Por isso o dashboard mostra a data de atualização.

## O que a análise mostrou

- **O status não acompanha o prazo.** Em 22/12/2026, 43 controles estavam vencidos, mas só 15 tinham o status "Atrasado".
- **Os atrasos se concentram em duas categorias.** Todos os 15 são de Financeiro (8) ou Ativos (7).
- **Os 7 controles urgentes são todos de Ativos.**
- **Um controle está sem dono:** o CTL-030, que é Crítico e está Atrasado.

## Teste do controle de acesso (22/12/2026)

| Ação com o usuário `powerbi_leitura` | Resultado |
|---|---|
| Ler a view do dashboard | permitido |
| Ler a tabela bruta | bloqueado, erro 1142 |
| Alterar um registro | bloqueado, erro 1142 |
| Apagar a view | bloqueado, erro 1142 |

Evidência: [03-sql/evidencia-teste-acesso-powerbi-leitura.png](03-sql/evidencia-teste-acesso-powerbi-leitura.png)

## Arquivos

| Pasta | Arquivo | Conteúdo |
|---|---|---|
| `01-excel` | `planilha-base-controles-grc.xlsx` | dado bruto |
| | `planilha-final-controles-grc.xlsx` | planilha tratada, com indicadores e dinâmicas |
| `02-powerbi` | `controles-grc-mysql.pbix` | **versão atual**, lê do MySQL |
| | `controles-grc.pbix` | versão anterior, lia da planilha |
| | `fonte-mysql.m` | consulta do Power Query que liga ao MySQL |
| | `dashboard-visao-geral.png`, `dashboard-pendencias.png` | prints da versão atual |
| | `dashboard-versao-1.jpg` | print da primeira versão, para comparar a evolução |
| `03-sql` | `controles-grc-mysql.sql` | cria o banco, as tabelas e as views |
| | `controle-de-acesso.sql` | cria e testa o usuário só de leitura |
| | `exercicios-sql-controles-grc.sql` | exercícios e gabarito |
| | `resumo-funcoes-sql.pdf` | resumo dos comandos estudados |
| | `controles-grc.sql`, `controles-grc.db` | primeira versão, em SQLite |

## Como reproduzir

1. Instale o MySQL 8.0 e rode `03-sql/controles-grc-mysql.sql`.
2. Em `03-sql/controle-de-acesso.sql`, troque a senha de exemplo e rode o Passo 1.
3. Instale o MySQL Connector/NET 8.0.32. Há relatos de que o Power BI não reconhece as versões 9.x.
4. Abra `02-powerbi/controles-grc-mysql.pbix`, informe o usuário `powerbi_leitura` e clique em Atualizar.
