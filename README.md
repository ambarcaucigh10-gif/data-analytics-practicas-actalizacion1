# RetailPro · Proyecto integrador de Data Analytics (Coderhouse)

**Autora:** Ambar Caucigh

Proyecto de análisis de ventas de una cadena de tecnología. El objetivo es entender **por qué bajaron las ventas** y **en qué productos y regiones se concentra la caída**, para que el equipo comercial pueda decidir dónde actuar.

## Herramientas

- **SQL Server 2025 Express** y **SQL Server Management Studio (SSMS)**: base de datos y consultas.
- **Power BI Desktop**: limpieza de datos (Power Query), modelo y dashboard.
- **GitHub**: versionado y entrega de los scripts.

## Estructura del repositorio

| Archivo | Módulo | Contenido |
|---|---|---|
| `RetailPro/ventas_tech_db.sql` | M3 | Crea la base `Ventas_Tech_DB` (4 tablas normalizadas en 3NF) y carga los datos iniciales |
| `RetailPro/m4_consultas_negocio.sql` | M4 | Métricas de negocio: resumen mensual, ranking de productos, clientes recurrentes y comparación contra el promedio |
| `RetailPro/m5_consultas_joins.sql` | M5 | Vista enriquecida con JOINs, clientes y productos sin ventas, y consolidado con UNION ALL |
| `RetailPro/m10_validacion_estadistica.sql` | M10 | Media, mediana, desvío estándar y detección de outliers con el método IQR |

## Modelo de datos

Esquema estrella con una tabla de hechos y tres dimensiones:

- `ventas` (hechos) → `clientes`, `productos`
- `productos` → `categorias`

## Cómo ejecutar los scripts

1. Abrir SSMS y conectarse al servidor local (`.\SQLEXPRESS`, autenticación de Windows, tildando **Certificado de servidor de confianza**).
2. Ejecutar **primero** `ventas_tech_db.sql` con **F5**: crea la base si no existe y es
