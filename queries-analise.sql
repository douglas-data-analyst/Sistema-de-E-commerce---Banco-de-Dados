-- QUERIES DE ANÁLISE - ECOMMERCE DATABASE
-- Arquivo contendo consultas complexas para análise de dados

-- 1. ANÁLISE DE CLIENTES E PEDIDOS
-- Quantos pedidos foram feitos por cada cliente?
SELECT 
    c.IdCliente,
    c.Nome AS Cliente,
    c.Tipo,
    COUNT(p.IdPedido) AS TotalPedidos,
    SUM(p.ValorTotal) AS ValorTotalGasto,
    AVG(p.ValorTotal) AS TicketMedio
FROM Cliente c
LEFT JOIN Pedido p ON c.IdCliente = p.IdCliente
GROUP BY c.IdCliente, c.Nome, c.Tipo
ORDER BY TotalPedidos DESC;

-- 2. ANÁLISE DE ESTOQUE
-- Produtos com estoque crítico e informações completas
SELECT 
    p.IdProduto,
    p.Nome AS Produto,
    p.Preco,
    c.Nome AS Categoria,
    f.Nome AS Fornecedor,
    e.Localizacao AS LocalEstoque,
    ps.Quantidade AS QuantidadeEstoque,
    CASE 
        WHEN ps.Quantidade = 0 THEN '🟥 ESGOTADO'
        WHEN ps.Quantidade < 5 THEN '🟨 ESTOQUE BAIXO'
        WHEN ps.Quantidade < 10 THEN '🟧 ESTOQUE MÉDIO'
        ELSE '🟩 ESTOQUE OK'
    END AS StatusEstoque
FROM Produto p
INNER JOIN Categoria c ON p.IdCategoria = c.IdCategoria
LEFT JOIN Fornecedor f ON p.IdFornecedor = f.IdFornecedor
LEFT JOIN ProdutoEstoque ps ON p.IdProduto = ps.IdProduto
LEFT JOIN Estoque e ON ps.IdEstoque = e.IdEstoque
ORDER BY ps.Quantidade ASC;

-- 3. PERFORMANCE DE ENTREGAS
-- Análise de eficiência no processo de entrega
SELECT 
    p.IdPedido,
    c.Nome AS Cliente,
    e.Status AS StatusEntrega,
    e.CodigoRastreio,
    p.DataPedido,
    e.DataEnvio,
    e.DataEntregaPrevista,
    e.DataEntregaReal,
    DATEDIFF(day, p.DataPedido, COALESCE(e.DataEntregaReal, GETDATE())) AS DiasProcessamento,
    CASE 
        WHEN e.Status = 'Entregue' THEN '✅ CONCLUÍDO'
        WHEN DATEDIFF(day, p.DataPedido, GETDATE()) > 15 THEN '❌ ATRASADO'
        WHEN DATEDIFF(day, p.DataPedido, GETDATE()) > 7 THEN '⚠️  EM ATRASO'
        ELSE '🟡 EM ANDAMENTO'
    END AS Situacao
FROM Pedido p
INNER JOIN Cliente c ON p.IdCliente = c.IdCliente
INNER JOIN Entrega e ON p.IdPedido = e.IdPedido
WHERE e.DataEnvio IS NOT NULL
ORDER BY DiasProcessamento DESC;

-- 4. ANÁLISE DE FORNECEDORES
-- Fornecedores estratégicos com métricas de performance
SELECT 
    f.IdFornecedor,
    f.Nome AS Fornecedor,
    f.CNPJ,
    COUNT(p.IdProduto) AS TotalProdutos,
    AVG(p.Preco) AS PrecoMedio,
    MIN(p.Preco) AS PrecoMinimo,
    MAX(p.Preco) AS PrecoMaximo,
    SUM(ps.Quantidade) AS EstoqueTotal,
    COUNT(DISTINCT ps.IdEstoque) AS LocaisEstoque
