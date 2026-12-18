-- =========================================================================
-- ARQUIVO: script-dql.sql
-- BANCO DE DADOS: amor_e_arte
-- PROJETO: Loja de Artesanato Amor & Arte
--
-- OBJETIVO:
-- Executar consultas de investigação prévia (antes de UPDATE e DELETE)
-- para garantir integridade e exatidão das chaves primárias, além de
-- gerar relatórios gerenciais para tomada de decisão após o saneamento.
-- =========================================================================

USE amor_e_arte;


-- =========================================================================
-- INVESTIGAÇÃO PARA SANEAMENTO (UPDATES)
--
-- Consultas executadas sobre a base povoada (após o ALTER TABLE da Etapa 1)
-- para descobrir as chaves primárias exatas de 8 registros distintos
-- distribuídos em 3 tabelas (cliente, produto e venda).
-- =========================================================================

-- 1. Localizar clientes com telefones desatualizados na base cadastral
--    (Tabela: cliente | 2 registros)
SELECT
    id_cliente,
    cpf,
    nome,
    telefone
FROM cliente
WHERE nome IN ('Ana Silva', 'Carla Souza')
ORDER BY id_cliente;

-- Resultado encontrado:
-- +------------+----------------+-------------+-----------------+
-- | id_cliente | cpf            | nome        | telefone        |
-- +------------+----------------+-------------+-----------------+
-- |          1 | 111.222.333-01 | Ana Silva   | (11) 98765-4321 |
-- |          3 | 333.444.555-03 | Carla Souza | (31) 96543-2109 |
-- +------------+----------------+-------------+-----------------+


-- 2. Localizar produtos que precisam de reajuste de preço/estoque,
--    ampliação de descrição (VARCHAR(150)) ou inativação no catálogo
--    (Tabela: produto | 3 registros)
SELECT
    id_produto,
    nome_produto,
    preco_base,
    qtd_estoque,
    ativo
FROM produto
WHERE nome_produto LIKE '%Vaso%'
   OR nome_produto LIKE '%Tela%'
   OR nome_produto LIKE '%Kit de Fios%'
ORDER BY id_produto;

-- Resultado encontrado:
-- +------------+-----------------------------------+------------+-------------+-------+
-- | id_produto | nome_produto                      | preco_base | qtd_estoque | ativo |
-- +------------+-----------------------------------+------------+-------------+-------+
-- |          1 | Vaso de Cerâmica Pintado à Mão    |      75.00 |          15 | S     |
-- |          3 | Tela Paisagem do Sertão 40x60     |     250.00 |           5 | S     |
-- |          5 | Kit de Fios de Algodão Multicores |      45.00 |          30 | S     |
-- +------------+-----------------------------------+------------+-------------+-------+


-- 3. Localizar vendas iniciais que ainda estão com os valores DEFAULT nas
--    novas colunas (canal_venda e observacao) e precisam de classificação
--    (Tabela: venda | 3 registros)
SELECT
    id_venda,
    data_venda,
    valor_total,
    status_venda,
    id_cliente,
    canal_venda,
    observacao
FROM venda
WHERE data_venda BETWEEN '2026-03-05 00:00:00' AND '2026-03-08 23:59:59'
  AND valor_total >= 180.00
ORDER BY id_venda;

-- Resultado encontrado:
-- +----------+---------------------+-------------+--------------+------------+-------------+-----------------+
-- | id_venda | data_venda          | valor_total | status_venda | id_cliente | canal_venda | observacao      |
-- +----------+---------------------+-------------+--------------+------------+-------------+-----------------+
-- |      101 | 2026-03-05 10:30:00 |      270.00 | Concluída    |          1 | Loja Física | Sem observações |
-- |      102 | 2026-03-06 14:20:00 |      250.00 | Concluída    |          1 | Loja Física | Sem observações |
-- |      104 | 2026-03-08 11:15:00 |      180.00 | Concluída    |          3 | Loja Física | Sem observações |
-- +----------+---------------------+-------------+--------------+------------+-------------+-----------------+


-- =========================================================================
-- INVESTIGAÇÃO PARA EXPURGO (DELETES)
--
-- Auditoria identificou uma operação de teste registrada indevidamente em
-- produção no dia 2026-03-09 (valor_total = 90.00). Antes do expurgo,
-- investigamos a venda e todas as suas dependências em tabelas filhas.
--
-- Ordem obrigatória de exclusão para preservar a integridade referencial
-- (filhas antes da tabela pai):
--   1º) item_venda (WHERE id_venda = 105 AND id_produto = 5)
--   2º) pagamento  (WHERE id_pagamento = 5)
--   3º) venda      (WHERE id_venda = 105)
-- Total de registros auditados para exclusão: 3 registros.
-- =========================================================================

