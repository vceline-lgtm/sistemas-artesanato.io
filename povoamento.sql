
-- =========================================================================
-- ARQUIVO: Povoamento.sql
-- BANCO DE DADOS: amor_e_arte
-- PROJETO: Loja de Artesanato Amor & Arte
--
-- OBJETIVO:
-- Inserir dados nas tabelas do banco de dados, respeitando as chaves
-- primárias, chaves estrangeiras e relacionamentos existentes.
--
-- RELACIONAMENTO 1:N ESCOLHIDO:
-- Cliente (1) -------- (N) Venda
--
-- REGRA DO POVOAMENTO:
-- Clientes de 1 a 6 possuem pelo menos duas vendas cada.
-- Cliente 7 possui pelo menos quatro vendas.
-- Cliente 8 não possui vendas cadastradas.
-- =========================================================================

USE amor_e_arte;


-- =========================================================================
-- 1. CADASTRO DE CATEGORIAS
-- =========================================================================

INSERT INTO categoria (id_categoria, nome) VALUES
(1, 'Cerâmica e Argila'),
(2, 'Bordados e Crochê'),
(3, 'Pintura em Tela'),
(4, 'Esculturas em Madeira');


-- =========================================================================
-- 2. CADASTRO DE CLIENTES
--
-- São cadastrados oito clientes.
-- O CPF é informado somente com números, conforme o tipo VARCHAR(11)
-- definido na tabela cliente.
-- =========================================================================

INSERT INTO cliente
(id_cliente, nome, cpf, telefone, email)
VALUES
(1, 'Ana Silva', '12345678901', '11987654321', 'ana.silva@email.com'),
(2, 'Bruno Oliveira', '22233344402', '21976543210', 'bruno.oliveira@email.com'),
(3, 'Carla Souza', '33344455503', '31965432109', 'carla.souza@email.com'),
(4, 'Diego Ferreira', '44455566604', '41954321098', 'diego.ferreira@email.com'),
(5, 'Elena Santos', '55566677705', '51943210987', 'elena.santos@email.com'),
(6, 'Fernando Lima', '66677788806', '61932109876', 'fernando.lima@email.com'),
(7, 'Gabriela Costa', '77788899907', '71921098765', 'gabriela.costa@email.com'),
(8, 'Heitor Mendes', '88899900008', '81910987654', 'heitor.mendes@email.com');


-- =========================================================================
-- 3. CADASTRO DE PRODUTOS
--
-- Cada produto está relacionado a uma categoria por meio de id_categoria.
-- =========================================================================

INSERT INTO produto
(id_produto, nome, preco, qtd_estoque, id_categoria)
VALUES
(1, 'Vaso de Cerâmica Pintado à Mão', 75.00, 30, 1),
(2, 'Toalha de Mesa em Crochê', 120.00, 25, 2),
(3, 'Tela Paisagem do Sertão 40x60', 250.00, 15, 3),
(4, 'Carranca Esculpida em Madeira', 180.00, 20, 4),
(5, 'Kit de Fios de Algodão Multicores', 45.00, 40, 2);


-- =========================================================================
-- 4. REGISTRO DAS VENDAS
--
-- Relacionamento 1:N entre Cliente e Venda.
--
-- Cada venda possui um cliente identificado pela chave estrangeira
-- id_cliente.
--
-- Distribuição:
-- Cliente 1: duas vendas.
-- Cliente 2: duas vendas.
-- Cliente 3: duas vendas.
-- Cliente 4: duas vendas.
-- Cliente 5: duas vendas.
-- Cliente 6: duas vendas.
-- Cliente 7: quatro vendas.
-- Cliente 8: nenhuma venda.
--
-- Total: 16 vendas.
-- =========================================================================

INSERT INTO venda
(id_venda, data_venda, valor_total, id_cliente)
VALUES
-- Vendas do cliente 1
(1, '2026-03-01 09:00:00', 150.00, 1),
(2, '2026-03-03 10:30:00', 120.00, 1),

-- Vendas do cliente 2
(3, '2026-03-04 14:00:00', 250.00, 2),
(4, '2026-03-06 11:00:00', 45.00, 2),

-- Vendas do cliente 3
(5, '2026-03-07 15:30:00', 180.00, 3),
(6, '2026-03-09 16:00:00', 75.00, 3),

-- Vendas do cliente 4
(7, '2026-03-10 10:00:00', 120.00, 4),
(8, '2026-03-12 13:30:00', 250.00, 4),

