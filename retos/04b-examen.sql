/* =============================================================================
   EXAMEN DE REPASO - BLOQUES 1, 2 Y 3 MEZCLADOS
   Base: SalesDB.  Diez preguntas.

   El examen anterior (03b) mezclo las clausulas con los joins. Este agrega la
   tercera capa: lo que haces con el VALOR una vez que ya lo trajiste. Un
   reclutador no te pregunta "que hace COALESCE": te pone una consulta que
   necesita un join, un filtro, un agrupado y un CASE a la vez, y mira si
   sabes en que orden van.

   Las piezas que entran aqui, todas ya vistas:

       del bloque 1    SELECT  TOP  WHERE  GROUP BY  HAVING  ORDER BY
                       COUNT  SUM  AVG
       del bloque 2    INNER JOIN  LEFT JOIN  self-join  tres tablas  UNION
       del bloque 3    CONCAT  COALESCE  NULLIF  CAST  ROUND  CASE
                       agregacion condicional

   El orden logico sigue siendo el mapa:

       FROM -> WHERE -> GROUP BY -> HAVING -> SELECT -> ORDER BY

   Y lo que agrega el bloque 3 encima de ese mapa:
     - las funciones de fila (CONCAT, COALESCE, CASE...) corren en el SELECT,
       o sea DESPUES de filtrar y agrupar
     - por eso un CASE puede envolver un COUNT, pero un COUNT no puede
       envolver un CASE que dependa de otra fila
     - el CAST va ADENTRO de la agregacion, no afuera: ROUND(AVG(CAST(...)))

   Y los cuatro errores que te costaron los bloques anteriores:
     1. lee el "Devuelve ..." COMPLETO y en ORDEN. El SELECT es un contrato.
     2. si el enunciado dice "Ordena por ...", ESCRIBE el ORDER BY. Que salga
        ordenado sin el es suerte, no es correcto.
     3. "de mayor a menor" es DESC, y el DESC aplica SOLO a la columna que
        lo lleva al lado.
     4. "no tiene dato" es IS NULL, nunca = 0 ni = ''.

   Las pistas no estan en este archivo a proposito: se piden una por una.

       python calificar.py 04b-examen
       python calificar.py 04b-examen -n 4
       python calificar.py 04b-examen -p 4      la pista
       python calificar.py 04b-examen -s 4      la solucion
============================================================================= */

USE SalesDB;

-- @1  Cada orden con el nombre COMPLETO del cliente y el nombre del producto.
--     Devuelve OrderID, el nombre completo, Product, Sales.
--     Ordena por OrderID.
--     Ojo: Mary no tiene apellido y su fila tiene que aparecer igual.



-- @2  Las ordenes de clientes de USA, clasificadas: 'Alta' si Sales es 50 o
--     mas, 'Baja' si es menos.
--     Devuelve OrderID, FirstName, Sales y la clasificacion.
--     Ordena por OrderID.



-- @3  Por cliente: cuantas ordenes tiene en estado 'Delivered' y cuantas en
--     'Shipped'. Los clientes sin ninguna orden salen con cero en las dos.
--     Devuelve FirstName, entregadas, enviadas.  Ordena por FirstName.



-- @4  El precio unitario de cada orden (Sales dividido por Quantity), con el
--     nombre del producto.
--     Devuelve OrderID, Product y el unitario.  Ordena por OrderID.
--     La orden con Quantity en 0 tiene que salir vacia, no reventar.



-- @5  Por categoria de producto: el promedio de Sales con UN decimal.
--     Solo las categorias con mas de 2 ordenes.
--     Devuelve Category y el promedio.  Ordena por Category.



-- @6  Cada empleado con el nombre de su jefe. El que no tiene jefe muestra
--     el texto 'sin jefe'.
--     Devuelve EmployeeID, FirstName del empleado, y esa columna.
--     Ordena por EmployeeID.



-- @7  Los 3 clientes que mas han comprado en total.
--     Devuelve FirstName y el total, del mas alto al mas bajo.



-- @8  Una sola lista con los nombres completos de TODOS los clientes y TODOS
--     los empleados, sin repetir.
--     Devuelve una sola columna, en orden alfabetico.
--     Pista gratis: esto no es un JOIN.



-- @9  Clasifica a cada cliente por cuantas ordenes tiene:
--       3 o mas    -> 'Frecuente'
--       1 o 2      -> 'Ocasional'
--       ninguna    -> 'Sin compras'
--     Devuelve FirstName, el conteo y la clasificacion.  Ordena por FirstName.



-- @10 Cuanto se vendio por pais del cliente y categoria del producto, pero
--     con la categoria traducida: 'Accessories' -> 'Accesorios' y
--     'Clothing' -> 'Ropa'.
--     Devuelve Country, la categoria traducida y el total.
--     Ordena por Country y por la categoria ORIGINAL (no la traducida).
