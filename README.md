# 🛒 Sistema de E-commerce - Banco de Dados

## 📋 Descrição do Projeto

Este projeto implementa um sistema completo de banco de dados para e-commerce, seguindo as melhores práticas de modelagem de dados. O sistema gerencia clientes (Pessoa Física e Jurídica), produtos, pedidos, entregas, pagamentos, fornecedores e vendedores, atendendo a todos os requisitos de um ambiente de comércio eletrônico moderno.

## 🎯 Objetivos

- Fornecer uma base sólida para gestão de e-commerce
- Implementar relacionamentos complexos entre entidades
- Permitir análises estratégicas através de queries avançadas
- Garantir integridade referencial dos dados
- Oferecer flexibilidade para diferentes modelos de negócio
### 🏗️ Arquitetura do Banco de Dados

### Diagrama de Entidades e Relacionamentos

```bash
    Cliente (PF/PJ) ←→ Pagamento (Múltiplas formas)
    ↓
    Pedido ←→ ItemPedido ←→ Produto
    ↓ ↑
    Entrega Fornecedor
    ˄ ↑
    Status Vendedor
    ↓
    ProdutoVendedor
    ↓
    Estoque
```

### Principais Entidades

#### 👥 **Clientes**

- **Cliente**: Entidade base com informações comuns
- **ClientePF**: Dados específicos de Pessoa Física (CPF,data nascimento)
- **ClientePJ**: Dados específicos de Pessoa Jurídica (CNPJ, razão social)

#### 💳 **Pagamentos**

- **FormaPagamento**: Tipos de pagamento disponíveis
- **Pagamento**: Dados específicos de pagamento por cliente

#### 📦 **Produtos e Estoque**

- **Produto**: Informações dos produtos
- **Categoria**: Categorização dos produtos
- **Fornecedor**: Fornecedores dos produtos
- **Estoque**: Localizações de armazenamento
- **ProdutoEstoque**: Relacionamento produto-estoque

#### 🚚 **Pedidos e Entregas**

- **Pedido**: Registro de pedidos dos clientes
- **ItemPedido**: Itens que compõem cada pedido
- **Entrega**: Informações de rastreamento e status

#### 👨‍💼 **Vendedores**

- **Vendedor**: Cadastro de vendedores (PF/PJ)
- **ProdutoVendedor**: Relacionamento vendedor-produto

## 📊 Queries Estratégicas

### 🧠⚙️ **Análise de Clientes**
```sql
    -- Clientes mais valiosos por volume de compras
    SELECT 
    c.Nome AS Cliente,
    c.Tipo,
    COUNT(p.IdPedido) AS TotalPedidos,
    SUM(p.ValorTotal) AS ValorTotalGasto
    FROM Cliente c
    LEFT JOIN Pedido p ON c.IdCliente = p.IdCliente
    GROUP BY c.IdCliente, c.Nome, c.Tipo
    ORDER BY TotalPedidos DESC;
```
## 🔍📦 Gestão de Estoque

```sql
-- Produtos com estoque crítico

SELECT 
    p.Nome AS Produto,
    p.Preco,
    c.Nome AS Categoria,
    ps.Quantidade AS QuantidadeEstoque,
    CASE 
        WHEN ps.Quantidade = 0 THEN 'ESGOTADO'
        WHEN ps.Quantidade < 10 THEN 'ESTOQUE BAIXO'
        ELSE 'ESTOQUE OK'
    END AS StatusEstoque
FROM Produto p
INNER JOIN Categoria c ON p.IdCategoria = c.IdCategoria
LEFT JOIN ProdutoEstoque ps ON p.IdProduto = ps.IdProduto
WHERE ps.Quantidade < 10
ORDER BY ps.Quantidade ASC;
```
## 📦⏱️ Performance de Entregas

```sql
-- Análise de eficiência nas entregas
SELECT 
    p.IdPedido,
    c.Nome AS Cliente,
    e.Status AS StatusEntrega,
    e.CodigoRastreio,
    DATEDIFF(day, p.DataPedido, COALESCE(e.DataEntregaReal, GETDATE())) AS DiasProcessamento,
    CASE 
        WHEN e.Status = 'Entregue' THEN 'CONCLUÍDO'
        WHEN DATEDIFF(day, p.DataPedido, GETDATE()) > 15 THEN 'ATRASADO'
        ELSE 'EM ANDAMENTO'
    END AS Situacao
FROM Pedido p
INNER JOIN Cliente c ON p.IdCliente = c.IdCliente
INNER JOIN Entrega e ON p.IdPedido = e.IdPedido
WHERE e.DataEnvio IS NOT NULL
ORDER BY DiasProcessamento DESC;
```
## 🔎💼 Análise de Fornecedores

