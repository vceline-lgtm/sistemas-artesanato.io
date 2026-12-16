
-- =========================================================================
-- AULA PRÁTICA: NORMALIZAÇÃO DE DADOS (1FN, 2FN E 3FN)
-- E MAPEAMENTO DER -> SQL
-- Contexto: Loja de Artesanato Amor & Arte
-- =========================================================================

-- ATENÇÃO:
-- Este script utiliza um banco de dados separado chamado AmorEArteDB.
-- O comando abaixo apaga esse banco caso ele já exista.
-- Não altera o banco principal amor_e_arte.

DROP DATABASE IF EXISTS AmorEArteDB;

-- Criação e seleção do banco de dados
CREATE DATABASE AmorEArteDB;
USE AmorEArteDB;

-- =========================================================================
-- CONCEITO DE NORMALIZAÇÃO DE DADOS
-- "A chave, toda a chave e nada além da chave!"
--
-- A normalização organiza os dados para evitar:
-- - Repetição desnecessária de informações;
-- - Inconsistências durante atualizações;
-- - Problemas na inserção e exclusão de registros.
--
-- Neste exercício, serão aplicadas:
-- 1FN: Atomicidade dos atributos;
-- 2FN: Eliminação de dependências parciais;
-- 3FN: Eliminação de dependências transitivas.
-- =========================================================================


-- =========================================================================
-- 1. TABELA CLIENTE (APLICANDO 1FN E 3FN)
--
-- CONCEITO DER INICIAL:
-- O Cliente possui:
-- - Atributo composto: Endereço;
-- - Atributo multivalorado: E-mail.
--
-- APLICAÇÃO DA 1ª FORMA NORMAL (1FN - ATOMICIDADE):
--
-- 1. O atributo composto Endereço foi dividido em campos menores:
--    logradouro, numero, bairro, cidade, uf e cep.
--
-- 2. O atributo multivalorado E-mail foi retirado da tabela Cliente
--    e colocado em uma tabela separada chamada ClienteEmail.
--
-- Dessa forma, cada campo armazena apenas um valor, evitando colunas
-- como email1, email2 ou vários e-mails na mesma célula.
--
-- APLICAÇÃO DA 3ª FORMA NORMAL (3FN):
--
-- Os dados pessoais do cliente ficam armazenados somente nesta tabela.
-- O nome e o CPF não precisam ser repetidos na tabela Venda.
-- A venda utiliza apenas a chave estrangeira idCliente para identificar
-- o cliente relacionado.
-- =========================================================================

CREATE TABLE Cliente (
    -- Chave Primária artificial (Surrogate Key)
    idCliente INT UNSIGNED NOT NULL PRIMARY KEY,

    -- Dados principais do cliente
    cpf VARCHAR(14) NOT NULL UNIQUE,
    nome VARCHAR(125) NOT NULL,
    telefone VARCHAR(20) NOT NULL,

    -- Atributo composto Endereço desmembrado (1FN)
    logradouro VARCHAR(150) NOT NULL,
    numero VARCHAR(10) NOT NULL,
    bairro VARCHAR(60) NOT NULL,
    cidade VARCHAR(60) NOT NULL,
    uf CHAR(2) NOT NULL,
    cep CHAR(8) NOT NULL
);


-- =========================================================================
-- 1.1 TABELA CLIENTE_EMAIL
-- SOLUÇÃO DA 1FN PARA O ATRIBUTO MULTIVALORADO
--
-- CONCEITO:
-- Um cliente da Amor & Arte pode possuir mais de um endereço de e-mail.
--
-- Para respeitar a 1FN, cada e-mail é armazenado em um registro separado.
--
-- O relacionamento é:
-- Cliente (1) -------- (N) ClienteEmail
--
-- A chave primária é composta por idCliente e email, permitindo que
-- um cliente tenha vários e-mails sem repetir o mesmo endereço de e-mail
-- para ele.
-- =========================================================================

CREATE TABLE ClienteEmail (
    idCliente INT UNSIGNED NOT NULL,
    email VARCHAR(100) NOT NULL,

    -- Chave Primária Composta
    PRIMARY KEY (idCliente, email),

    -- Chave Estrangeira
    CONSTRAINT fk_cliente_email
        FOREIGN KEY (idCliente)
        REFERENCES Cliente(idCliente)
        ON DELETE CASCADE
);


