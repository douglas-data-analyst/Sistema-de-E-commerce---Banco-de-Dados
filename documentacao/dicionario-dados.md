# Dicionário de Dados - Ecommerce Database

## Tabela: Cliente
| Coluna | Tipo | Tamanho | Nulo | Descrição | Restrições |
|--------|------|---------|------|-----------|------------|
| IdCliente | INT | - | NÃO | Identificador único do cliente | PRIMARY KEY, IDENTITY |
| Tipo | CHAR | 2 | NÃO | Tipo do cliente (PF/PJ) | CHECK IN ('PF','PJ') |
| Nome | VARCHAR | 100 | NÃO | Nome completo ou razão social | - |
| Email | VARCHAR | 100 | SIM | E-mail para contato | UNIQUE |
| DataCadastro | DATETIME | - | NÃO | Data de cadastro no sistema | DEFAULT GETDATE() |

## Tabela: ClientePF
| Coluna | Tipo | Tamanho | Nulo | Descrição | Restrições |
|--------|------|---------|------|-----------|------------|
| IdClientePF | INT | - | NÃO | Identificador único | PRIMARY KEY, IDENTITY |
| IdCliente | INT | - | NÃO | Chave estrangeira para Cliente | FOREIGN KEY, UNIQUE |
| CPF | VARCHAR | 11 | NÃO | CPF do cliente | UNIQUE, formato: 00000000000 |
| DataNascimento | DATE | - | SIM | Data de nascimento | - |

## Tabela: ClientePJ
| Coluna | Tipo | Tamanho | Nulo | Descrição | Restrições |
|--------|------|---------|------|-----------|------------|
| IdClientePJ | INT | - | NÃO | Identificador único | PRIMARY KEY, IDENTITY |
| IdCliente | INT | - | NÃO | Chave estrangeira para Cliente | FOREIGN KEY, UNIQUE |
| CNPJ | VARCHAR | 14 | NÃO | CNPJ da empresa | UNIQUE, formato: 00000000000000 |
| RazaoSocial | VARCHAR | 100 | NÃO | Razão social completa | - |
| InscricaoEstadual | VARCHAR | 20 | SIM | Inscrição estadual | - |

## Tabela: FormaPagamento
| Coluna | Tipo | Tamanho | Nulo | Descrição | Restrições |
|--------|------|---------|------|-----------|------------|
| IdFormaPagamento | INT | - | NÃO | Identificador único | PRIMARY KEY, IDENTITY |
| Tipo | VARCHAR | 20 | NÃO | Tipo de pagamento | Ex: Cartão, Boleto, PIX |
| Descricao | VARCHAR | 50 | SIM | Descrição detalhada | - |

## Tabela: Pagamento
| Coluna | Tipo | Tamanho | Nulo | Descrição | Restrições |
|--------|------|---------|------|-----------|------------|
| IdPagamento | INT | - | NÃO | Identificador único | PRIMARY KEY, IDENTITY |
| IdCliente | INT | - | NÃO | Cliente dono do pagamento | FOREIGN KEY |
| IdFormaPagamento | INT | - | NÃO | Tipo de pagamento | FOREIGN KEY |
| NumeroCartao | VARCHAR | 20 | SIM | Número do cartão | - |
| NomeTitular | VARCHAR | 100 | SIM | Nome no cartão | - |
| Validade | DATE | - | SIM | Data de validade | - |
| Ativo | BIT | - | NÃO | Status do registro | DEFAULT 1 |

## Tabela: Categoria
| Coluna | Tipo | Tamanho | Nulo | Descrição | Restrições |
|--------|------|---------|------|-----------|------------|
| IdCategoria | INT | - | NÃO | Identificador único | PRIMARY KEY, IDENTITY |
| Nome | VARCHAR | 50 | NÃO | Nome da categoria | - |
| Descricao | VARCHAR | 200 | SIM | Descrição detalhada | - |

## Tabela: Fornecedor
| Coluna | Tipo | Tamanho | Nulo | Descrição | Restrições |
|--------|------|---------|------|-----------|------------|
| IdFornecedor | INT | - | NÃO | Identificador único | PRIMARY KEY, IDENTITY |
| Nome | VARCHAR | 100 | NÃO | Nome do fornecedor | - |
| CNPJ | VARCHAR | 14 | NÃO | CNPJ do fornecedor | UNIQUE |
| Contato | VARCHAR | 50 | SIM | Pessoa para contato | - |
| Email | VARCHAR | 100 | SIM | E-mail para contato | - |

## Tabela: Vendedor
| Coluna | Tipo | Tamanho | Nulo | Descrição | Restrições |
|--------|------|---------|------|-----------|------------|
| IdVendedor | INT | - | NÃO | Identificador único | PRIMARY KEY, IDENTITY |
| Nome | VARCHAR | 100 | NÃO | Nome do vendedor | - |
| CNPJ | VARCHAR | 14 | SIM | CNPJ (se PJ) | UNIQUE |
| CPF | VARCHAR | 11 | SIM | CPF (se PF) | UNIQUE |
| Email | VARCHAR | 100 | SIM | E-mail para contato | - |
| Tipo | CHAR | 2 | SIM | Tipo do vendedor | CHECK IN ('PF','PJ') |

