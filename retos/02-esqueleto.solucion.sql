/* Soluciones del bloque 1. Hay mas de una forma de escribir cada una:
   el calificador compara los RESULTADOS, no el texto. */

USE SalesDB;

-- @1  Todos los clientes, pero solo su nombre y su pais.
-- pista: solo SELECT y FROM. Las dos columnas separadas por coma.
SELECT FirstName, Country
FROM Sales.Customers;

-- @2  Los clientes de Alemania ('Germany').
-- pista: WHERE Country = 'Germany'. Sin las comillas simples SQL Server cree
-- pista: que Germany es el nombre de una columna y te dice 'Invalid column name'.
SELECT FirstName, LastName, Score
FROM Sales.Customers
WHERE Country = 'Germany';

-- @3  Los paises sin repetir, en orden alfabetico.
-- pista: DISTINCT va pegado al SELECT, antes de la columna.
SELECT DISTINCT Country
FROM Sales.Customers
ORDER BY Country;

-- @4  Los 3 clientes con el Score mas alto.
-- pista: TOP 3 va despues del SELECT. Y ordena primero: el TOP corta DESPUES
-- pista: de ordenar, asi que sin ORDER BY te da tres cualquiera.
SELECT TOP 3 FirstName, Score
FROM Sales.Customers
ORDER BY Score DESC;

-- @5  Las ordenes con Sales entre 20 y 60.
-- pista: BETWEEN 20 AND 60 incluye el 20 y el 60.
SELECT OrderID, Sales
FROM Sales.Orders
WHERE Sales BETWEEN 20 AND 60
ORDER BY Sales, OrderID;

-- @6  Las ordenes de los productos 101 y 102, sin usar OR.
-- pista: IN (101, 102).
SELECT OrderID, ProductID, Sales
FROM Sales.Orders
WHERE ProductID IN (101, 102)
ORDER BY OrderID;

-- @7  Los clientes cuyo FirstName empieza por M.
-- pista: LIKE 'M%'. El % significa 'cualquier cosa, o nada'.
SELECT FirstName, LastName
FROM Sales.Customers
WHERE FirstName LIKE 'M%'
ORDER BY FirstName;

-- @8  Cuantas ordenes tiene cada cliente.
-- pista: GROUP BY CustomerID, y COUNT(*) en el SELECT.
-- pista: lo que no esta agregado en el SELECT tiene que estar en el GROUP BY.
SELECT CustomerID, COUNT(*) AS cuantas
FROM Sales.Orders
GROUP BY CustomerID
ORDER BY CustomerID;

-- @9  Suma de Sales por OrderStatus, solo los que sumen mas de 200.
-- pista: el filtro va en HAVING, no en WHERE. El WHERE corre ANTES de agrupar,
-- pista: cuando la suma todavia no existe.
SELECT OrderStatus, SUM(Sales) AS total
FROM Sales.Orders
GROUP BY OrderStatus
HAVING SUM(Sales) > 200
ORDER BY OrderStatus;

-- @10 Por producto: conteo y total, solo los de mas de una orden.
-- pista: las seis clausulas de una. En el ORDER BY si puedes usar el alias.
SELECT ProductID, COUNT(*) AS cuantas, SUM(Sales) AS total
FROM Sales.Orders
GROUP BY ProductID
HAVING COUNT(*) > 1
ORDER BY total DESC;
