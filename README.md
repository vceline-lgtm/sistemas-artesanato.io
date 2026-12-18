# Sistema de Gestão — Loja de Artesanato "Amor & Arte"

## 1. Descrição do Minimundo

Este projeto consiste no desenvolvimento, evolução e manutenção de um banco de dados relacional (MySQL) para a **Loja de Artesanato Amor & Arte**, um estabelecimento especializado na comercialização de produtos artesanais e suprimentos feitos à mão.

O sistema organiza e automatiza o cadastro de fornecedores, a classificação dos produtos por categorias, o controle de estoque, o cadastro de clientes (com múltiplos e-mails normalizados), o registro de vendas por canal de atendimento e o controle de pagamentos.

## 2. Problema do Mundo Real a ser Resolvido

O controle manual ou descentralizado de vendas, compras e estoque de artigos artesanais costuma gerar problemas como:

* Inconsistência na quantidade de produtos disponíveis em estoque;
* Dificuldade no acompanhamento do histórico de compras e canais de venda;
* Repetição desnecessária de informações cadastrais e contatos multivalorados;
* Falta de rastreabilidade sobre produtos descontinuados sem quebra de histórico;
* Dificuldade no controle de pagamentos e na auditoria de registros de teste em produção.

O banco de dados da **Amor & Arte** soluciona esses problemas por meio de modelagem normalizada (1FN, 2FN e 3FN), restrições de integridade referencial e rotinas auditadas de manutenção evolutiva, saneamento e inteligência de negócio.

## 3. Organização dos Scripts (Separation of Concerns)

Os arquivos SQL seguem uma separação estrita de responsabilidades:

* **`script-ddl.sql`**: Criação do banco `amor_e_arte`, das 8 tabelas com chaves primárias, estrangeiras e `CHECK` constraints, além da evolução estrutural via `ALTER TABLE`.
* **`script-dml.sql`**: Povoamento inicial (Cenários 1 a 8), saneamento cadastral/operacional com `UPDATE` (Cenário 9) e expurgo seguro com `DELETE` respeitando dependências de chaves estrangeiras (Cenário 10).
* **`script-dql.sql`**: Consultas investigativas prévias aos comandos de `UPDATE` e `DELETE` (evitando suposição de IDs) e relatórios gerenciais analíticos (`INNER JOIN`, `LEFT JOIN`, `GROUP BY` e agregações).

### Ordem recomendada de execução

1. `script-ddl.sql` (estrutura inicial + evolução `ALTER TABLE`)
2. `script-dml.sql` (povoamento inicial + saneamento + expurgo)
3. `script-dql.sql` (relatórios gerenciais; as seções de investigação documentam o estado anterior ao saneamento/expurgo)

## 4. Estrutura do Banco de Dados (8 Tabelas)

* **`fornecedor`**: Cadastro de fornecedores de matérias-primas e peças artesanais (`id_fornecedor`, `cnpj` único, `nome_fantasia`, `telefone`, `cidade_uf`).
* **`categoria`**: Classificação do catálogo e desconto padrão (`id_categoria`, `nome_categoria` único, `descricao`, `desconto_padrao`).
* **`cliente`**: Dados dos consumidores (`id_cliente`, `cpf` único, `nome`, `telefone`, `data_cadastro`).
* **`cliente_email`**: Endereços de e-mail dos clientes em tabela separada para atendimento à 1FN (`id_cliente`, `email`, `tipo_email`, `principal`).
* **`produto`**: Catálogo de produtos e estoque (`id_produto`, `nome_produto`, `preco_base`, `qtd_estoque`, `id_categoria`, `id_fornecedor`, além da coluna evolutiva `ativo`).
* **`venda`**: Registro das transações comerciais (`id_venda`, `data_venda`, `valor_total`, `status_venda`, `id_cliente`, além das colunas evolutivas `canal_venda` e `observacao`).
* **`item_venda`**: Entidade associativa N:M entre `venda` e `produto` (`id_venda`, `id_produto`, `quantidade_vendida`, `preco_praticado`, `desconto_item`).
* **`pagamento`**: Pagamentos vinculados às vendas (`id_pagamento`, `forma_pagamento`, `valor_pago`, `data_pagamento`, `id_venda`).

