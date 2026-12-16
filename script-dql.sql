# SCRIPT DQL — CONSULTAS, INVESTIGAÇÕES E RELATÓRIOS
# Projeto: Loja de Artesanato Amor & Arte

USE amor_e_arte;

-- =========================================================
-- PARTE 1 — INVESTIGAÇÃO PARA SANEAMENTO (UPDATES)
-- =========================================================

-- As consultas abaixo identificam registros que poderão
-- receber atualizações no script-dml.sql.
-- Os resultados reais deverão ser registrados nos comentários
-- após a execução das consultas.

-- 1. Investigação de clientes
SELECT id_cliente, nome, telefone
FROM cliente
WHERE id_cliente IN (1, 2, 3);

-- Resultado encontrado:
-- Preencher após executar a consulta.


-- 2. Investigação de produtos
SELECT id_produto, nome_produto, preco_base, qtd_estoque
FROM produto
WHERE id_produto IN (1, 2, 3);

-- Resultado encontrado:
-- Preencher após executar a consulta.


-- 3. Investigação de vendas
SELECT id_venda, data_venda, valor_total, status_venda
FROM venda
WHERE id_venda IN (101, 102);

-- Resultado encontrado:
-- Preencher após executar a consulta.


-- =========================================================
-- PARTE 2 — INVESTIGAÇÃO PARA EXPURGO (DELETES)
-- =========================================================

-- Antes de excluir qualquer registro, é necessário verificar
-- se existem registros relacionados em tabelas filhas.
-- As consultas abaixo investigam possíveis dependências.

-- 1. Verificar os itens relacionados à venda 105.
SELECT id_venda, id_produto, quantidade_vendida
FROM item_venda
WHERE id_venda = 105;

-- Resultado encontrado:
-- Preencher após executar a consulta.


-- 2. Verificar os pagamentos relacionados à venda 105.
SELECT id_pagamento, id_venda, forma_pagamento, valor_pago
FROM pagamento
WHERE id_venda = 105;

-- Resultado encontrado:
-- Preencher após executar a consulta.


-- 3. Verificar os e-mails relacionados ao cliente 5.
SELECT id_cliente, email
FROM cliente_email
WHERE id_cliente = 5;

-- Resultado encontrado:
-- Preencher após executar a consulta.


-- Observação:
-- Caso a venda 105 seja excluída, seus registros dependentes
-- em item_venda e pagamento deverão ser excluídos primeiro.
-- O cliente 5 só poderá ser excluído depois de verificar se
-- possui vendas relacionadas.


-- =========================================================
-- PARTE 3 — RELATÓRIOS GERENCIAIS
-- =========================================================

-- 3.1. RELATÓRIO DE VENDAS DETALHADAS
-- Pergunta de negócio:
-- Quais clientes realizaram compras e quais produtos foram
-- incluídos em cada venda?

SELECT
    c.nome AS cliente,
    v.id_venda,
    v.data_venda,
    p.nome_produto AS produto,
    iv.quantidade_vendida,
    iv.preco_praticado,
    v.valor_total
FROM cliente c
INNER JOIN venda v
    ON c.id_cliente = v.id_cliente
INNER JOIN item_venda iv
    ON v.id_venda = iv.id_venda
INNER JOIN produto p
    ON iv.id_produto = p.id_produto
ORDER BY
    v.data_venda DESC,
    v.valor_total DESC;

-- Resultado encontrado:
-- Preencher após executar a consulta.


-- 3.2. RELATÓRIO DE CLIENTES SEM VENDAS
-- Pergunta de negócio:
-- Quais clientes estão cadastrados, mas ainda não realizaram
-- nenhuma compra na loja?

SELECT
    c.id_cliente,
    c.nome,
    c.telefone
FROM cliente c
LEFT JOIN venda v
    ON c.id_cliente = v.id_cliente
LEFT JOIN item_venda iv
    ON v.id_venda = iv.id_venda
WHERE v.id_venda IS NULL
ORDER BY c.nome ASC;

-- Resultado encontrado:
-- Preencher após executar a consulta.


-- 3.3. RELATÓRIO DE DESEMPENHO POR CATEGORIA
-- Pergunta de negócio:
-- Quais categorias geram maior faturamento e maior volume
-- de produtos vendidos?

SELECT
    cat.nome_categoria AS categoria,
    COUNT(iv.id_produto) AS quantidade_de_itens,
    SUM(iv.quantidade_vendida) AS unidades_vendidas,
    SUM(iv.quantidade_vendida * iv.preco_praticado)
        AS faturamento_total,
    AVG(iv.preco_praticado) AS preco_medio
FROM categoria cat
INNER JOIN produto p
    ON cat.id_categoria = p.id_categoria
INNER JOIN item_venda iv
    ON p.id_produto = iv.id_produto
GROUP BY
    cat.id_categoria,
    cat.nome_categoria
ORDER BY
    faturamento_total DESC;

-- Resultado encontrado:
-- Preencher após executar a consulta.