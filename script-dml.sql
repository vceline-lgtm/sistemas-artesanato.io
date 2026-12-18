
-- =========================================================================
-- ARQUIVO: script-dml.sql
-- BANCO DE DADOS: amor_e_arte
-- PROJETO: Loja de Artesanato Amor & Arte
--
-- OBJETIVO:
-- Realizar o povoamento do banco de dados por meio de comandos INSERT.
--
-- A narrativa apresenta a implantação da loja, o cadastro dos fornecedores,
-- a organização do catálogo, o cadastro dos clientes e o registro das
-- primeiras vendas e pagamentos.
--
-- REQUISITO:
-- Pelo menos cinco registros em cada uma das oito tabelas.
-- =========================================================================

USE amor_e_arte;


-- =========================================================================
-- CENÁRIO 1 — HOMOLOGAÇÃO DOS FORNECEDORES
--
-- A loja Amor & Arte inicia suas atividades cadastrando fornecedores
-- de matérias-primas, tecidos, tintas e produtos artesanais.
-- =========================================================================

INSERT INTO fornecedor
(id_fornecedor, cnpj, nome_fantasia, telefone, cidade_uf)
VALUES
(1, '12.345.678/0001-90', 'Armarinho & Fios Brasil', '(11) 3322-1100', 'São Paulo/SP'),
(2, '98.765.432/0001-10', 'Cerâmicas & Argilas do Sertão', '(81) 3456-7890', 'Caruaru/PE'),
(3, '45.678.901/0001-23', 'Tintas & Telas Belas Artes', '(21) 2509-4321', 'Rio de Janeiro/RJ'),
(4, '33.444.555/0001-66', 'Madeiras Esculpidas Nordeste', '(71) 3241-8899', 'Salvador/BA'),
(5, '55.666.777/0001-44', 'Tecidos & Bordados Artesanais', '(31) 3123-4567', 'Belo Horizonte/MG');


-- =========================================================================
-- CENÁRIO 2 — ORGANIZAÇÃO DAS CATEGORIAS
--
-- Após o cadastro dos fornecedores, a loja organiza seu catálogo
-- em categorias para facilitar a localização dos produtos.
-- =========================================================================

INSERT INTO categoria
(id_categoria, nome_categoria, descricao, desconto_padrao)
VALUES
(1, 'Cerâmica e Argila', 'Peças utilitárias e decorativas moldadas à mão', 0.00),
(2, 'Bordados e Crochê', 'Toalhas, mantas e artigos confeccionados em fios', 5.00),
(3, 'Pintura em Tela', 'Quadros e artes visuais em tinta acrílica e óleo', 0.00),
(4, 'Esculturas em Madeira', 'Artesanatos entalhados em madeira', 10.00),
(5, 'Insumos e Armarinho', 'Linhas, agulhas, pincéis e materiais artesanais', 0.00);


-- =========================================================================
-- CENÁRIO 3 — CADASTRO DOS PRODUTOS E FORMAÇÃO DO ESTOQUE INICIAL
--
-- A loja cadastra os primeiros produtos disponíveis para comercialização.
-- Cada produto é associado a uma categoria e a um fornecedor.
-- =========================================================================

INSERT INTO produto
(id_produto, nome_produto, preco_base, qtd_estoque,
 id_categoria, id_fornecedor)
VALUES
(1, 'Vaso de Cerâmica Pintado à Mão', 75.00, 15, 1, 2),
(2, 'Toalha de Mesa em Crochê', 120.00, 10, 2, 1),
(3, 'Tela Paisagem do Sertão 40x60', 250.00, 5, 3, 3),
(4, 'Carranca Esculpida em Madeira', 180.00, 8, 4, 4),
(5, 'Kit de Fios de Algodão Multicores', 45.00, 30, 5, 5);


-- =========================================================================
-- CENÁRIO 4 — CADASTRO DOS PRIMEIROS CLIENTES
--
-- Com a loja organizada, são cadastrados os primeiros consumidores.
-- Cada cliente recebe um identificador próprio e possui CPF único.
-- =========================================================================