## Tabela: Produto
| Coluna | Tipo | Tamanho | Nulo | Descrição | Restrições |
|--------|------|---------|------|-----------|------------|
| IdProduto | INT | - | NÃO | Identificador único | PRIMARY KEY, IDENTITY |
| Nome | VARCHAR | 100 | NÃO | Nome do produto | - |
| Descricao | TEXT | - | SIM | Descrição detalhada | - |
| Preco | DECIMAL | 10,2 | NÃO | Preço de venda | >= 0 |
| IdCategoria | INT | - | SIM | Categoria do produto | FOREIGN KEY |
| IdFornecedor | INT | - | SIM | Fornecedor do produto | FOREIGN KEY |

## Tabela: Estoque
| Coluna | Tipo | Tamanho | Nulo | Descrição | Restrições |
|--------|------|---------|------|-----------|------------|
| IdEstoque | INT | - | NÃO | Identificador único | PRIMARY KEY, IDENTITY |
| Localizacao | VARCHAR | 100 | NÃO | Local do estoque | - |
| Capacidade | INT | - | SIM | Capacidade máxima | >= 0 |

## Tabela: ProdutoEstoque
| Coluna | Tipo | Tamanho | Nulo | Descrição | Restrições |
|--------|------|---------|------|-----------|------------|
| IdProduto | INT | - | NÃO | Produto em estoque | FOREIGN KEY, PRIMARY KEY |
| IdEstoque | INT | - | NÃO | Local de estoque | FOREIGN KEY, PRIMARY KEY |
| Quantidade | INT | - | NÃO | Quantidade disponível | >= 0 |

## Tabela: Pedido
| Coluna | Tipo | Tamanho | Nulo | Descrição | Restrições |
|--------|------|---------|------|-----------|------------|
| IdPedido | INT | - | NÃO | Identificador único | PRIMARY KEY, IDENTITY |
| IdCliente | INT | - | NÃO | Cliente que fez o pedido | FOREIGN KEY |
| Status | VARCHAR | 20 | NÃO | Status do pedido | DEFAULT 'Processando' |
| DataPedido | DATETIME | - | NÃO | Data do pedido | DEFAULT GETDATE() |
| ValorTotal | DECIMAL | 10,2 | SIM | Valor total do pedido | >= 0 |

## Tabela: ItemPedido
| Coluna | Tipo | Tamanho | Nulo | Descrição | Restrições |
|--------|------|---------|------|-----------|------------|
| IdItemPedido | INT | - | NÃO | Identificador único | PRIMARY KEY, IDENTITY |
| IdPedido | INT | - | NÃO | Pedido relacionado | FOREIGN KEY |
| IdProduto | INT | - | NÃO | Produto vendido | FOREIGN KEY |
| Quantidade | INT | - | NÃO | Quantidade vendida | > 0 |
| PrecoUnitario | DECIMAL | 10,2 | NÃO | Preço no momento da venda | >= 0 |

## Tabela: Entrega
| Coluna | Tipo | Tamanho | Nulo | Descrição | Restrições |
|--------|------|---------|------|-----------|------------|
| IdEntrega | INT | - | NÃO | Identificador único | PRIMARY KEY, IDENTITY |
| IdPedido | INT | - | NÃO | Pedido relacionado | FOREIGN KEY |
| Status | VARCHAR | 20 | NÃO | Status da entrega | DEFAULT 'Preparando' |
| CodigoRastreio | VARCHAR | 50 | SIM | Código de rastreamento | UNIQUE |
| DataEnvio | DATE | - | SIM | Data de envio | - |
| DataEntregaPrevista | DATE | - | SIM | Data prevista | - |
| DataEntregaReal | DATE | - | SIM | Data real de entrega | - |

## Tabela: ProdutoVendedor
| Coluna | Tipo | Tamanho | Nulo | Descrição | Restrições |
|--------|------|---------|------|-----------|------------|
| IdVendedor | INT | - | NÃO | Vendedor do produto | FOREIGN KEY, PRIMARY KEY |
| IdProduto | INT | - | NÃO | Produto vendido | FOREIGN KEY, PRIMARY KEY |
| Quantidade | INT | - | NÃO | Quantidade disponível | >= 0 |

## Convenções Adotadas

1. **Nomes de Tabelas**: Singular (ex: Cliente, não Clientes)
2. **Chaves Primárias**: Padrão "Id[NomeTabela]"
3. **Chaves Estrangeiras**: Padrão "Id[NomeTabelaReferenciada]"
4. **Tipos de Dados**: Uso de VARCHAR para textos, INT para inteiros, DECIMAL para valores monetários
5. **Constraints**: CHECK para validação de domínios, UNIQUE para campos únicos