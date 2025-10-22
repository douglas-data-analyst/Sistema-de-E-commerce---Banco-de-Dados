-- RELATÓRIO DE PERFORMANCE DE VENDEDORES
-- Análise completa do desempenho dos vendedores

-- Performance geral dos vendedores
SELECT 
    v.IdVendedor,
    v.Nome AS Vendedor,
    v.Tipo,
    COUNT(pv.IdProduto) AS ProdutosCadastrados,
    SUM(pv.Quantidade) AS EstoqueTotal,
    AVG(p.Preco) AS PrecoMedioProdutos,
    MIN(p.Preco) AS PrecoMinimo,
    MAX(p.Preco) AS PrecoMaximo,
    (SELECT COUNT(*) FROM Produto) AS TotalProdutosSistema,
    CAST(COUNT(pv.IdProduto) * 100.0 / 
         NULLIF((SELECT COUNT(*) FROM Produto), 0) AS DECIMAL(5,2)) AS MarketShare
FROM Vendedor v
LEFT JOIN ProdutoVendedor pv ON v.IdVendedor = pv.IdVendedor
LEFT JOIN Produto p ON pv.IdProduto = p.IdProduto
GROUP BY v.IdVendedor, v.Nome, v.Tipo
HAVING COUNT(pv.IdProduto) > 0
ORDER BY ProdutosCadastrados DESC;

-- Vendedores por categoria de produto
SELECT 
    v.Nome AS Vendedor,
    c.Nome AS Categoria,
    COUNT(pv.IdProduto) AS QuantidadeProdutos,
    SUM(pv.Quantidade) AS TotalUnidades,
    AVG(p.Preco) AS PrecoMedio,
    CAST(COUNT(pv.IdProduto) * 100.0 / 
         (SELECT COUNT(*) FROM Produto WHERE IdCategoria = c.IdCategoria) AS DECIMAL(5,2)) AS ParticipacaoCategoria
FROM Vendedor v
INNER JOIN ProdutoVendedor pv ON v.IdVendedor = pv.IdVendedor
INNER JOIN Produto p ON pv.IdProduto = p.IdProduto
INNER JOIN Categoria c ON p.IdCategoria = c.IdCategoria
GROUP BY v.IdVendedor, v.Nome, c.IdCategoria, c.Nome
ORDER BY v.Nome, TotalUnidades DESC;

-- Comparativo de preços entre vendedores para mesmos produtos
SELECT 
    p.Nome AS Produto,
    v1.Nome AS Vendedor1,
    pv1.Quantidade AS EstoqueVendedor1,
    v2.Nome AS Vendedor2, 
    pv2.Quantidade AS EstoqueVendedor2,
    CASE 
        WHEN pv1.Quantidade > pv2.Quantidade THEN v1.Nome
        ELSE v2.Nome
    END AS MaiorEstoque
FROM Produto p
INNER JOIN ProdutoVendedor pv1 ON p.IdProduto = pv1.IdProduto
INNER JOIN Vendedor v1 ON pv1.IdVendedor = v1.IdVendedor
INNER JOIN ProdutoVendedor pv2 ON p.IdProduto = pv2.IdProduto
INNER JOIN Vendedor v2 ON pv2.IdVendedor = v2.IdVendedor
WHERE v1.IdVendedor < v2.IdVendedor
ORDER BY p.Nome;