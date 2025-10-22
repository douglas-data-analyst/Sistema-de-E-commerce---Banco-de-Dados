-- Script de Criação do Banco de Dados Ecommerce
-- Autor: Douglas Rodrigues da Silva
-- Data: 22/10/2025

-- Criar o banco de dados
CREATE DATABASE EcommerceDB;
GO

USE EcommerceDB;
GO

-- Tabela de Clientes (base)
CREATE TABLE Cliente (
    IdCliente INT IDENTITY(1,1) PRIMARY KEY,
    Tipo CHAR(2) NOT NULL CHECK (Tipo IN ('PF', 'PJ')),
    Nome VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    DataCadastro DATETIME DEFAULT GETDATE()
);

-- Tabela para Clientes Pessoa Física
CREATE TABLE ClientePF (
    IdClientePF INT IDENTITY(1,1) PRIMARY KEY,
    IdCliente INT UNIQUE NOT NULL,
    CPF VARCHAR(11) UNIQUE NOT NULL,
    DataNascimento DATE,
    FOREIGN KEY (IdCliente) REFERENCES Cliente(IdCliente)
);

-- Tabela para Clientes Pessoa Jurídica
CREATE TABLE ClientePJ (
    IdClientePJ INT IDENTITY(1,1) PRIMARY KEY,
    IdCliente INT UNIQUE NOT NULL,
    CNPJ VARCHAR(14) UNIQUE NOT NULL,
    RazaoSocial VARCHAR(100) NOT NULL,
    InscricaoEstadual VARCHAR(20),
    FOREIGN KEY (IdCliente) REFERENCES Cliente(IdCliente)
);

-- Tabela de Formas de Pagamento
CREATE TABLE FormaPagamento (
    IdFormaPagamento INT IDENTITY(1,1) PRIMARY KEY,
    Tipo VARCHAR(20) NOT NULL,
    Descricao VARCHAR(50)
);

-- Tabela de Pagamentos do Cliente
CREATE TABLE Pagamento (
    IdPagamento INT IDENTITY(1,1) PRIMARY KEY,
    IdCliente INT NOT NULL,
    IdFormaPagamento INT NOT NULL,
    NumeroCartao VARCHAR(20),
    NomeTitular VARCHAR(100),
    Validade DATE,
    Ativo BIT DEFAULT 1,
    FOREIGN KEY (IdCliente) REFERENCES Cliente(IdCliente),
    FOREIGN KEY (IdFormaPagamento) REFERENCES FormaPagamento(IdFormaPagamento)
);

-- Tabela de Categorias de Produtos
CREATE TABLE Categoria (
    IdCategoria INT IDENTITY(1,1) PRIMARY KEY,
    Nome VARCHAR(50) NOT NULL,
    Descricao VARCHAR(200)
);

-- Tabela de Fornecedores
CREATE TABLE Fornecedor (
    IdFornecedor INT IDENTITY(1,1) PRIMARY KEY,
    Nome VARCHAR(100) NOT NULL,
    CNPJ VARCHAR(14) UNIQUE NOT NULL,
    Contato VARCHAR(50),
    Email VARCHAR(100)
);

-- Tabela de Vendedores
CREATE TABLE Vendedor (
    IdVendedor INT IDENTITY(1,1) PRIMARY KEY,
    Nome VARCHAR(100) NOT NULL,
    CNPJ VARCHAR(14) UNIQUE,
    CPF VARCHAR(11) UNIQUE,
    Email VARCHAR(100),
    Tipo CHAR(2) CHECK (Tipo IN ('PF', 'PJ'))
);

-- Tabela de Produtos
CREATE TABLE Produto (
    IdProduto INT IDENTITY(1,1) PRIMARY KEY,
    Nome VARCHAR(100) NOT NULL,
    Descricao TEXT,
    Preco DECIMAL(10,2) NOT NULL,
    IdCategoria INT,
    IdFornecedor INT,
    FOREIGN KEY (IdCategoria) REFERENCES Categoria(IdCategoria),
    FOREIGN KEY (IdFornecedor) REFERENCES Fornecedor(IdFornecedor)
);

-- Tabela de Estoque
CREATE TABLE Estoque (
    IdEstoque INT IDENTITY(1,1) PRIMARY KEY,
    Localizacao VARCHAR(100) NOT NULL,
    Capacidade INT
);

-- Tabela de Produtos em Estoque
CREATE TABLE ProdutoEstoque (
    IdProduto INT,
    IdEstoque INT,
    Quantidade INT NOT NULL,
    PRIMARY KEY (IdProduto, IdEstoque),
    FOREIGN KEY (IdProduto) REFERENCES Produto(IdProduto),
    FOREIGN KEY (IdEstoque) REFERENCES Estoque(IdEstoque)
);

-- Tabela de Pedidos
CREATE TABLE Pedido (
    IdPedido INT IDENTITY(1,1) PRIMARY KEY,
    IdCliente INT NOT NULL,
    Status VARCHAR(20) DEFAULT 'Processando',
    DataPedido DATETIME DEFAULT GETDATE(),
    ValorTotal DECIMAL(10,2),
    FOREIGN KEY (IdCliente) REFERENCES Cliente(IdCliente)
);

-- Tabela de Itens do Pedido
CREATE TABLE ItemPedido (
    IdItemPedido INT IDENTITY(1,1) PRIMARY KEY,
    IdPedido INT NOT NULL,
    IdProduto INT NOT NULL,
    Quantidade INT NOT NULL,
    PrecoUnitario DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (IdPedido) REFERENCES Pedido(IdPedido),
    FOREIGN KEY (IdProduto) REFERENCES Produto(IdProduto)
);

-- Tabela de Entregas
CREATE TABLE Entrega (
    IdEntrega INT IDENTITY(1,1) PRIMARY KEY,
    IdPedido INT NOT NULL,
    Status VARCHAR(20) DEFAULT 'Preparando',
    CodigoRastreio VARCHAR(50) UNIQUE,
    DataEnvio DATE,
    DataEntregaPrevista DATE,
    DataEntregaReal DATE,
    FOREIGN KEY (IdPedido) REFERENCES Pedido(IdPedido)
);

-- Tabela de relação Produto x Vendedor
CREATE TABLE ProdutoVendedor (
    IdVendedor INT,
    IdProduto INT,
    Quantidade INT NOT NULL,
    PRIMARY KEY (IdVendedor, IdProduto),
    FOREIGN KEY (IdVendedor) REFERENCES Vendedor(IdVendedor),
    FOREIGN KEY (IdProduto) REFERENCES Produto(IdProduto)
);

-- Inserir dados básicos para teste
INSERT INTO FormaPagamento (Tipo, Descricao) VALUES
('Cartão', 'Cartão de crédito/débito'),
('Boleto', 'Boleto bancário'),
('PIX', 'Transferência PIX');

INSERT INTO Categoria (Nome, Descricao) VALUES
('Eletrônicos', 'Dispositivos eletrônicos em geral'),
('Livros', 'Livros de diversos gêneros'),
('Roupas', 'Vestuário masculino e feminino'),
('Casa', 'Produtos para casa'),
('Esportes', 'Artigos esportivos');

-- Criar índices para melhor performance
CREATE INDEX IX_Cliente_Email ON Cliente(Email);
CREATE INDEX IX_Produto_Nome ON Produto(Nome);
CREATE INDEX IX_Pedido_Data ON Pedido(DataPedido);
CREATE INDEX IX_Entrega_Status ON Entrega(Status);