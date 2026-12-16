
-- =========================================================================
-- ARQUIVO: script-ddl.sql
-- BANCO DE DADOS: amor_e_arte
-- PROJETO: Loja de Artesanato Amor & Arte
--
-- OBJETIVO:
-- Criar a estrutura do banco de dados, incluindo tabelas, atributos,
-- chaves primárias, chaves estrangeiras e restrições de integridade.
--
-- TOTAL DE TABELAS: 8
-- =========================================================================


-- =========================================================================
-- 1. CRIAÇÃO E SELEÇÃO DO BANCO DE DADOS
-- =========================================================================

CREATE DATABASE IF NOT EXISTS amor_e_arte;
USE amor_e_arte;


-- =========================================================================
-- 2. TABELA FORNECEDOR
--
-- Armazena os dados dos fornecedores responsáveis pelo fornecimento
-- de materiais e produtos comercializados pela loja.
-- =========================================================================

CREATE TABLE IF NOT EXISTS fornecedor (
    id_fornecedor INT AUTO_INCREMENT,
    cnpj VARCHAR(18) NOT NULL,
    nome_fantasia VARCHAR(100) NOT NULL,
    telefone VARCHAR(20) NOT NULL,
    cidade_uf VARCHAR(60) NOT NULL,

    CONSTRAINT pk_fornecedor
        PRIMARY KEY (id_fornecedor),

    CONSTRAINT uq_fornecedor_cnpj
        UNIQUE (cnpj)
) ENGINE=InnoDB;


-- =========================================================================
-- 3. TABELA CATEGORIA
--
-- Armazena as categorias utilizadas para organizar os produtos artesanais.
-- Cada categoria pode possuir vários produtos.
-- =========================================================================

CREATE TABLE IF NOT EXISTS categoria (
    id_categoria INT AUTO_INCREMENT,
    nome_categoria VARCHAR(50) NOT NULL,
    descricao VARCHAR(150) NOT NULL,
    desconto_padrao DECIMAL(5,2) NOT NULL DEFAULT 0.00,

    CONSTRAINT pk_categoria
        PRIMARY KEY (id_categoria),

    CONSTRAINT uq_categoria_nome
        UNIQUE (nome_categoria),

    CONSTRAINT chk_categoria_desconto
        CHECK (desconto_padrao >= 0 AND desconto_padrao <= 100)
) ENGINE=InnoDB;


-- =========================================================================
-- 4. TABELA CLIENTE
--
-- Armazena os dados pessoais dos clientes da loja.
-- O CPF é único para evitar cadastros duplicados.
-- =========================================================================

CREATE TABLE IF NOT EXISTS cliente (
    id_cliente INT AUTO_INCREMENT,
    cpf VARCHAR(14) NOT NULL,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(20) NOT NULL,
    data_cadastro DATE NOT NULL DEFAULT (CURRENT_DATE),

    CONSTRAINT pk_cliente
        PRIMARY KEY (id_cliente),

    CONSTRAINT uq_cliente_cpf
        UNIQUE (cpf)
) ENGINE=InnoDB;


-- =========================================================================
-- 5. TABELA CLIENTE_EMAIL
--
-- Armazena os endereços de e-mail dos clientes.
--
-- Um cliente pode possuir vários e-mails.
-- A tabela separada evita armazenar vários valores em um único campo,
-- respeitando o princípio de atomicidade da Primeira Forma Normal (1FN).
-- =========================================================================

CREATE TABLE IF NOT EXISTS cliente_email (
    id_cliente INT NOT NULL,
    email VARCHAR(100) NOT NULL,
    tipo_email VARCHAR(20) NOT NULL DEFAULT 'Pessoal',
    principal CHAR(1) NOT NULL DEFAULT 'S',

    CONSTRAINT pk_cliente_email
        PRIMARY KEY (id_cliente, email),

    CONSTRAINT fk_cliente_email_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente)
        ON DELETE CASCADE,

    CONSTRAINT chk_cliente_email_tipo
        CHECK (tipo_email IN ('Pessoal', 'Trabalho', 'Outro')),

    CONSTRAINT chk_cliente_email_principal
        CHECK (principal IN ('S', 'N'))
) ENGINE=InnoDB;


-- =========================================================================
-- 6. TABELA PRODUTO
--
-- Armazena os produtos artesanais e materiais disponíveis na loja.
--
-- Cada produto pertence a uma categoria e está associado a um fornecedor.
-- =========================================================================

