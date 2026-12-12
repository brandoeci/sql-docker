/* Soluciones del examen de repaso (bloques 1 y 2 mezclados).
   Hay mas de una forma de escribir cada una: el calificador compara los
   RESULTADOS, no el texto. */

USE SalesDB;

-- @1  Las ordenes de productos de la categoria 'Clothing'. Devuelve OrderID,
--     Product, Sales, de la venta mas alta a la mas baja.
-- pista: la Category vive en Products, no en Orders: hay que cruzar las dos.
-- pista: el filtro es por una columna normal, no por una agregacion -> WHERE.
-- pista: "de la mas alta a la mas baja" es DESC.
SELECT   o.OrderID, p.Product, o.Sales
FROM     Sales.Orders o
INNER JOIN Sales.Products p
         ON p.ProductID = o.ProductID
WHERE    p.Category = 'Clothing'
ORDER BY o.Sales DESC;

-- @2  Los paises que han comprado algo de 'Accessories', sin repetir, en orden
--     alfabetico.
-- pista: Country esta en Customers y Category en Products. Son TRES tablas,
-- pista: porque Orders es el puente entre esas dos.
-- pista: "sin repetir" es DISTINCT, pegado al SELECT.
SELECT DISTINCT c.Country
FROM     Sales.Orders o
INNER JOIN Sales.Customers c
         ON c.CustomerID = o.CustomerID
INNER JOIN Sales.Products p
         ON p.ProductID = o.ProductID
WHERE    p.Category = 'Accessories'
ORDER BY c.Country;

-- @3  Las 3 ordenes mas grandes por valor, con el nombre del cliente. Devuelve
--     OrderID, FirstName, Sales. De mayor a menor; si empatan, OrderID menor
--     primero.
-- pista: TOP va pegado al SELECT, y es el ORDER BY el que decide cuales son
-- pista: "las 3". Sin ORDER BY, TOP te da 3 cualesquiera.
-- pista: el desempate es una segunda columna en el ORDER BY, tras una coma.
-- pista: aqui el desempate importa de verdad: dos ordenes valen 60.
SELECT   TOP 3 o.OrderID, c.FirstName, o.Sales
FROM     Sales.Orders o
INNER JOIN Sales.Customers c
         ON c.CustomerID = o.CustomerID
ORDER BY o.Sales DESC, o.OrderID;

-- @4  Las ordenes con valor entre 20 y 60 (incluidos), con el nombre del
--     producto. Devuelve OrderID, Product, Sales, ordenado por OrderID.
-- pista: BETWEEN incluye los dos extremos, asi que no hace falta escribir
-- pista: dos condiciones con AND. BETWEEN 20 AND 60.
SELECT   o.OrderID, p.Product, o.Sales
FROM     Sales.Orders o
INNER JOIN Sales.Products p
         ON p.ProductID = o.ProductID
WHERE    o.Sales BETWEEN 20 AND 60
ORDER BY o.OrderID;

-- @5  Las ordenes cuyo CLIENTE tiene nombre que empieza por M. Devuelve
--     OrderID, FirstName, Product, ordenado por OrderID.
-- pista: LIKE 'M%'. El % significa "lo que sea, de cualquier largo".
-- pista: ojo, el CLIENTE, no el vendedor: Orders tiene CustomerID y
-- pista: SalesPersonID, y son columnas distintas.
-- pista: la collation es CI (case insensitive), asi que 'M%' y 'm%' dan igual.
SELECT   o.OrderID, c.FirstName, p.Product
FROM     Sales.Orders o
INNER JOIN Sales.Customers c
         ON c.CustomerID = o.CustomerID
INNER JOIN Sales.Products p
         ON p.ProductID = o.ProductID
WHERE    c.FirstName LIKE 'M%'
ORDER BY o.OrderID;

