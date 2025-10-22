# Modelo Conceitual - Sistema de E-commerce

## Visão Geral
Este documento descreve o modelo conceitual do banco de dados para o sistema de e-commerce, detalhando as entidades, atributos e relacionamentos.

## Entidades Principais

### 👥 Módulo de Clientes

**Cliente**
- Entidade base que armazena informações comuns a todos os clientes
- Implementa herança para diferenciar PF e PJ
- **Atributos**: IdCliente, Tipo (PF/PJ), Nome, Email, DataCadastro

**ClientePF** (Especialização de Cliente)
- Dados específicos de Pessoa Física
- **Atributos**: IdClientePF, IdCliente (FK), CPF, DataNascimento

**ClientePJ** (Especialização de Cliente)  
- Dados específicos de Pessoa Jurídica
- **Atributos**: IdClientePJ, IdCliente (FK), CNPJ, RazaoSocial, InscricaoEstadual

### 💳 Módulo de Pagamentos

**FormaPagamento**
- Catálogo de formas de pagamento disponíveis
- **Atributos**: IdFormaPagamento, Tipo, Descricao

**Pagamento**
- Permite múltiplas formas de pagamento por cliente
- **Atributos**: IdPagamento, IdCliente (FK), IdFormaPagamento (FK), NumeroCartao, NomeTitular, Validade, Ativo

### 📦 Módulo de Produtos

**Categoria**
- Classificação hierárquica de produtos
- **Atributos**: IdCategoria, Nome, Descricao

**Produto**
- Informações dos produtos comercializados
- **Atributos**: IdProduto, Nome, Descricao, Preco, IdCategoria (FK), IdFornecedor (FK)

**Fornecedor**
- Empresas que fornecem os produtos
- **Atributos**: IdFornecedor, Nome, CNPJ, Contato, Email

### 🏪 Módulo de Vendedores e Estoque

**Vendedor**
- Pessoas/empresas que vendem produtos na plataforma
- **Atributos**: IdVendedor, Nome, CNPJ, CPF, Email, Tipo

**Estoque**
- Localizações físicas de armazenamento
- **Atributos**: IdEstoque, Localizacao, Capacidade

**ProdutoEstoque** (Tabela de Relacionamento)
- Relaciona produtos com seus locais de estoque
- **Atributos**: IdProduto (FK), IdEstoque (FK), Quantidade

**ProdutoVendedor** (Tabela de Relacionamento)  
- Relaciona vendedores com os produtos que comercializam
- **Atributos**: IdVendedor (FK), IdProduto (FK), Quantidade

### 🚚 Módulo de Pedidos e Entregas

**Pedido**
- Registro completo de cada pedido realizado
- **Atributos**: IdPedido, IdCliente (FK), Status, DataPedido, ValorTotal

**ItemPedido**
- Itens que compõem cada pedido
- **Atributos**: IdItemPedido, IdPedido (FK), IdProduto (FK), Quantidade, PrecoUnitario

**Entrega**
- Informações de rastreamento e status de entrega
- **Atributos**: IdEntrega, IdPedido (FK), Status, CodigoRastreio, DataEnvio, DataEntregaPrevista, DataEntregaReal

## Diagrama de Relacionamentos

```bash
    Cliente (1) ←→ (N) Pagamento
    Cliente (1) ←→ (N) Pedido
    Pedido (1) ←→ (N) ItemPedido
    ItemPedido (N) ←→ (1) Produto
    Produto (N) ←→ (1) Categoria
    Produto (N) ←→ (1) Fornecedor
    Produto (N) ←→ (M) Estoque (via ProdutoEstoque)
    Produto (N) ←→ (M) Vendedor (via ProdutoVendedor)
    Pedido (1) ←→ (1) Entrega
```

## Regras de Negócio Implementadas

1. **Herança Cliente**: Um cliente pode ser PF ou PJ, nunca ambos
2. **Múltiplos Pagamentos**: Clientes podem cadastrar várias formas de pagamento
3. **Rastreamento**: Todo pedido possui código de rastreamento único
4. **Estoque Distribuído**: Produtos podem estar em múltiplos locais de estoque
5. **Marketplace**: Múltiplos vendedores podem oferecer o mesmo produto