INSERT INTO cliente
(id_cliente, cpf, nome, telefone, data_cadastro)
VALUES
(1, '111.222.333-01', 'Ana Silva', '(11) 98765-4321', '2026-03-01'),
(2, '222.333.444-02', 'Bruno Oliveira', '(21) 97654-3210', '2026-03-01'),
(3, '333.444.555-03', 'Carla Souza', '(31) 96543-2109', '2026-03-02'),
(4, '444.555.666-04', 'Diego Ferreira', '(41) 95432-1098', '2026-03-03'),
(5, '555.666.777-05', 'Elena Santos', '(51) 94321-0987', '2026-03-04');


-- =========================================================================
-- CENÁRIO 5 — REGISTRO DOS E-MAILS DOS CLIENTES
--
-- A loja registra os endereços eletrônicos dos clientes.
-- A tabela cliente_email permite armazenar mais de um e-mail para
-- o mesmo cliente, sem repetir informações em uma única célula.
-- =========================================================================

INSERT INTO cliente_email
(id_cliente, email, tipo_email, principal)
VALUES
(1, 'ana.silva@email.com', 'Pessoal', 'S'),
(1, 'ana.atelier@email.com', 'Trabalho', 'N'),
(2, 'bruno.oliveira@email.com', 'Pessoal', 'S'),
(3, 'carla.souza@email.com', 'Pessoal', 'S'),
(4, 'diego.ferreira@email.com', 'Trabalho', 'S');


-- =========================================================================
-- CENÁRIO 6 — REGISTRO DAS PRIMEIRAS VENDAS
--
-- Os clientes começam a realizar compras na loja.
-- Cada venda é associada a um cliente por meio da chave estrangeira
-- id_cliente.
-- =========================================================================

INSERT INTO venda
(id_venda, data_venda, valor_total, status_venda, id_cliente)
VALUES
(101, '2026-03-05 10:30:00', 270.00, 'Concluída', 1),
(102, '2026-03-06 14:20:00', 250.00, 'Concluída', 1),
(103, '2026-03-07 16:45:00', 120.00, 'Concluída', 2),
(104, '2026-03-08 11:15:00', 180.00, 'Concluída', 3),
(105, '2026-03-09 15:00:00', 90.00, 'Concluída', 4);


-- =========================================================================
-- CENÁRIO 7 — DETALHAMENTO DOS ITENS DAS VENDAS
--
-- A loja registra os produtos que compõem cada venda.
--
-- A tabela item_venda representa o relacionamento muitos para muitos
-- entre venda e produto.
--
-- A venda 101 possui dois produtos diferentes:
-- - Dois vasos de cerâmica: R$ 150,00;
-- - Uma toalha de crochê: R$ 120,00.
-- Total: R$ 270,00.
--
-- As demais vendas também possuem itens correspondentes aos seus
-- respectivos valores totais.
-- =========================================================================

INSERT INTO item_venda
(id_venda, id_produto, quantidade_vendida,
 preco_praticado, desconto_item)
VALUES
(101, 1, 2, 75.00, 0.00),
(101, 2, 1, 120.00, 0.00),
(102, 3, 1, 250.00, 0.00),
(103, 2, 1, 120.00, 0.00),
(104, 4, 1, 180.00, 0.00),
(105, 5, 2, 45.00, 0.00);


-- =========================================================================
-- CENÁRIO 8 — REGISTRO DOS PAGAMENTOS
--
-- Após o registro das vendas e de seus respectivos itens, a loja
-- registra os pagamentos realizados pelos clientes.
--
-- Cada pagamento está associado a uma venda existente.
-- =========================================================================

INSERT INTO pagamento
(id_pagamento, forma_pagamento, valor_pago, data_pagamento, id_venda)
VALUES
(1, 'Pix', 270.00, '2026-03-05 10:32:00', 101),
(2, 'Cartão de Crédito', 250.00, '2026-03-06 14:22:00', 102),
(3, 'Cartão de Débito', 120.00, '2026-03-07 16:46:00', 103),
(4, 'Pix', 180.00, '2026-03-08 11:16:00', 104),
(5, 'Dinheiro', 90.00, '2026-03-09 15:01:00', 105);


