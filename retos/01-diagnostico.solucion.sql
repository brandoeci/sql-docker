/* Soluciones del reto 1.  No las abras antes de intentarlo: el valor del
   diagnostico es saber que NO sabes.  'python calificar.py 01-diagnostico -s N'
   te muestra una sola. */

USE SalesDB;

-- @1
SELECT FirstName, LastName, Score
FROM Sales.Customers
WHERE Country = 'USA'
ORDER BY Score DESC;

-- @2
SELECT Country, COUNT(*) AS cuantos, SUM(Score) AS suma
FROM Sales.Customers
GROUP BY Country
HAVING COUNT(*) > 1
ORDER BY Country;

-- @3
SELECT o.OrderID, c.FirstName, p.Product, o.Sales
FROM Sales.Orders o
INNER JOIN Sales.Customers c ON c.CustomerID = o.CustomerID
INNER JOIN Sales.Products  p ON p.ProductID  = o.ProductID
ORDER BY o.OrderID;

-- @4
SELECT c.CustomerID, c.FirstName
FROM Sales.Customers c
LEFT JOIN Sales.Orders o ON o.CustomerID = c.CustomerID
WHERE o.OrderID IS NULL
ORDER BY c.CustomerID;

-- @5
SELECT CustomerID, FirstName, Score,
       CASE WHEN Score >= 750 THEN 'Alto'
            WHEN Score BETWEEN 1 AND 749 THEN 'Medio'
            ELSE 'Sin score'
       END AS Nivel
FROM Sales.Customers
ORDER BY CustomerID;

-- @6
WITH ordenadas AS (
    SELECT CustomerID, OrderID, OrderDate,
           ROW_NUMBER() OVER (PARTITION BY CustomerID
                              ORDER BY OrderDate DESC, OrderID DESC) AS n
    FROM Sales.Orders
)
SELECT CustomerID, OrderID, OrderDate
FROM ordenadas
WHERE n = 1
ORDER BY CustomerID;

-- @7
SELECT OrderID, OrderDate, Sales,
       SUM(Sales) OVER (ORDER BY OrderDate, OrderID) AS acumulado
FROM Sales.Orders
ORDER BY OrderDate, OrderID;

-- @8
SELECT e.EmployeeID, e.FirstName, j.FirstName AS jefe
FROM Sales.Employees e
LEFT JOIN Sales.Employees j ON j.EmployeeID = e.ManagerID
ORDER BY e.EmployeeID;