-- =========================================================================
-- 2. TABELA CATEGORIA E PRODUTO
--
-- CONCEITO:
-- Na loja Amor & Arte, os produtos são organizados em categorias,
-- como Cerâmica e Argila, Bordados e Crochê e Pintura em Tela.
--
-- Uma categoria pode possuir vários produtos, mas cada produto pertence
-- a uma categoria.
--
-- Relacionamento:
-- Categoria (1) -------- (N) Produto
--
-- A tabela Produto utiliza idCategoria como chave estrangeira.
-- =========================================================================

CREATE TABLE Categoria (
    idCategoria INT UNSIGNED NOT NULL PRIMARY KEY,
    nomeCategoria VARCHAR(50) NOT NULL
);

CREATE TABLE Produto (
    idProduto INT UNSIGNED NOT NULL PRIMARY KEY,
    nomeProduto VARCHAR(100) NOT NULL,
    precoUnitario DECIMAL(10,2) NOT NULL,
    qtdEstoque INT UNSIGNED NOT NULL DEFAULT 0,
    idCategoria INT UNSIGNED NOT NULL,

    CONSTRAINT fk_produto_categoria
        FOREIGN KEY (idCategoria)
        REFERENCES Categoria(idCategoria)
);


-- =========================================================================
-- 3. TABELA VENDA (APLICANDO A 3FN)
--
-- CONCEITO:
-- A tabela Venda registra as compras realizadas pelos clientes.
--
-- APLICAÇÃO DA 3ª FORMA NORMAL (3FN):
--
-- REGRA:
-- Nenhum atributo não-chave deve depender de outro atributo não-chave.
--
-- VIOLAÇÃO DA 3FN (O QUE NÃO FAZER):
--
-- VENDA (idVenda, dataVenda, idCliente, nomeCliente, cpfCliente)
--
-- PROBLEMA:
-- O nome e o CPF dependem do cliente identificado por idCliente,
-- e não diretamente da chave primária idVenda.
--
-- Isso criaria uma dependência transitiva e repetiria informações
-- que já estão armazenadas na tabela Cliente.
--
-- FORMA CORRETA (3FN APLICADA):
--
-- A tabela Venda armazena apenas idCliente como chave estrangeira.
-- Os dados do cliente são recuperados por meio de JOIN quando necessário.
-- =========================================================================

CREATE TABLE Venda (
    idVenda INT UNSIGNED NOT NULL PRIMARY KEY,
    dataVenda DATETIME NOT NULL,
    valorTotal DECIMAL(10,2) NOT NULL,

    -- Chave Estrangeira que identifica o cliente da venda
    idCliente INT UNSIGNED NOT NULL,

    CONSTRAINT fk_venda_cliente
        FOREIGN KEY (idCliente)
        REFERENCES Cliente(idCliente)
);


-- =========================================================================
-- 4. TABELA ITEM_VENDA (APLICANDO A 2FN)
--
-- CONCEITO:
-- Uma venda pode conter vários produtos e um produto pode aparecer
-- em várias vendas.
--
-- Portanto, existe um relacionamento N:M entre Venda e Produto.
--
-- Para representar esse relacionamento, foi criada a tabela ItemVenda.
--
-- A tabela possui:
-- - idVenda;
-- - idProduto;
-- - quantidadeVendida;
-- - precoPraticado.
--
-- APLICAÇÃO DA 2ª FORMA NORMAL (2FN):
--
-- REGRA:
-- Todos os atributos não-chave devem depender da totalidade da
-- chave primária composta.
--
-- VIOLAÇÃO DA 2FN (O QUE NÃO FAZER):
--
-- ITEM_VENDA (idVenda, idProduto, quantidadeVendida,
--             precoPraticado, nomeProduto)
--
-- PROBLEMA:
-- O nome do produto depende somente de idProduto, e não da combinação
-- de idVenda com idProduto.
--
-- FORMA CORRETA (2FN APLICADA):
--
-- O nome do produto permanece na tabela Produto.
-- A quantidade vendida e o preço praticado ficam em ItemVenda,
-- pois são informações relacionadas à combinação da venda com o produto.
--
-- A chave primária é composta por idVenda e idProduto.
-- =========================================================================