-- =========================================================================
-- CENÁRIO 9 — AUDITORIA E ATUALIZAÇÃO CADASTRAL/OPERACIONAL
--
-- Após a execução das consultas investigativas no script-dql.sql
-- (seção INVESTIGAÇÃO PARA SANEAMENTO), aplicam-se 8 atualizações em
-- registros distintos distribuídos em 3 tabelas (cliente, produto e venda),
-- utilizando obrigatoriamente as chaves primárias identificadas.
-- =========================================================================

-- 1 e 2. Atualização cadastral de telefones na tabela cliente
UPDATE cliente
SET telefone = '(11) 99123-4567'
WHERE id_cliente = 1;

UPDATE cliente
SET telefone = '(31) 98844-2211'
WHERE id_cliente = 3;

-- 3, 4 e 5. Saneamento do catálogo de produtos (reajuste, ampliação do
-- nome após alteração para VARCHAR(150) e inativação via coluna ativo)
UPDATE produto
SET preco_base = 82.00,
    qtd_estoque = 20
WHERE id_produto = 1;

UPDATE produto
SET nome_produto = 'Quadro Tela Paisagem do Sertão Nordestino 40x60cm Pintado à Mão em Tinta Acrílica sobre Tecido de Linho Artesanal'
WHERE id_produto = 3;

UPDATE produto
SET ativo = 'N',
    qtd_estoque = 0
WHERE id_produto = 5;

-- 6, 7 e 8. Preenchimento das novas colunas canal_venda e observacao
-- na tabela venda conforme histórico operacional auditado
UPDATE venda
SET canal_venda = 'WhatsApp',
    observacao = 'Pedido personalizado com entrega agendada para o mesmo dia.'
WHERE id_venda = 101;

UPDATE venda
SET canal_venda = 'Instagram',
    observacao = 'Compra originada por campanha de divulgação de telas.'
WHERE id_venda = 102;

UPDATE venda
SET canal_venda = 'Site',
    observacao = 'Cliente solicitou embalagem especial para presente.'
WHERE id_venda = 104;


-- =========================================================================
-- CENÁRIO 10 — EXPURGO DE REGISTROS INVÁLIDOS
--
-- Remoção definitiva dos 3 registros auditados referentes à operação de
-- teste de venda 105 (identificada no script-dql.sql).
--
-- Ordem de exclusão respeitando a integridade referencial (filhas -> pai):
-- 1. item_venda (chave primária composta: id_venda = 105, id_produto = 5)
-- 2. pagamento (chave primária: id_pagamento = 5)
-- 3. venda (chave primária: id_venda = 105)
-- =========================================================================

-- 1. Remover dependência na tabela filha item_venda
DELETE FROM item_venda
WHERE id_venda = 105
  AND id_produto = 5;

-- 2. Remover dependência na tabela filha pagamento
DELETE FROM pagamento
WHERE id_pagamento = 5;

-- 3. Remover o registro pai na tabela venda
DELETE FROM venda
WHERE id_venda = 105;


-- =========================================================================
-- FIM DO SCRIPT DML
--
-- Povoamento inicial (Cenários 1 a 8):
-- 1. fornecedor: 5 registros;
-- 2. categoria: 5 registros;
-- 3. cliente: 5 registros;
-- 4. cliente_email: 5 registros;
-- 5. produto: 5 registros;
-- 6. venda: 5 registros;
-- 7. item_venda: 6 registros;
-- 8. pagamento: 5 registros.
--
-- Saneamento e expurgo pós-implantação (Cenários 9 e 10):
-- - 8 atualizações (UPDATE) distribuídas entre cliente, produto e venda;
-- - 3 exclusões (DELETE) em item_venda, pagamento e venda, respeitando
--   a ordem de integridade referencial.
-- =========================================================================
