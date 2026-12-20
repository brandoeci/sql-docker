/* =============================================================================
   SOLUCIONES - EXAMEN DE REPASO DE LOS BLOQUES 1, 2 Y 3
   Verificadas contra el motor el 2026-12-19.
   Filas esperadas: 10, 6, 5, 10, 2, 5, 3, 8, 5, 4.
============================================================================= */

USE SalesDB;

-- @1  Cada orden con el nombre completo del cliente y el producto.
-- pista: son TRES tablas: Orders al centro, Customers y Products a los lados.
-- pista: para el nombre completo usa CONCAT, no el +: Mary no tiene apellido
-- pista: y con el + su fila entera sale en NULL.
-- pista: INNER JOIN, no LEFT: todas las ordenes tienen cliente y producto.
SELECT     o.OrderID, CONCAT(c.FirstName, ' ', c.LastName) AS cliente,
           p.Product, o.Sales
FROM       Sales.Orders o
INNER JOIN Sales.Customers c ON c.CustomerID = o.CustomerID
INNER JOIN Sales.Products  p ON p.ProductID  = o.ProductID
ORDER BY   o.OrderID;

-- @2  Ordenes de USA clasificadas por monto.
-- pista: el WHERE filtra el pais, el CASE clasifica el monto. Son cosas
-- pista: distintas: el WHERE saca filas, el CASE solo las etiqueta.
-- pista: 'Alta' si Sales >= 50. Ojo que dice "50 o mas", asi que va >= y no >.
-- pista: el CASE es la cuarta columna del SELECT, no una clausula aparte.
SELECT     o.OrderID, c.FirstName, o.Sales,
           CASE WHEN o.Sales >= 50 THEN 'Alta' ELSE 'Baja' END AS clasificacion
FROM       Sales.Orders o
INNER JOIN Sales.Customers c ON c.CustomerID = o.CustomerID
WHERE      c.Country = 'USA'
ORDER BY   o.OrderID;

-- @3  Entregadas y enviadas por cliente.
-- pista: agregacion condicional: un CASE DENTRO de un SUM, uno por columna.
-- pista: el WHERE no sirve aqui. Si filtras por 'Delivered' pierdes las
-- pista: 'Shipped', y necesitas las dos cuentas en la MISMA fila.
-- pista: LEFT JOIN desde Customers para que Anna salga con 0 y 0.
SELECT    c.FirstName,
          SUM(CASE WHEN o.OrderStatus = 'Delivered' THEN 1 ELSE 0 END) AS entregadas,
          SUM(CASE WHEN o.OrderStatus = 'Shipped'   THEN 1 ELSE 0 END) AS enviadas
FROM      Sales.Customers c
LEFT JOIN Sales.Orders o ON o.CustomerID = c.CustomerID
GROUP BY  c.FirstName
ORDER BY  c.FirstName;

-- @4  Precio unitario con el nombre del producto.
-- pista: NULLIF(Quantity, 0) convierte el 0 en NULL, y dividir por NULL da
-- pista: NULL en vez de tumbar la consulta.
-- pista: NO le pongas CAST: las divisiones dan exactas y el CAST te sacaria
-- pista: 15.0000000000000 en vez de 15.
SELECT     o.OrderID, p.Product, o.Sales / NULLIF(o.Quantity, 0) AS unitario
FROM       Sales.Orders o
INNER JOIN Sales.Products p ON p.ProductID = o.ProductID
ORDER BY   o.OrderID;

-- @5  Promedio por categoria, solo las de mas de 2 ordenes.
-- pista: el CAST va ADENTRO del AVG. ROUND(AVG(Sales),1) llega tarde: el AVG
-- pista: ya devolvio un entero y el ROUND no tiene nada que recuperar.
-- pista: "mas de 2 ordenes" es HAVING COUNT(*) > 2, no WHERE: cuenta grupos.
-- pista: INNER JOIN, para que Socks (que nunca se vendio) no entre.
SELECT     p.Category, ROUND(AVG(CAST(o.Sales AS FLOAT)), 1) AS promedio
FROM       Sales.Products p
INNER JOIN Sales.Orders o ON o.ProductID = p.ProductID
GROUP BY   p.Category
HAVING     COUNT(*) > 2
ORDER BY   p.Category;

