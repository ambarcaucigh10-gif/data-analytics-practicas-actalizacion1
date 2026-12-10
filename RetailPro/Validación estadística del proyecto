-- =============================================
-- Pre-entrega 10: Validación estadística del proyecto
-- Autora: Ambar Caucigh
-- Motor utilizado: SQL Server 2025 Express
-- Nota: en SQL Server, PERCENTILE_CONT requiere OVER() y el desvío
-- estándar muestral se calcula con STDEV (en PostgreSQL: STDDEV_SAMP).
-- =============================================

USE Ventas_Tech_DB;
GO

-- =============================================
-- PARTE 1: Consistencia de ventas (caso guiado)
-- =============================================
DROP TABLE IF EXISTS ventas_semana;
CREATE TABLE ventas_semana (
    sucursal VARCHAR(20)   NOT NULL,
    venta    DECIMAL(10,2) NOT NULL
);
INSERT INTO ventas_semana (sucursal, venta) VALUES
  ('Norte', 500), ('Norte', 510), ('Norte', 490), ('Norte', 505), ('Norte', 495),
  ('Sur',   100), ('Sur',   900), ('Sur',    50), ('Sur',  1200), ('Sur',   250);

-- Media, rango y desviación estándar muestral por sucursal
SELECT
    sucursal,
    AVG(venta)              AS media,
    MAX(venta) - MIN(venta) AS rango,
    STDEV(venta)            AS desvio_muestral
FROM ventas_semana
GROUP BY sucursal;
-- Resultados:
--   Norte: media 500 | rango 20    | desvío muestral ≈ 7,91
--   Sur:   media 500 | rango 1.150 | desvío muestral ≈ 518,41
-- Conclusión:
--   Ambas sucursales venden en promedio lo mismo (500), pero Norte es mucho más estable:
--   sus ventas diarias se alejan solo ≈ 8 USD de la media, contra ≈ 518 USD en Sur.
--   Preferiría gestionar Norte, porque su previsibilidad facilita planificar stock y personal.

-- =============================================
-- PARTE 2: Validación estadística de RetailPro (tabla ventas)
-- El total de cada venta se calcula como cantidad * precio_unitario.
-- =============================================

-- 2a) Ticket promedio real vs. representativo: media vs. mediana
SELECT DISTINCT
    AVG(cantidad * precio_unitario) OVER () AS media,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY cantidad * precio_unitario) OVER () AS mediana
FROM ventas;
-- Resultados: media = 644,40 | mediana = 385,00
-- Interpretación:
--   La media es un 67% más alta que la mediana. La distribución está sesgada a la derecha:
--   pocas ventas muy grandes (las de Laptop Pro 15) empujan el promedio hacia arriba.
--   El KPI de Ticket Promedio (644,40) NO es representativo de una compra típica:
--   la mitad de las ventas fue de 385 o menos.

-- 2b) Detección de outliers con el método IQR: cuartiles y límites
WITH totales AS (
    SELECT id_venta, id_cliente, id_producto, cantidad, precio_unitario,
           cantidad * precio_unitario AS total_venta
    FROM ventas
),
q AS (
    SELECT DISTINCT
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_venta) OVER () AS q1,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_venta) OVER () AS q3
    FROM totales
)
SELECT
    q1,
    q3,
    q3 - q1                   AS iqr,
    q1 - 1.5 * (q3 - q1)      AS limite_inferior,
    q3 + 1.5 * (q3 - q1)      AS limite_superior
FROM q;
-- Resultados: Q1 = 228 | Q3 = 787,50 | IQR = 559,50
--             Límite inferior = -611,25 | Límite superior = 1.626,75

-- Ventas que quedan fuera de los límites (outliers)
WITH totales AS (
    SELECT id_venta, id_cliente, id_producto, cantidad, precio_unitario,
           cantidad * precio_unitario AS total_venta
    FROM ventas
),
q AS (
    SELECT DISTINCT
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_venta) OVER () AS q1,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_venta) OVER () AS q3
    FROM totales
)
SELECT t.*
FROM totales t
CROSS JOIN q
WHERE t.total_venta < q.q1 - 1.5 * (q.q3 - q.q1)
   OR t.total_venta > q.q3 + 1.5 * (q.q3 - q.q1);
-- Resultado: 1 outlier -> venta 1 (cliente 1, 2 unidades de Laptop Pro 15 a 1.200) = 2.400.
-- Interpretación:
--   No es un error de carga: cantidad y precio coinciden con el catálogo (Laptop Pro 15 = 1.200).
--   Es un evento legítimo de negocio (una compra de alto valor). No se elimina, pero se
--   aclara su efecto: por sí sola representa el 37% de la facturación del período (2.400 de 6.444).
--   No hay outliers por debajo: el límite inferior es negativo.

-- 2c) Conexión con el dashboard (boceto de M7)
--   - El KPI "Ticket promedio" del dashboard (644,40) está inflado por la venta outlier.
--     Ajuste: mostrar también la mediana (385) como "Ticket típico", o agregar una nota.
--   - Ajuste de título narrativo: en lugar de "Ticket promedio", usar
--     "El ticket promedio es US$ 644, pero la compra típica es de US$ 385
--      (una venta de laptops eleva el promedio)".
--   - La conclusión de que Computación lidera la facturación se confirma, pero depende
--     en gran parte de una sola operación: conviene monitorearla y no tomarla como tendencia.
