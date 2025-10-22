-- RELATÓRIO DE ANÁLISE DE CLIENTES
-- Análise detalhada do comportamento e valor dos clientes

-- Segmentação de clientes por valor e frequência
SELECT 
    c.IdCliente,
    c.Nome AS Cliente,
    c.Tipo,
    c.DataCadastro,
    COUNT(p.IdPedido) AS TotalPedidos,
    SUM(p.ValorTotal) AS ValorTotalGasto,
    AVG(p.ValorTotal) AS TicketMedio,
    DATEDIFF(day, MIN(p.DataPedido), MAX(p.DataPedido)) AS PeriodoAtividade,
    CASE 
        WHEN COUNT(p.IdPedido) > 10 THEN '⚡ Muito Frequente'
        WHEN COUNT(p.IdPedido) > 5 THEN '🔵 Frequente' 
        WHEN COUNT(p.IdPedido) > 1 THEN '🟡 Ocasional'
        ELSE '⚪ Novo'
    END AS Frequencia,
    CASE 
        WHEN SUM(p.ValorTotal) > 5000 THEN '💎 VIP'
        WHEN SUM(p.ValorTotal) > 1000 THEN '🔶 Premium'
        WHEN SUM(p.ValorTotal) > 100 THEN '🔷 Regular'
        ELSE '⚪ Básico'
    END AS ValorSegment
FROM Cliente c
LEFT JOIN Pedido p ON c.IdCliente = p.IdCliente
GROUP BY c.IdCliente, c.Nome, c.Tipo, c.DataCadastro
ORDER BY ValorTotalGasto DESC;

-- Análise de clientes PJ vs PF
SELECT 
    'Pessoa Física' AS TipoCliente,
    COUNT(*) AS TotalClientes,
    AVG(pedidos.TotalPedidos) AS MediaPedidos,
    AVG(pedidos.ValorTotalGasto) AS MediaValorGasto
FROM Cliente c
INNER JOIN ClientePF pf ON c.IdCliente = pf.IdCliente
CROSS APPLY (
    SELECT 
        COUNT(p.IdPedido) AS TotalPedidos,
        SUM(p.ValorTotal) AS ValorTotalGasto
    FROM Pedido p
    WHERE p.IdCliente = c.IdCliente
) pedidos

UNION ALL

SELECT 
    'Pessoa Jurídica' AS TipoCliente,
    COUNT(*) AS TotalClientes,
    AVG(pedidos.TotalPedidos) AS MediaPedidos,
    AVG(pedidos.ValorTotalGasto) AS MediaValorGasto
FROM Cliente c
INNER JOIN ClientePJ pj ON c.IdCliente = pj.IdCliente
CROSS APPLY (
    SELECT 
        COUNT(p.IdPedido) AS TotalPedidos,
        SUM(p.ValorTotal) AS ValorTotalGasto
    FROM Pedido p
    WHERE p.IdCliente = c.IdCliente
) pedidos;

-- Clientes inativos (sem pedidos nos últimos 90 dias)
SELECT 
    c.IdCliente,
    c.Nome AS Cliente,
    c.Tipo,
    MAX(p.DataPedido) AS UltimaCompra,
    DATEDIFF(day, MAX(p.DataPedido), GETDATE()) AS DiasInatividade
FROM Cliente c
LEFT JOIN Pedido p ON c.IdCliente = p.IdCliente
GROUP BY c.IdCliente, c.Nome, c.Tipo
HAVING MAX(p.DataPedido) IS NULL OR DATEDIFF(day, MAX(p.DataPedido), GETDATE()) > 90
ORDER BY DiasInatividade DESC;

-- Preferências de pagamento por tipo de cliente
SELECT 
    c.Tipo AS TipoCliente,
    fp.Tipo AS FormaPagamento,
    COUNT(pg.IdPagamento) AS TotalRegistros,
    CAST(COUNT(pg.IdPagamento) * 100.0 / 
         SUM(COUNT(pg.IdPagamento)) OVER (PARTITION BY c.Tipo) AS DECIMAL(5,2)) AS Percentual
FROM Cliente c
INNER JOIN Pagamento pg ON c.IdCliente = pg.IdCliente
INNER JOIN FormaPagamento fp ON pg.IdFormaPagamento = fp.IdFormaPagamento
WHERE pg.Ativo = 1
GROUP BY c.Tipo, fp.Tipo
ORDER BY c.Tipo, TotalRegistros DESC;