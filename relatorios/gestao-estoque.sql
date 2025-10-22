-- RELATÓRIO DE GESTÃO DE ESTOQUE
-- Controle e análise dos níveis de estoque

-- Situação geral do estoque
SELECT 
    e.IdEstoque,
    e.Localizacao,
    COUNT(ps.IdProduto) AS ProdutosDiferentes,
    SUM(ps.Quantidade) AS TotalUnidades,
    e.Capacidade,
    CAST(SUM(ps.Quantidade) * 100.0 / NULLIF(e.Capacidade, 0) AS DECIMAL(5,2)) AS OcupacaoPercentual,
    CASE 
        WHEN CAST(SUM(ps.Quantidade) * 100.0 / NULLIF(e.Capacidade, 0) AS DECIMAL(5,2)) > 90 THEN '🔴 CAPACIDADE ALTA'
        WHEN CAST(SUM(ps.Quantidade) * 100.0 / NULLIF(e.Capacidade, 0) AS DECIMAL(5,2)) > 70 THEN '🟡 CAPACIDADE MÉDIA'
        ELSE '🟢 CAPACIDADE BAIXA'
    END AS StatusCapacidade
FROM Estoque e
LEFT JOIN ProdutoEstoque ps ON e.IdEstoque = ps.IdEstoque
GROUP BY e.IdEstoque, e.Localizacao, e.Capacidade
ORDER BY OcupacaoPercentual DESC;

-- Produtos com estoque crítico (necessidade de reposição)
SELECT 
    p.IdProduto,
    p.Nome AS Produto,
    c.Nome AS Categoria,
    f.Nome AS Fornecedor,
    e.Localizacao,
    ps.Quantidade AS EstoqueAtual,
    CASE 
        WHEN ps.Quantidade = 0 THEN '❌ URGENTE - ESGOTADO'
        WHEN ps.Quantidade < 3 THEN '🔴 CRÍTICO'
        WHEN ps.Quantidade < 10 THEN '🟡 ALERTA'
        ELSE '🟢 NORMAL'
    END AS NivelAlerta,
    
    -- Estimar necessidade de compra baseada em vendas médias
    (SELECT AVG(Quantidade) 
     FROM ItemPedido ip 
     WHERE ip.IdProduto = p.IdProduto 
     AND ip.IdPedido IN (SELECT IdPedido FROM Pedido WHERE DataPedido >= DATEADD(month, -3, GETDATE()))
    ) AS VendaMedia3Meses
FROM Produto p
INNER JOIN Categoria c ON p.IdCategoria = c.IdCategoria
LEFT JOIN Fornecedor f ON p.IdFornecedor = f.IdFornecedor
LEFT JOIN ProdutoEstoque ps ON p.IdProduto = ps.IdProduto
LEFT JOIN Estoque e ON ps.IdEstoque = e.IdEstoque
WHERE ps.Quantidade < 10 OR ps.Quantidade IS NULL
ORDER BY ps.Quantidade ASC;

-- Produtos sem movimento (possível obsolescência)
SELECT 
    p.IdProduto,
    p.Nome AS Produto,
    c.Nome AS Categoria,
    ps.Quantidade AS EstoqueAtual,
    p.Preco,
    (ps.Quantidade * p.Preco) AS ValorEstoque,
    MAX(ip_data.UltimaVenda) AS UltimaVenda,
    DATEDIFF(day, MAX(ip_data.UltimaVenda), GETDATE()) AS DiasSemVenda
FROM Produto p
INNER JOIN Categoria c ON p.IdCategoria = c.IdCategoria
LEFT JOIN ProdutoEstoque ps ON p.IdProduto = ps.IdProduto
OUTER APPLY (
    SELECT MAX(ped.DataPedido) AS UltimaVenda
    FROM ItemPedido ip
    INNER JOIN Pedido ped ON ip.IdPedido = ped.IdPedido
    WHERE ip.IdProduto = p.IdProduto
) ip_data
WHERE ps.Quantidade > 0
GROUP BY p.IdProduto, p.Nome, c.Nome, ps.Quantidade, p.Preco
HAVING MAX(ip_data.UltimaVenda) IS NULL OR DATEDIFF(day, MAX(ip_data.UltimaVenda), GETDATE()) > 90
ORDER BY ValorEstoque DESC;

-- Rotatividade de estoque por categoria
SELECT 
    c.IdCategoria,
    c.Nome AS Categoria,
    COUNT(p.IdProduto) AS TotalProdutos,
    SUM(ps.Quantidade) AS TotalEstoque,
    AVG(ps.Quantidade) AS EstoqueMedio,
    (SELECT COUNT(DISTINCT ip.IdProduto)
     FROM ItemPedido ip
     INNER JOIN Produto p2 ON ip.IdProduto = p2.IdProduto
     WHERE p2.IdCategoria = c.IdCategoria
     AND ip.IdPedido IN (SELECT IdPedido FROM Pedido WHERE DataPedido >= DATEADD(month, -1, GETDATE()))
    ) AS ProdutosVendidosMes,
    CAST((SELECT COUNT(DISTINCT ip.IdProduto)
          FROM ItemPedido ip
          INNER JOIN Produto p2 ON ip.IdProduto = p2.IdProduto
          WHERE p2.IdCategoria = c.IdCategoria
          AND ip.IdPedido IN (SELECT IdPedido FROM Pedido WHERE DataPedido >= DATEADD(month, -1, GETDATE()))
         ) * 100.0 / NULLIF(COUNT(p.IdProduto), 0) AS DECIMAL(5,2)) AS RotatividadePercentual
FROM Categoria c
LEFT JOIN Produto p ON c.IdCategoria = p.IdCategoria
LEFT JOIN ProdutoEstoque ps ON p.IdProduto = ps.IdProduto
GROUP BY c.IdCategoria, c.Nome
ORDER BY RotatividadePercentual DESC;