-- @6  Cuantas ordenes tiene cada cliente, contando a los que no tienen ninguna
--     (esos con cero). Devuelve FirstName y el conteo, de mayor a menor; si
--     empatan, alfabetico.
-- pista: "tambien los que no tienen" -> LEFT JOIN, y Customers va en el FROM,
-- pista: porque LEFT JOIN protege a la tabla de la izquierda.
-- pista: COUNT(*) le daria 1 al cliente sin ordenes, porque cuenta la fila
-- pista: falsa que inventa el LEFT JOIN. COUNT(columna) ignora los NULL, asi
-- pista: que COUNT(o.OrderID) es el que da cero. Esa es toda la pregunta.
SELECT   c.FirstName, COUNT(o.OrderID) AS Ordenes
FROM     Sales.Customers c
LEFT JOIN Sales.Orders o
         ON o.CustomerID = c.CustomerID
GROUP BY c.FirstName
ORDER BY COUNT(o.OrderID) DESC, c.FirstName;

-- @7  Total vendido por categoria de producto Y pais del cliente, solo las
--     combinaciones que pasen de 100. Devuelve Category, Country y el total,
--     ordenado por Category y Country.
-- pista: tres tablas, y el GROUP BY lleva DOS columnas separadas por coma.
-- pista: "las que pasen de 100" es una condicion sobre la agregacion, asi que
-- pista: va en HAVING, no en WHERE. En el WHERE todavia no hay grupos.
-- pista: el HAVING repite la misma agregacion del SELECT.
SELECT   p.Category, c.Country, SUM(o.Sales) AS Total
FROM     Sales.Orders o
INNER JOIN Sales.Products p
         ON p.ProductID = o.ProductID
INNER JOIN Sales.Customers c
         ON c.CustomerID = o.CustomerID
GROUP BY p.Category, c.Country
HAVING   SUM(o.Sales) > 100
ORDER BY p.Category, c.Country;

-- @8  Cuantos subordinados directos tiene cada jefe. Devuelve el FirstName del
--     JEFE y el conteo, de mayor a menor; si empatan, alfabetico.
-- pista: self-join, igual que la 5 del bloque anterior, mas un GROUP BY.
-- pista: agrupas por el JEFE y cuentas EMPLEADOS. Si inviertes los alias del
-- pista: ON te sale el conteo al reves y no falla nada: error silencioso.
-- pista: aqui INNER JOIN esta bien: a quien no es jefe de nadie no hay que
-- pista: contarlo, no tiene subordinados que mostrar.
SELECT   j.FirstName, COUNT(e.EmployeeID) AS Subordinados
FROM     Sales.Employees j
INNER JOIN Sales.Employees e
         ON e.ManagerID = j.EmployeeID
GROUP BY j.FirstName
ORDER BY COUNT(e.EmployeeID) DESC, j.FirstName;

-- @9  Los clientes de USA que nunca han comprado nada. Devuelve CustomerID,
--     FirstName, ordenado por CustomerID.
-- pista: anti-join (LEFT JOIN + IS NULL) y ADEMAS un filtro por pais.
-- pista: las dos condiciones van en el mismo WHERE, unidas por AND.
-- pista: el IS NULL mira una columna de Orders; el pais, una de Customers.
SELECT   c.CustomerID, c.FirstName
FROM     Sales.Customers c
LEFT JOIN Sales.Orders o
         ON o.CustomerID = c.CustomerID
WHERE    o.OrderID IS NULL
  AND    c.Country = 'USA'
ORDER BY c.CustomerID;

-- @10 Los CustomerID de clientes de Germany que compraron en LAS DOS tablas:
--     en Sales.Orders y tambien en Sales.OrdersArchive. Devuelve CustomerID,
--     ordenado por CustomerID.
-- pista: la consulta de arriba es un JOIN con WHERE; la de abajo es un SELECT
-- pista: simple sobre OrdersArchive.
-- pista: el operador de conjuntos va SOLO, sin ON y sin condicion de ninguna
-- pista: clase, entre las dos consultas.
-- pista: el ORDER BY va al final de todo y SIN prefijo de tabla, porque el
-- pista: resultado ya no pertenece a ninguna de las dos.
SELECT   o.CustomerID
FROM     Sales.Orders o
INNER JOIN Sales.Customers c
         ON c.CustomerID = o.CustomerID
WHERE    c.Country = 'Germany'
INTERSECT
SELECT   oa.CustomerID
FROM     Sales.OrdersArchive oa
ORDER BY CustomerID;
