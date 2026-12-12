/* Soluciones del bloque 3. */

USE SalesDB;

-- @1  Nombre completo en una columna.
-- pista: CONCAT(FirstName, ' ', LastName). CONCAT trata el NULL como vacio,
-- pista: asi que Mary sale como 'Mary'. Si usas FirstName + ' ' + LastName,
-- pista: la fila de Mary sale en NULL completa: el + se envenena con el NULL.
SELECT CustomerID, CONCAT(FirstName, ' ', LastName) AS nombre
FROM Sales.Customers
ORDER BY CustomerID;

-- @2  Paises en mayusculas, sin repetir.
-- pista: UPPER() por fuera, DISTINCT pegado al SELECT.
SELECT DISTINCT UPPER(Country) AS pais
FROM Sales.Customers
ORDER BY pais;

-- @3  El apellido, o 'sin apellido'.
-- pista: COALESCE(LastName, 'sin apellido'). Tambien sirve ISNULL(), pero
-- pista: COALESCE es el estandar y acepta mas de dos argumentos.
SELECT CustomerID, FirstName, COALESCE(LastName, 'sin apellido') AS apellido
FROM Sales.Customers
ORDER BY CustomerID;

-- @4  Precio unitario sin reventar con la division por cero.
-- pista: Sales / NULLIF(Quantity, 0). NULLIF convierte el 0 en NULL, y
-- pista: dividir por NULL da NULL en vez de tumbar la consulta.
SELECT OrderID, Sales, Quantity, Sales / NULLIF(Quantity, 0) AS unitario
FROM Sales.Orders
ORDER BY OrderID;

-- @5  Clasificar productos por precio.
-- pista: CASE evalua en orden y se queda con el PRIMER WHEN que se cumple.
-- pista: por eso 'Caro' va primero: si pusieras >= 15 arriba, el de 30
-- pista: tambien lo cumple y saldria 'Medio'.
SELECT ProductID, Product, Price,
       CASE WHEN Price >= 25 THEN 'Caro'
            WHEN Price >= 15 THEN 'Medio'
            ELSE 'Barato'
       END AS nivel
FROM Sales.Products
ORDER BY ProductID;

-- @6  El genero escrito completo.
-- pista: la forma corta del CASE sirve cuando comparas siempre contra lo
-- pista: mismo: CASE Gender WHEN 'M' THEN ... WHEN 'F' THEN ... END
SELECT EmployeeID, FirstName,
       CASE Gender WHEN 'M' THEN 'Masculino'
                   WHEN 'F' THEN 'Femenino'
       END AS genero
FROM Sales.Employees
ORDER BY EmployeeID;

-- @7  Agregacion condicional: con score y sin score, por pais.
-- pista: SUM(CASE WHEN Score IS NOT NULL THEN 1 ELSE 0 END)
-- pista: el CASE convierte cada fila en un 1 o un 0, y el SUM los cuenta.
-- pista: con COUNT no funciona igual: COUNT cuenta todo lo que no sea NULL,
-- pista: incluido el 0.
SELECT Country,
       SUM(CASE WHEN Score IS NOT NULL THEN 1 ELSE 0 END) AS con_score,
       SUM(CASE WHEN Score IS NULL THEN 1 ELSE 0 END) AS sin_score
FROM Sales.Customers
GROUP BY Country
ORDER BY Country;

-- @8  Promedio de Sales por producto, con un decimal.
-- pista: hay que sacar el entero de en medio ANTES de promediar:
-- pista: ROUND(AVG(CAST(Sales AS FLOAT)), 1).
-- pista: si haces ROUND(AVG(Sales), 1) el AVG ya te dio un entero y el
-- pista: redondeo no tiene nada que recuperar. El producto 104 lo delata:
-- pista: su promedio real es 37.5 y el entero te da 37.
SELECT ProductID, ROUND(AVG(CAST(Sales AS FLOAT)), 1) AS promedio
FROM Sales.Orders
GROUP BY ProductID
ORDER BY ProductID;

-- @9  Las tres primeras letras y el largo del nombre.
-- pista: LEFT(Product, 3) y LEN(Product).
SELECT Product, LEFT(Product, 3) AS tres, LEN(Product) AS largo
FROM Sales.Products
ORDER BY Product;

-- @10 Score descendente, pero los NULL de ultimas.
-- pista: dos criterios en el ORDER BY. El primero es un CASE que da 0 si
-- pista: hay score y 1 si no hay: ordena los 0 antes que los 1. El segundo
-- pista: ya es el Score DESC dentro de cada grupo.
SELECT CustomerID, FirstName, Score
FROM Sales.Customers
ORDER BY CASE WHEN Score IS NULL THEN 1 ELSE 0 END, Score DESC;