-- 1. Localizar a venda de teste esquecida em produção (tabela pai)
SELECT
    id_venda,
    data_venda,
    valor_total,
    status_venda,
    id_cliente
FROM venda
WHERE data_venda >= '2026-03-09 00:00:00'
  AND valor_total = 90.00;

-- Resultado encontrado:
-- +----------+---------------------+-------------+--------------+------------+
-- | id_venda | data_venda          | valor_total | status_venda | id_cliente |
-- +----------+---------------------+-------------+--------------+------------+
-- |      105 | 2026-03-09 15:00:00 |       90.00 | Concluída    |          4 |
-- +----------+---------------------+-------------+--------------+------------+


-- 2. Verificar dependências na tabela filha item_venda
SELECT
    id_venda,
    id_produto,
    quantidade_vendida,
    preco_praticado,
    desconto_item
FROM item_venda
WHERE id_venda = 105;

-- Resultado encontrado:
-- +----------+------------+--------------------+-----------------+---------------+
-- | id_venda | id_produto | quantidade_vendida | preco_praticado | desconto_item |
-- +----------+------------+--------------------+-----------------+---------------+
-- |      105 |          5 |                  2 |           45.00 |          0.00 |
-- +----------+------------+--------------------+-----------------+---------------+


-- 3. Verificar dependências na tabela filha pagamento
SELECT
    id_pagamento,
    id_venda,
    forma_pagamento,
    valor_pago,
    data_pagamento
FROM pagamento
WHERE id_venda = 105;

-- Resultado encontrado:
-- +--------------+----------+-----------------+------------+---------------------+
-- | id_pagamento | id_venda | forma_pagamento | valor_pago | data_pagamento      |
-- +--------------+----------+-----------------+------------+---------------------+
-- |            5 |      105 | Dinheiro        |      90.00 | 2026-03-09 15:01:00 |
-- +--------------+----------+-----------------+------------+---------------------+


-- =========================================================================
-- ETAPA 3 — RELATÓRIOS GERENCIAIS E ANÁLISES CRUZADAS
--
-- Painel analítico executado APÓS o saneamento da base (8 UPDATEs e
-- 3 DELETEs no script-dml.sql).
-- =========================================================================

-- -------------------------------------------------------------------------
-- 3.1. RELATÓRIO DE CRUZAMENTO COMPLETO (INNER JOIN + ORDER BY)
--
-- Pergunta de negócio:
-- Qual foi o histórico detalhado das vendas válidas da loja, exibindo o
-- cliente comprador, canal de venda, produtos adquiridos, valores por item
-- e valor total da venda, priorizando as vendas mais recentes e de maior
-- valor?
-- -------------------------------------------------------------------------

SELECT
    c.nome AS cliente,
    v.id_venda,
    v.data_venda,
    v.canal_venda,
    p.nome_produto AS produto,
    iv.quantidade_vendida,
    iv.preco_praticado,
    (iv.quantidade_vendida * iv.preco_praticado - iv.desconto_item) AS subtotal_item,
    v.valor_total AS total_venda
FROM cliente c
INNER JOIN venda v
    ON c.id_cliente = v.id_cliente
INNER JOIN item_venda iv
    ON v.id_venda = iv.id_venda
INNER JOIN produto p
    ON iv.id_produto = p.id_produto
ORDER BY
    v.data_venda DESC,
    v.valor_total DESC,
    p.nome_produto ASC;

-- Resultado encontrado:
-- +----------------+----------+---------------------+-------------+-------------------------------------------------------------------------------------------------------------------+--------------------+-----------------+---------------+-------------+
-- | cliente        | id_venda | data_venda          | canal_venda | produto                                                                                                           | quantidade_vendida | preco_praticado | subtotal_item | total_venda |
-- +----------------+----------+---------------------+-------------+-------------------------------------------------------------------------------------------------------------------+--------------------+-----------------+---------------+-------------+
-- | Carla Souza    |      104 | 2026-03-08 11:15:00 | Site        | Carranca Esculpida em Madeira                                                                                     |                  1 |          180.00 |        180.00 |      180.00 |
-- | Bruno Oliveira |      103 | 2026-03-07 16:45:00 | Loja Física | Toalha de Mesa em Crochê                                                                                          |                  1 |          120.00 |        120.00 |      120.00 |
-- | Ana Silva      |      102 | 2026-03-06 14:20:00 | Instagram   | Quadro Tela Paisagem do Sertão Nordestino 40x60cm Pintado à Mão em Tinta Acrílica sobre Tecido de Linho Artesanal |                  1 |          250.00 |        250.00 |      250.00 |
-- | Ana Silva      |      101 | 2026-03-05 10:30:00 | WhatsApp    | Toalha de Mesa em Crochê                                                                                          |                  1 |          120.00 |        120.00 |      270.00 |
-- | Ana Silva      |      101 | 2026-03-05 10:30:00 | WhatsApp    | Vaso de Cerâmica Pintado à Mão                                                                                    |                  2 |           75.00 |        150.00 |      270.00 |
-- +----------------+----------+---------------------+-------------+-------------------------------------------------------------------------------------------------------------------+--------------------+-----------------+---------------+-------------+