-- Vendas do cliente 5
(9, '2026-03-13 09:45:00', 90.00, 5),
(10, '2026-03-15 14:20:00', 180.00, 5),

-- Vendas do cliente 6
(11, '2026-03-16 11:15:00', 120.00, 6),
(12, '2026-03-18 15:00:00', 75.00, 6),

-- Vendas do cliente 7
(13, '2026-03-19 10:30:00', 250.00, 7),
(14, '2026-03-20 13:00:00', 180.00, 7),
(15, '2026-03-21 16:00:00', 120.00, 7),
(16, '2026-03-22 09:30:00', 45.00, 7);


-- =========================================================================
-- 5. REGISTRO DOS ITENS DAS VENDAS
--
-- A tabela item_venda representa o relacionamento N:M entre Venda
-- e Produto.
--
-- Cada registro informa:
-- - A venda realizada;
-- - O produto adquirido;
-- - A quantidade vendida;
-- - O preço praticado no momento da compra.
--
-- IMPORTANTE:
-- Os nomes das colunas seguem exatamente o schema.sql:
-- quantidade e preco_praticado.
-- =========================================================================

INSERT INTO item_venda
(id_venda, id_produto, quantidade, preco_praticado)
VALUES
-- Itens da venda 1
(1, 1, 2, 75.00),

-- Itens da venda 2
(2, 2, 1, 120.00),

-- Itens da venda 3
(3, 3, 1, 250.00),

-- Itens da venda 4
(4, 5, 1, 45.00),

-- Itens da venda 5
(5, 4, 1, 180.00),

-- Itens da venda 6
(6, 1, 1, 75.00),

-- Itens da venda 7
(7, 2, 1, 120.00),

-- Itens da venda 8
(8, 3, 1, 250.00),

-- Itens da venda 9
(9, 5, 2, 45.00),

-- Itens da venda 10
(10, 4, 1, 180.00),

-- Itens da venda 11
(11, 2, 1, 120.00),

-- Itens da venda 12
(12, 1, 1, 75.00),

-- Itens da venda 13
(13, 3, 1, 250.00),

-- Itens da venda 14
(14, 4, 1, 180.00),

-- Itens da venda 15
(15, 2, 1, 120.00),

-- Itens da venda 16
(16, 5, 1, 45.00);


-- =========================================================================
-- 6. CONSULTAS PARA CONFERIR O POVOAMENTO
-- =========================================================================

-- -------------------------------------------------------------------------
-- CONSULTA 1:
-- Exibe todos os clientes cadastrados.
-- -------------------------------------------------------------------------

SELECT *
FROM cliente;


-- -------------------------------------------------------------------------
-- CONSULTA 2:
-- Exibe todas as vendas e os respectivos clientes.
-- -------------------------------------------------------------------------

SELECT
    v.id_venda,
    c.nome AS cliente,
    v.data_venda,
    v.valor_total
FROM venda v
INNER JOIN cliente c
    ON v.id_cliente = c.id_cliente
ORDER BY v.id_venda;


-- -------------------------------------------------------------------------
-- CONSULTA 3:
-- Conta quantas vendas cada cliente realizou.
--
-- O LEFT JOIN permite exibir também clientes sem vendas.
-- O resultado deve mostrar que o cliente 8 não possui vendas.
-- -------------------------------------------------------------------------

SELECT
    c.id_cliente,
    c.nome AS cliente,
    COUNT(v.id_venda) AS total_vendas
FROM cliente c
LEFT JOIN venda v
    ON c.id_cliente = v.id_cliente
GROUP BY c.id_cliente, c.nome
ORDER BY c.id_cliente;


-- -------------------------------------------------------------------------
-- CONSULTA 4:
-- Exibe os produtos, suas categorias e os itens vendidos.
-- -------------------------------------------------------------------------

SELECT
    iv.id_venda,
    p.nome AS produto,
    cat.nome AS categoria,
    iv.quantidade,
    iv.preco_praticado,
    (iv.quantidade * iv.preco_praticado) AS subtotal
FROM item_venda iv
INNER JOIN produto p
    ON iv.id_produto = p.id_produto
INNER JOIN categoria cat
    ON p.id_categoria = cat.id_categoria
ORDER BY iv.id_venda;


-- =========================================================================
-- FIM DO POVOAMENTO
-- BANCO DE DADOS: amor_e_arte
-- =========================================================================