FROM Fornecedor f
INNER JOIN Produto p ON f.IdFornecedor = p.IdFornecedor
LEFT JOIN ProdutoEstoque ps ON p.IdProduto = ps.IdProduto
GROUP BY f.IdFornecedor, f.Nome, f.CNPJ
HAVING COUNT(p.IdProduto) > 0
ORDER BY TotalProdutos DESC;

-- 5. VENDEDORES QUE TAMBÉM SÃO FORNECEDORES
-- Identifica integração na cadeia de suprimentos
SELECT 
    v.Nome AS Vendedor,
    v.CNPJ,
    v.Email,
    'VENDEDOR E FORNECEDOR' AS Tipo
FROM Vendedor v
WHERE EXISTS (
    SELECT 1 
    FROM Fornecedor f 
    WHERE f.CNPJ = v.CNPJ
)
UNION ALL
SELECT 
    f.Nome AS Fornecedor,
    f.CNPJ,
    f.Email,
    'APENAS FORNECEDOR' AS Tipo
FROM Fornecedor f
WHERE NOT EXISTS (
    SELECT 1 
    FROM Vendedor v 
    WHERE v.CNPJ = f.CNPJ
);

-- 6. ANÁLISE DE PAGAMENTOS
-- Formas de pagamento mais utilizadas pelos clientes
SELECT 
    fp.Tipo AS FormaPagamento,
    COUNT(pg.IdPagamento) AS TotalRegistros,
    COUNT(DISTINCT pg.IdCliente) AS ClientesUnicos,
    (SELECT COUNT(DISTINCT IdCliente) FROM Cliente) AS TotalClientes,
    CAST(COUNT(DISTINCT pg.IdCliente) * 100.0 / 
         NULLIF((SELECT COUNT(DISTINCT IdCliente) FROM Cliente), 0) AS DECIMAL(5,2)) AS PercentualClientes
FROM FormaPagamento fp
LEFT JOIN Pagamento pg ON fp.IdFormaPagamento = pg.IdFormaPagamento
WHERE pg.Ativo = 1 OR pg.Ativo IS NULL
GROUP BY fp.IdFormaPagamento, fp.Tipo
ORDER BY TotalRegistros DESC;

-- 7. PRODUTOS MAIS VENDIDOS
-- Ranking de produtos por quantidade vendida
SELECT 
    p.IdProduto,
    p.Nome AS Produto,
    c.Nome AS Categoria,
    SUM(ip.Quantidade) AS TotalVendido,
    SUM(ip.Quantidade * ip.PrecoUnitario) AS ReceitaTotal,
    COUNT(DISTINCT ip.IdPedido) AS PedidosComProduto
FROM Produto p
INNER JOIN Categoria c ON p.IdCategoria = c.IdCategoria
INNER JOIN ItemPedido ip ON p.IdProduto = ip.IdProduto
GROUP BY p.IdProduto, p.Nome, c.Nome
ORDER BY TotalVendido DESC;

-- 8. CLIENTES MAIS VALIOSOS (RFM ANALYSIS SIMPLIFICADA)
SELECT 
    c.IdCliente,
    c.Nome AS Cliente,
    c.Tipo,
    COUNT(p.IdPedido) AS Frequencia,
    SUM(p.ValorTotal) AS ValorMonetario,
    DATEDIFF(day, MAX(p.DataPedido), GETDATE()) AS Recencia,
    CASE 
        WHEN SUM(p.ValorTotal) > 5000 THEN 'VIP'
        WHEN SUM(p.ValorTotal) > 1000 THEN 'Médio'
        ELSE 'Baixo'
    END AS SegmentoValor
FROM Cliente c
LEFT JOIN Pedido p ON c.IdCliente = p.IdCliente
WHERE p.IdPedido IS NOT NULL
GROUP BY c.IdCliente, c.Nome, c.Tipo
ORDER BY ValorMonetario DESC;