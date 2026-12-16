
# sistemas-artesanato.io

## Especificação do Modelo Entidade-Relacionamento (MER) - Amor & Arte

## 1. Entidades

* **Cliente**: Representa o consumidor que adquire as peças artesanais e os materiais comercializados pela loja. Armazena seus dados pessoais e de endereço.

* **ClienteEmail**: Representa os endereços de e-mail associados a cada cliente. Foi criada para permitir que um cliente possua mais de um e-mail cadastrado, sem armazenar vários valores em um único campo.

* **Venda**: Representa o registro de cada transação comercial ou pedido realizado na loja, contendo a data, o valor total e o cliente responsável pela compra.

* **Produto**: Representa os artigos artesanais e suprimentos disponíveis para comercialização, contendo informações como nome, preço e quantidade em estoque.

* **Categoria**: Representa a classificação e o agrupamento dos produtos, como "Cerâmica e Argila", "Bordados e Crochê" e "Pintura em Tela".

* **ItemVenda**: Representa os produtos que fazem parte de cada venda, registrando a quantidade adquirida e o preço praticado no momento da compra. Essa entidade resolve o relacionamento muitos para muitos entre Venda e Produto.

---

## 2. Relacionamentos e Cardinalidades

* **[Cliente] (1) <possui> (N) [ClienteEmail]**
  * Explicação: Um Cliente pode possuir vários endereços de e-mail cadastrados. Cada registro de ClienteEmail pertence a apenas um Cliente.

* **[Cliente] (1) <realiza> (N) [Venda]**
  * Explicação: Um Cliente pode realizar várias vendas na loja ao longo do tempo, mas cada Venda pertence a apenas um Cliente.

* **[Venda] (1) <possui> (N) [ItemVenda]**
  * Explicação: Uma Venda pode conter um ou vários itens. Cada ItemVenda está associado a apenas uma Venda.

* **[Produto] (1) <aparece em> (N) [ItemVenda]**
  * Explicação: Um Produto pode aparecer em vários itens de vendas diferentes. Cada ItemVenda corresponde a apenas um Produto.

* **[Categoria] (1) <classifica> (N) [Produto]**
  * Explicação: Uma Categoria pode classificar vários Produtos, enquanto cada Produto pertence a uma única Categoria.

* **Relacionamento entre Venda e Produto (N:M)**
  * Explicação: Uma Venda pode conter vários Produtos, e um mesmo Produto pode aparecer em várias Vendas. Esse relacionamento é representado pela entidade associativa ItemVenda, que armazena os atributos quantidadeVendida e precoPraticado.

---

## 3. Sugestão de Atributos

Os atributos abaixo representam as informações necessárias para o funcionamento do sistema da loja Amor & Arte.

### Cliente

* **`idCliente`** (Chave Primária - PK): Identificador único do cliente.
* `cpf`: CPF do cliente, utilizado como identificador único e com restrição UNIQUE.
* `nome`: Nome completo do cliente.
* `telefone`: Telefone de contato.
* `endereco`: Atributo composto, dividido nos seguintes atributos:
  * `logradouro`: Nome da rua ou avenida.
  * `numero`: Número do imóvel.
  * `bairro`: Bairro onde o cliente reside.
  * `cidade`: Cidade do cliente.
  * `uf`: Unidade federativa.
  * `cep`: Código de Endereçamento Postal.

### ClienteEmail

* **`idCliente`** (Chave Estrangeira - FK): Identifica o cliente ao qual o e-mail pertence.
* **`email`** (Parte da Chave Primária Composta): Endereço de e-mail cadastrado.

**Chave Primária Composta:** (`idCliente`, `email`).

Observação: Um cliente pode possuir vários e-mails, mas cada e-mail é armazenado em um registro separado.

### Venda

* **`idVenda`** (Chave Primária - PK): Identificador único da venda.
* `dataVenda`: Data e horário em que a venda foi realizada.
* `valorTotal`: Valor total da venda.
* **`idCliente`** (Chave Estrangeira - FK): Identifica o cliente responsável pela venda.

### Produto

* **`idProduto`** (Chave Primária - PK): Identificador único do produto artesanal.
* `nomeProduto`: Nome ou descrição do produto.
* `precoUnitario`: Preço unitário do produto.
* `qtdEstoque`: Quantidade de unidades disponíveis em estoque.
* **`idCategoria`** (Chave Estrangeira - FK): Identifica a categoria à qual o produto pertence.

### Categoria

* **`idCategoria`** (Chave Primária - PK): Identificador único da categoria.
* `nomeCategoria`: Nome da categoria de artesanato.

### ItemVenda

* **`idVenda`** (Parte da Chave Primária Composta e Chave Estrangeira - FK): Identifica a venda.
* **`idProduto`** (Parte da Chave Primária Composta e Chave Estrangeira - FK): Identifica o produto vendido.
* `quantidadeVendida`: Quantidade de unidades daquele produto adquiridas na venda.
* `precoPraticado`: Preço unitário efetivamente cobrado pelo produto no momento da compra.

**Chave Primária Composta:** (`idVenda`, `idProduto`).

---

## 4. Diagrama Entidade e Relacionamento (DER)

Abaixo está a representação do Modelo Entidade-Relacionamento da loja Amor & Arte.

O diagrama deve apresentar as seis entidades:

* Cliente
* ClienteEmail
* Venda
* Produto
* Categoria
* ItemVenda

Também deve representar as chaves primárias, as chaves estrangeiras e as cardinalidades descritas neste documento.

![Diagrama Entidade-Relacionamento da loja Amor & Arte](<img width="5048" height="3088" alt="image" src="https://github.com/user-attachments/assets/c323f665-65eb-4928-9b21-4be8fe6f77c6" />