CREATE TABLE ItemVenda (
    idVenda INT UNSIGNED NOT NULL,
    idProduto INT UNSIGNED NOT NULL,
    quantidadeVendida INT UNSIGNED NOT NULL,
    precoPraticado DECIMAL(10,2) NOT NULL,

    -- Chave Primária Composta
    PRIMARY KEY (idVenda, idProduto),

    -- Chaves Estrangeiras
    CONSTRAINT fk_item_venda
        FOREIGN KEY (idVenda)
        REFERENCES Venda(idVenda),

    CONSTRAINT fk_item_produto
        FOREIGN KEY (idProduto)
        REFERENCES Produto(idProduto)
);


-- =========================================================================
-- 5. INSERÇÃO DE DADOS (DML)
-- POVOAMENTO DO BANCO DE DADOS AMOR & ARTE
-- =========================================================================


-- -------------------------------------------------------------------------
-- Inserindo Clientes
--
-- Os dados de endereço estão separados em campos atômicos,
-- demonstrando a aplicação da 1FN.
-- -------------------------------------------------------------------------

INSERT INTO Cliente
(idCliente, cpf, nome, telefone, logradouro, numero,
 bairro, cidade, uf, cep)
VALUES
(1, '111.222.333-01', 'Ana Silva', '(11) 98765-4321',
 'Rua das Flores', '120', 'Centro', 'São Paulo', 'SP', '01001000'),

(2, '222.333.444-02', 'Bruno Oliveira', '(21) 97654-3210',
 'Avenida Paulista', '1500', 'Bela Vista', 'São Paulo', 'SP', '01310100'),

(3, '333.444.555-03', 'Carla Souza', '(31) 96543-2109',
 'Rua Brasil', '45', 'Jardins', 'Campinas', 'SP', '13010000');


-- -------------------------------------------------------------------------
-- Inserindo E-mails dos Clientes
--
-- Aplicação da 1FN:
-- Cada e-mail é registrado em uma linha separada.
-- A cliente Ana possui dois e-mails cadastrados.
-- A cliente Carla ainda não possui e-mail cadastrado.
-- -------------------------------------------------------------------------

INSERT INTO ClienteEmail (idCliente, email)
VALUES
(1, 'ana.silva@email.com'),
(1, 'ana.trabalho@email.com'),
(2, 'bruno.oliveira@email.com');


-- -------------------------------------------------------------------------
-- Inserindo Categorias de Artesanato
-- -------------------------------------------------------------------------

INSERT INTO Categoria (idCategoria, nomeCategoria)
VALUES
(1, 'Cerâmica e Argila'),
(2, 'Bordados e Crochê'),
(3, 'Pintura em Tela');


-- -------------------------------------------------------------------------
-- Inserindo Produtos Artesanais
--
-- Cada produto está associado a uma categoria por meio de idCategoria.
-- -------------------------------------------------------------------------

INSERT INTO Produto
(idProduto, nomeProduto, precoUnitario, qtdEstoque, idCategoria)
VALUES
(10, 'Vaso de Cerâmica Pintado à Mão', 75.00, 15, 1),
(20, 'Toalha de Mesa em Crochê', 120.00, 10, 2),
(30, 'Tela Paisagem do Sertão 40x60', 250.00, 5, 3);


-- -------------------------------------------------------------------------
-- Inserindo Vendas
--
-- Cada venda está associada a um cliente por meio de idCliente.
-- Os dados pessoais dos clientes não são repetidos nesta tabela,
-- mantendo a aplicação da 3FN.
-- -------------------------------------------------------------------------

INSERT INTO Venda (idVenda, dataVenda, valorTotal, idCliente)
VALUES
(101, '2026-03-01 10:30:00', 270.00, 1),
(102, '2026-03-02 14:20:00', 250.00, 1),
(103, '2026-03-05 16:45:00', 120.00, 2);


-- -------------------------------------------------------------------------
-- Inserindo Itens das Vendas
--
-- Aplicação da 2FN:
-- A quantidade e o preço praticado são registrados na tabela ItemVenda,
-- pois dependem da combinação entre a venda e o produto.
-- -------------------------------------------------------------------------

