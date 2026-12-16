
# Sistema de Gestão - Loja de Artesanato "Amor & Arte"

## 1. Descrição do Minimundo

Este projeto consiste no desenvolvimento de um banco de dados para a Loja de Artesanato Amor & Arte, um estabelecimento especializado na comercialização de produtos artesanais e suprimentos feitos à mão.

O sistema tem como objetivo organizar e automatizar o cadastro de clientes, o controle de estoque, a classificação dos produtos por categorias e o registro das vendas realizadas.

Além disso, permite armazenar os dados de contato dos clientes, incluindo a possibilidade de cadastrar mais de um endereço de e-mail para cada pessoa, e manter o histórico das compras efetuadas na loja.

## 2. Problema do Mundo Real a ser Resolvido

Atualmente, o controle de vendas e estoque de artigos artesanais pode ser realizado de forma manual ou descentralizada. Essa situação pode gerar problemas como:

* Inconsistência na quantidade de produtos disponíveis em estoque;
* Dificuldade no acompanhamento do histórico de compras dos clientes;
* Repetição desnecessária de informações cadastrais;
* Dificuldade na organização e localização dos produtos;
* Falta de controle sobre os valores praticados nas vendas de itens personalizados;
* Dificuldade no gerenciamento dos contatos dos clientes.

O banco de dados da Amor & Arte busca solucionar esses problemas por meio da centralização e organização das informações, garantindo maior controle sobre os produtos, clientes e transações comerciais.

## 3. Regras de Negócio e Processos Atendidos

### Cadastro de Clientes

Cada cliente é cadastrado no sistema com informações como CPF, nome, telefone e endereço.

O endereço é dividido em campos específicos, como logradouro, número, bairro, cidade, estado e CEP, facilitando a organização dos dados.

O CPF é único para cada cliente, evitando cadastros duplicados.

### Cadastro de E-mails

Um cliente pode possuir mais de um endereço de e-mail cadastrado.

Para evitar o armazenamento de vários e-mails em um único campo, os endereços são registrados separadamente na entidade ClienteEmail, que mantém o vínculo com o respectivo cliente.

### Realização de Vendas e Pedidos

Um cliente pode realizar diversas compras na loja ao longo do tempo.

Cada venda possui um identificador próprio, data e horário de realização, valor total e identificação do cliente responsável pela compra.

### Composição da Venda

Uma venda pode conter um ou mais produtos artesanais, e um mesmo produto pode estar presente em diferentes vendas.

Para representar essa relação, utiliza-se a entidade ItemVenda, responsável por registrar a quantidade adquirida e o preço unitário praticado no momento da compra.

### Organização do Catálogo de Produtos

Todos os produtos comercializados são classificados em categorias específicas, como:

* Cerâmica e Argila;
* Bordados e Crochê;
* Pintura em Tela;
* Esculturas em Madeira;
* Insumos e Armarinho.

Cada produto pertence a uma categoria, permitindo uma melhor organização do catálogo.

### Controle de Estoque

O sistema registra a quantidade disponível de cada produto, permitindo acompanhar o estoque da loja e auxiliar no controle dos materiais e artigos artesanais.

## 4. Estrutura do Banco de Dados

O modelo de dados da loja Amor & Arte é composto pelas seguintes entidades:

* **Cliente:** armazena os dados pessoais e de endereço dos consumidores.
* **ClienteEmail:** armazena os endereços de e-mail associados aos clientes.
* **Venda:** registra as transações comerciais realizadas.
* **Produto:** armazena os dados dos produtos e suas quantidades em estoque.
* **Categoria:** organiza os produtos de acordo com seus tipos.
* **ItemVenda:** registra os produtos que compõem cada venda, incluindo quantidade e preço praticado.

A modelagem utiliza chaves primárias e estrangeiras para estabelecer os relacionamentos entre as entidades e garantir a integridade dos dados.

Também são aplicados conceitos de normalização, como a Primeira, Segunda e Terceira Formas Normais (1FN, 2FN e 3FN), com o objetivo de reduzir redundâncias e evitar inconsistências no banco de dados.