-- @6  Cada empleado con el nombre de su jefe, o 'sin jefe'.
-- pista: self-join: la MISMA tabla dos veces, con dos alias distintos.
-- pista: el ON va e.ManagerID = jefe.EmployeeID.
-- pista: LEFT JOIN para que Frank no desaparezca, y COALESCE para el texto.
SELECT    e.EmployeeID, e.FirstName,
          COALESCE(j.FirstName, 'sin jefe') AS jefe
FROM      Sales.Employees e
LEFT JOIN Sales.Employees j ON j.EmployeeID = e.ManagerID
ORDER BY  e.EmployeeID;

-- @7  Los 3 clientes que mas compraron.
-- pista: TOP 3 con ORDER BY SUM(o.Sales) DESC. El TOP se aplica DESPUES de
-- pista: ordenar, asi que sin el DESC te trae los tres que menos compraron.
-- pista: no lleva HAVING: no estas filtrando grupos, estas cortando la lista.
SELECT     TOP 3 c.FirstName, SUM(o.Sales) AS total
FROM       Sales.Customers c
INNER JOIN Sales.Orders o ON o.CustomerID = c.CustomerID
GROUP BY   c.FirstName
ORDER BY   SUM(o.Sales) DESC;

-- @8  Clientes y empleados en una sola lista, sin repetir.
-- pista: UNION, no JOIN. El JOIN pega COLUMNAS, el UNION apila FILAS.
-- pista: UNION ya quita los repetidos solo; UNION ALL no.
-- pista: Kevin Brown esta en las dos tablas y sale una sola vez.
-- pista: el ORDER BY va una sola vez al final, SIN prefijo de tabla.
SELECT   CONCAT(FirstName, ' ', LastName) AS nombre
FROM     Sales.Customers
UNION
SELECT   CONCAT(FirstName, ' ', LastName)
FROM     Sales.Employees
ORDER BY nombre;

-- @9  Clasificar clientes por cantidad de ordenes.
-- pista: el CASE envuelve al COUNT. Se puede: el SELECT corre DESPUES del
-- pista: GROUP BY, asi que cuando el CASE pregunta, el conteo ya existe.
-- pista: COUNT(o.OrderID), no COUNT(*): con LEFT JOIN el (*) le daria 1 a
-- pista: Anna, que no tiene ninguna orden.
-- pista: el 3 va ANTES que el 1: gana el primer WHEN verdadero.
SELECT    c.FirstName, COUNT(o.OrderID) AS ordenes,
          CASE WHEN COUNT(o.OrderID) >= 3 THEN 'Frecuente'
               WHEN COUNT(o.OrderID) >= 1 THEN 'Ocasional'
               ELSE 'Sin compras'
          END AS tipo
FROM      Sales.Customers c
LEFT JOIN Sales.Orders o ON o.CustomerID = c.CustomerID
GROUP BY  c.FirstName
ORDER BY  c.FirstName;

-- @10 Total por pais y categoria, con la categoria traducida.
-- pista: agrupa por p.Category (la original) y pon el CASE en el SELECT.
-- pista: agrupar por el CASE tambien funciona, pero entonces el ORDER BY
-- pista: ordenaria por la traduccion: 'Accesorios' y 'Ropa' quedan en otro
-- pista: orden alfabetico que 'Accessories' y 'Clothing'. Aqui coinciden por
-- pista: casualidad, pero el habito correcto es agrupar por la columna real.
-- pista: la forma corta del CASE sirve: CASE p.Category WHEN 'x' THEN ...
SELECT     c.Country,
           CASE p.Category WHEN 'Accessories' THEN 'Accesorios'
                           WHEN 'Clothing'    THEN 'Ropa'
           END AS categoria,
           SUM(o.Sales) AS total
FROM       Sales.Orders o
INNER JOIN Sales.Customers c ON c.CustomerID = o.CustomerID
INNER JOIN Sales.Products  p ON p.ProductID  = o.ProductID
GROUP BY   c.Country, p.Category
ORDER BY   c.Country, p.Category;