## 5. Ciclo de Manutenção Evolutiva, Saneamento e Relatórios

### Etapa 1 — Evolução da Estrutura (`script-ddl.sql`)
* **`produto`**: Adição da coluna `ativo` (`CHAR(1) NOT NULL DEFAULT 'S'`, `CHECK (ativo IN ('S', 'N'))`) para inativar itens sem perder o histórico de vendas, e ampliação de `nome_produto` de `VARCHAR(100)` para `VARCHAR(150)` para suportar descrições detalhadas de peças personalizadas.
* **`venda`**: Adição das colunas `canal_venda` (`VARCHAR(20) NOT NULL DEFAULT 'Loja Física'` com `CHECK`) e `observacao` (`VARCHAR(255) NOT NULL DEFAULT 'Sem observações'`) para rastrear canais digitais e anotações operacionais.

### Etapa 2 — Investigação, Saneamento e Expurgo (`script-dql.sql` + `script-dml.sql`)
* **Atualizações (`UPDATE`)**: Investigação prévia por filtros de negócio e atualização de **8 registros distintos** em 3 tabelas (`cliente`, `produto` e `venda`) utilizando suas chaves primárias exatas.
* **Exclusões (`DELETE`)**: Auditoria de dependências da operação de teste `venda` `105` e expurgo seguro de **3 registros** na ordem correta de integridade referencial (`item_venda` -> `pagamento` -> `venda`).

### Etapa 3 — Relatórios Gerenciais (`script-dql.sql`)
* **3.1. Cruzamento Completo (`INNER JOIN` + `ORDER BY`)**: Consolidação de clientes, vendas, canais, produtos e subtotais por item, ordenados por data mais recente e maior valor.
* **3.2. Ociosidade e Pendências (`LEFT JOIN` + `WHERE ... IS NULL`)**: Identificação de clientes sem vendas válidas após o saneamento.
* **3.3. Indicadores por Categoria (`INNER JOIN` + `GROUP BY` + Agregações)**: Métricas de total de vendas, unidades vendidas, faturamento líquido, preço médio praticado e maior valor unitário por categoria.

## 6. Diagramas do Banco de Dados

### 6.1. Modelo Conceitual (Notação Peter Chen)

```mermaid
flowchart TB
    %% Entidades (Retângulos)
    FORN["<<<<<<< HEAD
```mermaid
flowchart TB
    %% Entidades (Retângulos)
    FORN["FORNECEDOR"]
    CAT["CATEGORIA"]
    PROD["PRODUTO"]
    CLI["CLIENTE"]
    VEN["VENDA"]
    PAG["PAGAMENTO"]

    %% Relacionamentos (Losangos)
    R_FORN{"fornece"}
    R_CAT{"classifica"}
    R_CONT{"contém"}
    R_REAL{"realiza"}
    R_POS{"possui"}

    %% Ligações e Cardinalidades
    FORN -- "1" --- R_FORN
    R_FORN -- "N" --- PROD

    CAT -- "1" --- R_CAT
    R_CAT -- "N" --- PROD

    PROD -- "N" --- R_CONT
    R_CONT -- "M" --- VEN

    CLI -- "1" --- R_REAL
    R_REAL -- "N" --- VEN

    VEN -- "1" --- R_POS
    R_POS -- "N" --- PAG

    %% Atributos FORNECEDOR
    F1(["id_fornecedor (PK)"]) --- FORN
    F2(["cnpj"]) --- FORN
    F3(["nome_fantasia"]) --- FORN
    F4(["telefone"]) --- FORN
    F5(["cidade_uf"]) --- FORN

    %% Atributos CATEGORIA
    C1(["id_categoria (PK)"]) --- CAT
    C2(["nome_categoria"]) --- CAT
    C3(["descricao"]) --- CAT
    C4(["desconto_padrao"]) --- CAT

    %% Atributos PRODUTO
    PROD --- P1(["id_produto (PK)"])
    PROD --- P2(["nome_produto"])
    PROD --- P3(["preco_base"])
    PROD --- P4(["qtd_estoque"])
    PROD --- P5(["ativo (Etapa 1)"])

    %% Atributos do Relacionamento CONTÉM (N:M)
    IV1(["quantidade_vendida"]) --- R_CONT
    IV2(["preco_praticado"]) --- R_CONT
    IV3(["desconto_item"]) --- R_CONT

    %% Atributos CLIENTE
    CL1(["id_cliente (PK)"]) --- CLI
    CL2(["cpf"]) --- CLI
    CL3(["nome"]) --- CLI
    CL4(["telefone"]) --- CLI
    CL5(["data_cadastro"]) --- CLI
    CL6((("email (multivalorado)"))) --- CLI

    %% Atributos VENDA
    VEN --- V1(["id_venda (PK)"])
    VEN --- V2(["data_venda"])
    VEN --- V3(["valor_total"])
    VEN --- V4(["status_venda"])
    VEN --- V5(["canal_venda (Etapa 1)"])
    VEN --- V6(["observacao (Etapa 1)"])

    %% Atributos PAGAMENTO
    PAG --- PG1(["id_pagamento (PK)"])
    PAG --- PG2(["forma_pagamento"])
    PAG --- PG3(["valor_pago"])
    PAG --- PG4(["data_pagamento"])
