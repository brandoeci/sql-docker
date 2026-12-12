/* Soluciones del bloque 2. El calificador compara resultados, no texto:
   si lo resolviste de otra forma y da las mismas filas, esta bien. */

USE SalesDB;

-- @1  Cada orden con el nombre del producto.
-- pista: INNER JOIN Sales.Products p ON p.ProductID = o.ProductID
SELECT o.OrderID, p.Product, o.Sales
FROM Sales.Orders o
INNER JOIN Sales.Products p ON p.ProductID = o.ProductID
ORDER BY o.OrderID;

-- @2  Cada producto con sus ordenes, incluidos los que no tienen.
-- pista: LEFT JOIN, y la tabla IZQUIERDA tiene que ser Products: es la que
-- pista: quieres completa. Salen 11 filas, no 10: las 10 ordenes mas Socks,
-- pista: que no se vendio nunca y aparece con OrderID en NULL.
SELECT p.ProductID, p.Product, o.OrderID
FROM Sales.Products p
LEFT JOIN Sales.Orders o ON o.ProductID = p.ProductID
ORDER BY p.ProductID, o.OrderID;

-- @3  Los productos que nunca se vendieron.
-- pista: la 2 mas WHERE o.OrderID IS NULL. Eso se llama anti-join.
-- pista: con un INNER JOIN es imposible: el INNER justamente bota esas filas.
SELECT p.ProductID, p.Product
FROM Sales.Products p
LEFT JOIN Sales.Orders o ON o.ProductID = p.ProductID
WHERE o.OrderID IS NULL;

-- @4  Cada orden con cliente y producto.
-- pista: un JOIN debajo del otro. Los dos cuelgan de Orders.
SELECT o.OrderID, c.FirstName, p.Product, o.Sales
FROM Sales.Orders o
INNER JOIN Sales.Customers c ON c.CustomerID = o.CustomerID
INNER JOIN Sales.Products p ON p.ProductID = o.ProductID
ORDER BY o.OrderID;

-- @5  Cada empleado con el nombre de su jefe.
-- pista: la misma tabla dos veces, alias distintos: e para el empleado,
-- pista: j para el jefe. El ON es j.EmployeeID = e.ManagerID.
-- pista: LEFT, no INNER, porque Frank no tiene jefe y tiene que salir.
SELECT e.EmployeeID, e.FirstName, j.FirstName AS jefe
FROM Sales.Employees e
LEFT JOIN Sales.Employees j ON j.EmployeeID = e.ManagerID
ORDER BY e.EmployeeID;

-- @6  Total vendido por pais del cliente.
-- pista: el JOIN trae el pais, el GROUP BY agrupa por el.
-- pista: Country va en el GROUP BY porque no esta agregado.
SELECT c.Country, SUM(o.Sales) AS total
FROM Sales.Orders o
INNER JOIN Sales.Customers c ON c.CustomerID = o.CustomerID
GROUP BY c.Country
ORDER BY total DESC;

-- @7  Ordenes por categoria, solo las de mas de 3.
-- pista: JOIN + GROUP BY + HAVING. El filtro del conteo va en HAVING.
SELECT p.Category, COUNT(*) AS cuantas
FROM Sales.Orders o
INNER JOIN Sales.Products p ON p.ProductID = o.ProductID
GROUP BY p.Category
HAVING COUNT(*) > 3
ORDER BY p.Category;

-- @8  Cada orden con el nombre del vendedor.
-- pista: el mismo JOIN de siempre, pero por SalesPersonID contra EmployeeID.
-- pista: la trampa es emparejar contra CustomerID por costumbre.
SELECT o.OrderID, e.FirstName AS vendedor, o.Sales
FROM Sales.Orders o
INNER JOIN Sales.Employees e ON e.EmployeeID = o.SalesPersonID
ORDER BY o.OrderID;

-- @9  Los clientes que estan en las dos tablas.
-- pista: INTERSECT entre dos SELECT. Quita los repetidos solo.
SELECT CustomerID FROM Sales.Orders
INTERSECT
SELECT CustomerID FROM Sales.OrdersArchive
ORDER BY CustomerID;

-- @10 Los clientes de Orders que no estan en el archivo.
-- pista: EXCEPT. El orden de los dos SELECT importa: EXCEPT no es simetrico.
SELECT CustomerID FROM Sales.Orders
EXCEPT
SELECT CustomerID FROM Sales.OrdersArchive
ORDER BY CustomerID;
