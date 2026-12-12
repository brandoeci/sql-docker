/* =============================================================================
   BLOQUE 1 - EL ESQUELETO
   Base: SalesDB.  Diez preguntas, una sola tabla cada una. Ningun JOIN.

   El esqueleto completo, y el orden en que el MOTOR lo ejecuta:

       SELECT   columnas          <- se ejecuta de 5o
       FROM     tabla             <- 1o
       WHERE    filtro de filas   <- 2o
       GROUP BY columnas          <- 3o
       HAVING   filtro de grupos  <- 4o
       ORDER BY columnas          <- 6o

   Por eso un alias del SELECT sirve en el ORDER BY y no sirve en el WHERE.

   Escribe tu consulta debajo de cada enunciado, guarda con Ctrl+S, y:

       cd C:\Users\Asus Tuf Gaming\cursos\sql-docker
       python calificar.py 02-esqueleto           todas
       python calificar.py 02-esqueleto -n 4      solo la 4
       python calificar.py 02-esqueleto -p 4      la pista de la 4
       python calificar.py 02-esqueleto -s 4      la solucion de la 4

   Las tablas: Sales.Customers, Sales.Employees, Sales.Products,
   Sales.Orders, Sales.OrdersArchive.  Para mirar una:
       python consultar.py -q "select * from Sales.Orders"
============================================================================= */

USE SalesDB;

-- @1  Todos los clientes, pero solo su nombre y su pais.
--     Devuelve FirstName, Country.  El orden no importa.
        select customers.FirstName, customers.country 
        from sales.customers
    


-- @2  Los clientes de Alemania ('Germany').
--     Devuelve FirstName, LastName, Score.  El orden no importa.
--     Ojo: el texto va entre comillas simples.
        select customers.FirstName, customers.LastName, customers.Score
        from sales.customers
        where customers.country = 'Germany'



-- @3  Los paises que aparecen en la tabla de clientes, SIN repetir.
--     Devuelve una sola columna, Country, en orden alfabetico.
        select distinct Customers.Country
        from sales.customers
        order by customers.country asc 

-- @4  Los 3 clientes con el Score mas alto.
--     Devuelve FirstName, Score, del mas alto al mas bajo.
        select top 3 customers.FirstName, customers.score
        from sales.customers
        order by customers.score desc



-- @5  Las ordenes cuyo Sales esta entre 20 y 60, incluidos los dos extremos.
--     Devuelve OrderID, Sales.  Ordena por Sales y, si empatan, por OrderID.
        select orders.orderID, orders.sales
        from sales.orders
        where orders.Sales between 20 and 60 
        order by orders.sales, orders.orderID




-- @6  Las ordenes de los productos 101 y 102.
--     Devuelve OrderID, ProductID, Sales.  Ordena por OrderID.
--     Hazlo sin escribir OR: hay un operador para esto.
        select orders.orderID, orders.ProductID, orders.sales
        from sales.orders
        where orders.ProductID between 101 and 102 
        order by orders.OrderID


-- @7  Los clientes cuyo FirstName empieza por la letra M.
--     Devuelve FirstName, LastName.  Ordena por FirstName.
        select customers.FirstName, customers.LastName
        from sales.customers
        where customers.Firstname like 'M%'
        order by customers.FirstName


-- @8  Cuantas ordenes tiene cada cliente.
--     Devuelve CustomerID y el conteo.  Ordena por CustomerID.
        select orders.CustomerID, count(orders.SalesPersonID) as conteo 
        from Sales.Orders
        group by orders.CustomerID
        order by orders.CustomerID



-- @9  La suma de Sales por estado de la orden (OrderStatus),
--     pero solo los estados que sumen mas de 200.
--     Devuelve OrderStatus y la suma.  Ordena por OrderStatus.
        select orders.OrderStatus, sum(orders.Sales) as suma
        from sales.orders
        group by orders.OrderStatus
        having sum(orders.Sales) > 200 
        order by orders.OrderStatus
        




-- @10 Todo junto. Por producto (ProductID): cuantas ordenes tiene y cuanto
--     vendio en total. Solo los productos con mas de una orden.
--     Devuelve ProductID, el conteo y el total, del total mas alto al mas bajo.
        select orders.ProductID, count(orders.orderID) as conteo, sum(orders.sales) as total
        from sales.orders
        group by orders.ProductID
        having count(orders.orderID) > 1
        order by total desc