INSERT INTO ItemVenda
(idVenda, idProduto, quantidadeVendida, precoPraticado)
VALUES
(101, 10, 2, 75.00),   -- Venda 101: dois vasos de cerâmica
(101, 20, 1, 120.00),  -- Venda 101: uma toalha de crochê
(102, 30, 1, 250.00),  -- Venda 102: uma tela de pintura
(103, 20, 1, 120.00);  -- Venda 103: uma toalha de crochê


-- =========================================================================
-- 6. CONSULTAS DEMONSTRATIVAS DAS FORMAS NORMAIS (DQL)
-- =========================================================================


-- -------------------------------------------------------------------------
-- DEMONSTRAÇÃO DA 1FN
-- CONSULTANDO ATRIBUTOS MULTIVALORADOS POR MEIO DE JOIN
--
-- OBJETIVO:
-- Exibir os e-mails cadastrados para a cliente Ana Silva.
--
-- Como os e-mails foram separados em outra tabela, é necessário
-- utilizar JOIN para relacionar Cliente e ClienteEmail.
-- -------------------------------------------------------------------------

SELECT
    c.nome AS 'Cliente',
    c.cpf AS 'CPF',
    e.email AS 'E-mail Cadastrado'
FROM Cliente c
INNER JOIN ClienteEmail e
    ON c.idCliente = e.idCliente
WHERE c.idCliente = 1;


-- -------------------------------------------------------------------------
-- DEMONSTRAÇÃO DA 2FN E 3FN
-- RECONSTRUINDO INFORMAÇÕES POR MEIO DE JOIN
--
-- OBJETIVO:
-- Exibir os dados das vendas, dos clientes, dos produtos e das categorias.
--
-- Como não repetimos o nome do cliente na tabela Venda (3FN) e nem
-- o nome do produto na tabela ItemVenda (2FN), utilizamos JOIN para
-- recuperar essas informações.
-- -------------------------------------------------------------------------

SELECT
    v.idVenda AS 'Número da Venda',
    v.dataVenda AS 'Data e Hora',
    c.nome AS 'Cliente',
    p.nomeProduto AS 'Produto Artesanal',
    cat.nomeCategoria AS 'Categoria',
    i.quantidadeVendida AS 'Quantidade',
    i.precoPraticado AS 'Preço Unitário',
    (i.quantidadeVendida * i.precoPraticado) AS 'Subtotal'
FROM Venda v
INNER JOIN Cliente c
    ON v.idCliente = c.idCliente
INNER JOIN ItemVenda i
    ON v.idVenda = i.idVenda
INNER JOIN Produto p
    ON i.idProduto = p.idProduto
INNER JOIN Categoria cat
    ON p.idCategoria = cat.idCategoria
ORDER BY v.idVenda;


-- -------------------------------------------------------------------------
-- DEMONSTRAÇÃO COM FILTROS E AGREGAÇÃO
-- UTILIZANDO WHERE, GROUP BY, COUNT E SUM
--
-- OBJETIVO:
-- Exibir o total de vendas e o valor total gasto por cada cliente
-- na loja Amor & Arte.
--
-- COUNT conta a quantidade de vendas realizadas.
-- SUM soma os valores dos itens comprados.
-- GROUP BY agrupa os resultados por cliente.
-- -------------------------------------------------------------------------

SELECT
    c.nome AS 'Cliente',
    c.cpf AS 'CPF',
    COUNT(DISTINCT v.idVenda) AS 'Total de Vendas',
    SUM(i.quantidadeVendida * i.precoPraticado) AS 'Valor Total Gasto'
FROM Cliente c
INNER JOIN Venda v
    ON c.idCliente = v.idCliente
INNER JOIN ItemVenda i
    ON v.idVenda = i.idVenda
GROUP BY
    c.idCliente,
    c.nome,
    c.cpf
ORDER BY `Valor Total Gasto` DESC;


-- =========================================================================
-- FIM DO SCRIPT DE NORMALIZAÇÃO
-- BANCO DE DADOS: AmorEArteDB
-- =========================================================================
