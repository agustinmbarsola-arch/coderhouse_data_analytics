use TechStore_Clase4;

-- CONSULTA 1

    SELECT YEAR(fecha_venta) AS anio,
          MONTH(fecha_venta) AS mes,
          SUM(cantidad*precio_unitario) AS total_facturado,
          COUNT(id_venta) AS cantidad_pedidos,
          CAST(AVG(cantidad*precio_unitario) AS DECIMAL(10,2))
             AS ticket_promedio
    FROM ventas
    GROUP BY YEAR(fecha_venta), MONTH(fecha_venta)
    ORDER BY anio, mes;

--CONSULTA 2

SELECT TOP 5 id_producto,
      SUM(cantidad) AS unidades_vendidas,
      SUM(cantidad*precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;

--CONSULTA 3

SELECT id_cliente,
     COUNT(id_venta) AS cantidad_pedidos,
     SUM(cantidad*precio_unitario) AS total_gastado
FROM ventas
WHERE id_cliente IS NOT NULL
GROUP BY id_cliente 
HAVING COUNT(id_venta) > 1
ORDER BY cantidad_pedidos DESC;

--CONSULTA 4

WITH ventas_mensuales AS (
   SELECT YEAR(fecha_venta) AS anio, MONTH(fecha_venta) AS mes,
       SUM(cantidad * precio_unitario) AS total_mes
   FROM ventas
   WHERE fecha_venta > '20260101'
   GROUP BY YEAR(fecha_venta), MONTH(fecha_venta) )

SELECT anio, mes, total_mes,
CASE WHEN total_mes >= (SELECT AVG(total_mes) FROM ventas_mensuales)
     THEN 'Por encima' ELSE 'Por debajo'
  END AS evaluacion_promedio
FROM ventas_mensuales
ORDER BY anio, mes;

-- BLOQUE DE CIERRE: Los 3 hallazgos concretos

-- Hallazgo 1 (Resumen mensual): Mayo de 2026 fue el mes de mayor
-- facturación del período (3.450,00 con 6 pedidos), seguido por
-- febrero de 2026 (2.900,00 con 3 pedidos). En el otro extremo,
-- abril de 2026 fue el mes de menor facturación (1.790,00) pese a
-- tener 5 pedidos. Esto muestra que el volumen de pedidos no
-- explica por sí solo la facturación: enero facturó 2.790,00 con
-- solo 3 pedidos, mientras que abril facturó 1.790,00 con 5.
--
-- Hallazgo 2 (Ranking de productos): El producto 1 (Laptop Pro 15)
-- es el que más factura del catálogo, con 11.950,00 en 10 unidades
-- vendidas, muy por encima del resto. En contraste, el producto 5
-- es el que más unidades vende (13) pero el que menos factura
-- (650,00): vender más unidades no implica mayor facturación. El
-- producto 3 vende las mismas 10 unidades que el producto 1 pero
-- factura apenas 800,00, lo que evidencia que el precio unitario es
-- el factor determinante del ingreso, no el volumen.
--
-- Hallazgo 3 (Clientes recurrentes): El cliente 101 es el que más
-- gasta del período (4.360,00 en 6 pedidos), seguido por el cliente
-- 103 (3.810,00 en 6 pedidos). Sin embargo, el cliente 104 gasta
-- 3.180,00 en solo 4 pedidos, con un ticket promedio por pedido
-- (795,00) superior al del cliente 101 (726,67): menos pedidos no
-- significa menor valor. El cliente 107 es el de menor gasto
-- (1.350,00 en 2 pedidos), lo que sugiere que la recurrencia no
-- garantiza por sí sola un mayor valor de compra.