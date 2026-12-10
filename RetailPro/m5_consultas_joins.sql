-- =============================================
-- Pre-entrega 5: Consultas con JOINs para el proyecto
-- Autora: Ambar Caucigh
-- Motor utilizado: SQL Server 2025 Express
-- Base: Ventas_Tech_DB (creada en M3)
-- =============================================

USE Ventas_Tech_DB;
GO

-- =============================================
-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: obtener en una sola fila cada venta con su cliente, producto,
-- categoría y ciudad. Es la fuente de datos principal para Power BI:
-- ciudad y categoría permiten agrupar y filtrar.
-- =============================================
SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre                           AS cliente,
    c.ciudad,
    p.nombre_producto                  AS producto,
    cat.nombre_categoria               AS categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario     AS total_venta
FROM ventas v
INNER JOIN clientes   c   ON v.id_cliente   = c.id_cliente
INNER JOIN productos  p   ON v.id_producto  = p.id_producto
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta;
-- Hallazgo: las 10 ventas cruzan correctamente con las 4 tablas (no se pierde ninguna).
-- La categoría Computación concentra la mayor facturación: 4.950 de 6.444 (76,8%).

-- =============================================
-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados que nunca compraron,
-- para que el área de CRM los contacte con una acción de activación.
-- =============================================
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;
-- Hallazgo: la consulta devuelve 0 registros: los 5 clientes registrados compraron al menos
-- una vez. Para CRM no hay clientes inactivos que activar; el foco puede estar en fidelizar.

-- =============================================
-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: identificar artículos del catálogo sin movimiento,
-- para que el área de producto revise su stock, precio o exhibición.
-- =============================================
SELECT
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio
FROM productos p
LEFT JOIN ventas v           ON p.id_producto  = v.id_producto
INNER JOIN categorias cat    ON p.id_categoria = cat.id_categoria
WHERE v.id_venta IS NULL;
-- Hallazgo: la consulta devuelve 0 registros: los 6 productos del catálogo tuvieron ventas.
-- Para el área de producto no hay artículos sin rotación en el período analizado.

-- =============================================
-- Consulta 4: Consolidado por canal (UNION ALL)
-- Propósito: comparar la facturación de dos períodos de marzo 2024.
-- Criterio: como la base no tiene una columna de canal, se crea como valor literal
-- en cada SELECT para identificar el origen: primera parte del mes (5 al 10)
-- y segunda parte (11 al 15). Se usa UNION ALL para que ninguna venta se descarte.
-- =============================================
SELECT
    canal,
    COUNT(*)   AS cantidad_ventas,
    SUM(total) AS total_canal
FROM (
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Período 1 (05 al 10 de marzo)' AS canal
    FROM ventas
    WHERE fecha_venta BETWEEN '2024-03-01' AND '2024-03-10'
    UNION ALL
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Período 2 (11 al 15 de marzo)' AS canal
    FROM ventas
    WHERE fecha_venta BETWEEN '2024-03-11' AND '2024-03-31'
) AS consolidado
GROUP BY canal
ORDER BY total_canal DESC;
-- Hallazgo: el Período 1 facturó 3.620 y el Período 2, 2.824 (5 ventas cada uno).
-- La facturación cayó un 22% en la segunda parte del mes, principalmente porque
-- la venta más grande (2 Laptop Pro 15 por 2.400) ocurrió en el Período 1.