```

### 6.2. Modelo Lógico (Relacional / Crow's Foot)

```mermaid
erDiagram
    FORNECEDOR ||--|{ PRODUTO : fornece
    CATEGORIA ||--|{ PRODUTO : classifica
    CLIENTE ||--o{ CLIENTE_EMAIL : possui
    CLIENTE ||--o{ VENDA : realiza
    VENDA ||--|{ ITEM_VENDA : contem
    PRODUTO ||--o{ ITEM_VENDA : compoe
    VENDA ||--o{ PAGAMENTO : possui

    FORNECEDOR {
        int id_fornecedor PK
        varchar cnpj UK
        varchar nome_fantasia
        varchar telefone
        varchar cidade_uf
    }

    CATEGORIA {
        int id_categoria PK
        varchar nome_categoria UK
        varchar descricao
        decimal desconto_padrao
    }

    CLIENTE {
        int id_cliente PK
        varchar cpf UK
        varchar nome
        varchar telefone
        date data_cadastro
    }

    CLIENTE_EMAIL {
        int id_cliente PK,FK
        varchar email PK
        varchar tipo_email
        char principal
    }

    PRODUTO {
        int id_produto PK
        varchar nome_produto
        decimal preco_base
        int qtd_estoque
        char ativo
        int id_categoria FK
        int id_fornecedor FK
    }

    VENDA {
        int id_venda PK
        datetime data_venda
        decimal valor_total
        varchar status_venda
        varchar canal_venda
        varchar observacao
        int id_cliente FK
    }

    ITEM_VENDA {
        int id_venda PK,FK
        int id_produto PK,FK
        int quantidade_vendida
        decimal preco_praticado
        decimal desconto_item
    }

    PAGAMENTO {
        int id_pagamento PK
        varchar forma_pagamento
        decimal valor_pago
        datetime data_pagamento
        int id_venda FK
    }
```
=======
![Modelo Conceitual — Diagrama Entidade-Relacionamento (Notação Peter Chen)](<img width="1850" height="900" alt="modelo-conceitual-peter-chen" src="https://github.com/user-attachments/assets/05799642-41cd-4f3d-b243-614a8d3c344a" />
)

### 6.2. Modelo Lógico (Relacional / Crow's Foot)

![Modelo Lógico — Diagrama Entidade-Relacionamento (Relacional)](<img width="1680" height="700" alt="modelo-logico-relacional" src="https://github.com/user-attachments/assets/22b5e874-376e-4e0c-9efc-bd97ce71dbfb" />
)
>>>>>>> 8f0f0b9cb71e97d644dd87ce2e9874c8f23f634b
