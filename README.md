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

![Modelo Conceitual — Diagrama Entidade-Relacionamento (Notação Peter Chen)](<img width="1850" height="900" alt="modelo-conceitual-peter-chen" src="https://github.com/user-attachments/assets/05799642-41cd-4f3d-b243-614a8d3c344a" />
)

### 6.2. Modelo Lógico (Relacional / Crow's Foot)

![Modelo Lógico — Diagrama Entidade-Relacionamento (Relacional)](<img width="1680" height="700" alt="modelo-logico-relacional" src="https://github.com/user-attachments/assets/22b5e874-376e-4e0c-9efc-bd97ce71dbfb" />
)