```sql
-- Fornecedores estratégicos (mais de 5 produtos)
SELECT 
    f.Nome AS Fornecedor,
    f.CNPJ,
    COUNT(p.IdProduto) AS TotalProdutos,
    AVG(p.Preco) AS PrecoMedio,
    SUM(ps.Quantidade) AS EstoqueTotal
FROM Fornecedor f
INNER JOIN Produto p ON f.IdFornecedor = p.IdFornecedor
LEFT JOIN ProdutoEstoque ps ON p.IdProduto = ps.IdProduto
GROUP BY f.IdFornecedor, f.Nome, f.CNPJ
HAVING COUNT(p.IdProduto) > 5
ORDER BY TotalProdutos DESC;
```
## 🛠️ Tecnologias Utilizadas

- SGBD: Microsoft SQL Server 2022

- Linguagem: T-SQL (Transact-SQL)

- Ferramentas: SQL Server Management Studio (SSMS)

- Versionamento: Git/GitHub
## 📁 Estrutura do Projeto

```test
Sistema-de-E-commerce---Banco-de-Dados/
├── 📄 README.md
├── 🗃️ script-criacao.sql
├── 📊 queries-analise.sql
├── 📈 relatorios/
│   ├── performance-vendedores.sql
│   ├── analise-clientes.sql
│   └── gestao-estoque.sql
└── 📋 documentacao/
    ├── modelo-conceitual.md
    └── dicionario-dados.md
```
## 🚀 Como Executar

### ✔️ Pré-requisitos

- Microsoft SQL Server 2022 (ou superior)

- SQL Server Management Studio (SSMS)

- Permissões de administrador no banco de dados

### Passos para Implementação

#### Criação do Banco de Dados

```sql
CREATE DATABASE EcommerceDB;
GO

USE EcommerceDB;
GO
```

#### Execução do Script de Criação

- Execute o arquivo script-criacao.sql no SSMS

- Verifique se todas as tabelas foram criadas corretamente

#### População com Dados de Teste

```sql
-- Inserir categorias
INSERT INTO Categoria (Nome, Descricao) VALUES
('Eletrônicos', 'Dispositivos eletrônicos em geral'),
('Livros', 'Livros de diversos gêneros'),
('Roupas', 'Vestuário masculino e feminino');

-- Inserir formas de pagamento
INSERT INTO FormaPagamento (Tipo, Descricao) VALUES
('Cartão', 'Cartão de crédito/débito'),
('Boleto', 'Boleto bancário'),
('PIX', 'Transferência PIX');
```

#### Execução das Queries de Análise

- Utilize os arquivos SQL na pasta queries-analise/

- Adapte as queries conforme necessidades específicas

## 📈 Métricas e KPIs Monitorados

### 🎯 Comerciais

- Ticket médio por cliente

- Frequência de compras

- Taxa de conversão por categoria

### 📦 Operacionais

- Tempo médio de entrega

- Taxa de pedidos entregues no prazo

- Nível de serviço de estoque

### 💰 Financeiros

- Formas de pagamento mais utilizadas

- Valor médio por pedido

- Saída financeira por fornecedor

### 🔍 Insights Obtidos

#### Comportamento do Cliente

- Identificação de clientes VIP

- Padrões de compra por segmento (PF/PJ)

- Preferências por formas de pagamento

#### Eficiência Operacional

- Performance de entregas por região

- Gargalos no processo logístico

- Otimização de estoque

#### Estratégia Comercial

- Produtos mais rentáveis

- Fornecedores estratégicos

- Oportunidades de cross-selling

#### 🛡️ Considerações de Segurança

- Dados sensíveis (CPF/CNPJ) armazenados em tabelas específicas

- Constraints para garantir integridade dos dados

- Views podem ser criadas para limitar acesso a informações sensíveis
## 🔄 Melhorias Futuras

### Performance

- Implementação de índices estratégicos

- Partitioning para tabelas grandes

- Query Store para otimização

### Funcionalidades

- Tabela de histórico de preços

- Sistema de avaliação de produtos

- Módulo de fretes e transportadoras

### Análise

- Integração com Power BI

- Criação de procedures para relatórios automáticos

- Implementação de triggers para auditoria
## 👥 Contribuições

Contribuições são bem-vindas! Areas de interesse:

* Novas queries analíticas

* Otimização de performance

* Expansão do modelo de dados

* Documentação adicional


## 📞 Suporte

Para dúvidas ou sugestões:

* Abra uma issue no repositório

* Consulte a documentação técnica

* Verifique exemplos de implementação


## 📄 Licença

Este projeto é livre, Desenvolvido para o desafio de modelagem de banco de dados para e-commerce 🚀.