-- -------------------------------------------------------------------------
-- 3.2. RELATÓRIO DE OCIOSIDADE OU PENDÊNCIAS (LEFT JOIN + WHERE ... IS NULL)
--
-- Pergunta de negócio:
-- Quais clientes cadastrados no sistema não possuem nenhuma venda válida
-- registrada após o saneamento da base (incluindo clientes sem compras ou
-- que tiveram apenas registro de teste expurgado)?
-- -------------------------------------------------------------------------

SELECT
    c.id_cliente,
    c.nome,
    c.telefone,
    COALESCE(ce.email, 'Não cadastrado') AS email_principal,
    c.data_cadastro
FROM cliente c
LEFT JOIN cliente_email ce
    ON c.id_cliente = ce.id_cliente
   AND ce.principal = 'S'
LEFT JOIN venda v
    ON c.id_cliente = v.id_cliente
LEFT JOIN item_venda iv
    ON v.id_venda = iv.id_venda
WHERE v.id_venda IS NULL
ORDER BY
    c.nome ASC,
    c.data_cadastro ASC;

-- Resultado encontrado:
-- +------------+----------------+-----------------+--------------------------+---------------+
-- | id_cliente | nome           | telefone        | email_principal          | data_cadastro |
-- +------------+----------------+-----------------+--------------------------+---------------+
-- |          4 | Diego Ferreira | (41) 95432-1098 | diego.ferreira@email.com | 2026-03-03    |
-- |          5 | Elena Santos   | (51) 94321-0987 | Não cadastrado           | 2026-03-04    |
-- +------------+----------------+-----------------+--------------------------+---------------+


-- -------------------------------------------------------------------------
-- 3.3. RELATÓRIO DE INDICADORES E AGRUPAMENTO (INNER JOIN + GROUP BY)
--
-- Pergunta de negócio:
-- Qual é o desempenho comercial por categoria de produto considerando
-- quantidade de vendas distintas, total de unidades vendidas, faturamento
-- líquido, preço médio praticado e maior valor unitário vendido?
-- -------------------------------------------------------------------------

SELECT
    cat.nome_categoria AS categoria,
    COUNT(DISTINCT v.id_venda) AS total_vendas,
    SUM(iv.quantidade_vendida) AS unidades_vendidas,
    SUM(iv.quantidade_vendida * iv.preco_praticado - iv.desconto_item) AS faturamento_total,
    ROUND(AVG(iv.preco_praticado), 2) AS preco_medio_praticado,
    MAX(iv.preco_praticado) AS maior_preco_item
FROM categoria cat
INNER JOIN produto p
    ON cat.id_categoria = p.id_categoria
INNER JOIN item_venda iv
    ON p.id_produto = iv.id_produto
INNER JOIN venda v
    ON iv.id_venda = v.id_venda
GROUP BY
    cat.id_categoria,
    cat.nome_categoria
ORDER BY
    faturamento_total DESC,
    unidades_vendidas DESC;

-- Resultado encontrado:
-- +-----------------------+--------------+-------------------+-------------------+-----------------------+------------------+
-- | categoria             | total_vendas | unidades_vendidas | faturamento_total | preco_medio_praticado | maior_preco_item |
-- +-----------------------+--------------+-------------------+-------------------+-----------------------+------------------+
-- | Pintura em Tela       |            1 |                 1 |            250.00 |                250.00 |           250.00 |
-- | Bordados e Crochê     |            2 |                 2 |            240.00 |                120.00 |           120.00 |
-- | Esculturas em Madeira |            1 |                 1 |            180.00 |                180.00 |           180.00 |
-- | Cerâmica e Argila     |            1 |                 2 |            150.00 |                 75.00 |            75.00 |
-- +-----------------------+--------------+-------------------+-------------------+-----------------------+------------------+