CREATE TABLE IF NOT EXISTS produto (
    id_produto INT AUTO_INCREMENT,
    nome_produto VARCHAR(100) NOT NULL,
    preco_base DECIMAL(10,2) NOT NULL,
    qtd_estoque INT NOT NULL DEFAULT 0,
    id_categoria INT NOT NULL,
    id_fornecedor INT NOT NULL,

    CONSTRAINT pk_produto
        PRIMARY KEY (id_produto),

    CONSTRAINT chk_produto_preco
        CHECK (preco_base > 0),

    CONSTRAINT chk_produto_estoque
        CHECK (qtd_estoque >= 0),

    CONSTRAINT fk_produto_categoria
        FOREIGN KEY (id_categoria)
        REFERENCES categoria(id_categoria),

    CONSTRAINT fk_produto_fornecedor
        FOREIGN KEY (id_fornecedor)
        REFERENCES fornecedor(id_fornecedor)
) ENGINE=InnoDB;


-- =========================================================================
-- 7. TABELA VENDA
--
-- Registra as vendas realizadas pelos clientes.
--
-- Cada venda pertence a um único cliente, mas um cliente pode realizar
-- várias vendas ao longo do tempo.
-- =========================================================================

CREATE TABLE IF NOT EXISTS venda (
    id_venda INT AUTO_INCREMENT,
    data_venda DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor_total DECIMAL(10,2) NOT NULL,
    status_venda VARCHAR(20) NOT NULL DEFAULT 'Concluída',
    id_cliente INT NOT NULL,

    CONSTRAINT pk_venda
        PRIMARY KEY (id_venda),

    CONSTRAINT chk_venda_valor
        CHECK (valor_total >= 0),

    CONSTRAINT chk_venda_status
        CHECK (status_venda IN ('Pendente', 'Concluída', 'Cancelada')),

    CONSTRAINT fk_venda_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente)
) ENGINE=InnoDB;


-- =========================================================================
-- 8. TABELA ITEM_VENDA
--
-- Representa os produtos que compõem cada venda.
--
-- Resolve o relacionamento muitos para muitos (N:M) entre Venda e Produto.
--
-- A chave primária é composta por id_venda e id_produto.
-- =========================================================================

CREATE TABLE IF NOT EXISTS item_venda (
    id_venda INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade_vendida INT NOT NULL,
    preco_praticado DECIMAL(10,2) NOT NULL,
    desconto_item DECIMAL(10,2) NOT NULL DEFAULT 0.00,

    CONSTRAINT pk_item_venda
        PRIMARY KEY (id_venda, id_produto),

    CONSTRAINT chk_item_quantidade
        CHECK (quantidade_vendida > 0),

    CONSTRAINT chk_item_preco
        CHECK (preco_praticado > 0),

    CONSTRAINT chk_item_desconto
        CHECK (desconto_item >= 0),

    CONSTRAINT fk_item_venda_venda
        FOREIGN KEY (id_venda)
        REFERENCES venda(id_venda),

    CONSTRAINT fk_item_venda_produto
        FOREIGN KEY (id_produto)
        REFERENCES produto(id_produto)
) ENGINE=InnoDB;


-- =========================================================================
-- 9. TABELA PAGAMENTO
--
-- Armazena as informações dos pagamentos realizados pelos clientes.
--
-- Cada pagamento está relacionado a uma venda.
-- =========================================================================

CREATE TABLE IF NOT EXISTS pagamento (
    id_pagamento INT AUTO_INCREMENT,
    forma_pagamento VARCHAR(30) NOT NULL,
    valor_pago DECIMAL(10,2) NOT NULL,
    data_pagamento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_venda INT NOT NULL,

    CONSTRAINT pk_pagamento
        PRIMARY KEY (id_pagamento),

    CONSTRAINT chk_pagamento_forma
        CHECK (
            forma_pagamento IN (
                'Pix',
                'Cartão de Crédito',
                'Cartão de Débito',
                'Dinheiro',
                'Boleto'
            )
        ),

    CONSTRAINT chk_pagamento_valor
        CHECK (valor_pago > 0),

    CONSTRAINT fk_pagamento_venda
        FOREIGN KEY (id_venda)
        REFERENCES venda(id_venda)
) ENGINE=InnoDB;


-- =========================================================================
-- FIM DO SCRIPT DDL
--
-- Foram criadas oito tabelas:
-- 1. fornecedor
-- 2. categoria
-- 3. cliente
-- 4. cliente_email
-- 5. produto
-- 6. venda
-- 7. item_venda
-- 8. pagamento
-- =========================================================================
