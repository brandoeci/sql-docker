/* =============================================================================
   BLOQUE 2 - JUNTAR TABLAS
   Base: SalesDB.  Diez preguntas.

   Un JOIN no es una clausula nueva: es la linea del FROM con dos tablas.

       SELECT  o.OrderID, c.FirstName
       FROM    Sales.Orders o                        <- la primera tabla, con alias
       INNER JOIN Sales.Customers c                  <- la segunda, con alias
               ON c.CustomerID = o.CustomerID        <- COMO se emparejan
       ORDER BY o.OrderID;

   Lo unico que hay que entender de verdad es cuantas filas salen:

       INNER JOIN   solo las parejas
       LEFT JOIN    todas las de la tabla IZQUIERDA, con o sin pareja
       anti-join    LEFT JOIN + WHERE <columna de la derecha> IS NULL

   Los alias (o, c) no son adorno: las dos tablas tienen una columna CustomerID
   y sin el prefijo SQL Server contesta 'Ambiguous column name'.

   El diagrama de las tablas:  cursos/sql-ultimate-course/02_docs/00_SalesDB_DataModel.png

       python calificar.py 03-joins
       python calificar.py 03-joins -n 4
       python calificar.py 03-joins -p 4      la pista
       python calificar.py 03-joins -s 4      la solucion
============================================================================= */

USE SalesDB;

-- @1  Cada orden con el nombre del producto que vendio.
--     Devuelve OrderID, Product, Sales.  Ordena por OrderID.
--     (Orders.ProductID se empareja con Products.ProductID)
        select o.orderID, c.Product, o.OrderID
        from sales.orders o
        full join sales.products c
        on o.productID =  c.productID

-- @2  Cada producto con el OrderID de sus ordenes. Los productos que nunca se
--     vendieron tienen que aparecer igual, con la orden vacia.
--     Devuelve ProductID, Product, OrderID.  Ordena por ProductID y OrderID.
--     Fijate en cuantas filas salen y por que.
        select p.productID, o.orderID, p.product
        from sales.products p 
        left join sales.orders o
        on p.productID = o.productID


-- @3  Los productos que NUNCA se han vendido.
--     Devuelve ProductID, Product.
--     Pista: es la pregunta 2 con un filtro.
        select p.product, o.productID
        from sales.products p
        left join sales.orders o
        on o.ProductID = p.productID
        where o.sales is null


-- @4  Cada orden con el nombre del cliente Y el nombre del producto.
--     Devuelve OrderID, FirstName, Product, Sales.  Ordena por OrderID.
--     Tres tablas: se encadena un JOIN detras del otro.
        select c.FirstName, p.Product, o.Sales, o.orderID
        from Sales.Customers c 
        inner join  Sales.orders o
        on c.customerID = o.customerID
        inner join sales.products p 
        on o.productID = p.productID
        order by o.orderID 


-- @5  Cada empleado con el nombre de su jefe.
--     Quien no tiene jefe aparece igual, con el jefe vacio.
--     Devuelve EmployeeID, FirstName del empleado, FirstName del jefe.
--     Ordena por EmployeeID.
--     Es la MISMA tabla dos veces, con dos alias distintos.
        select e.EmployeeID, e.FirstName, b.FirstName as Firstnameboss
        from sales.Employees e
        left join sales.Employees b
        on e.ManagerID = b.EmployeeID 



-- @6  Cuanto se vendio en total por pais del cliente.
--     Devuelve Country y el total, del total mas alto al mas bajo.
--     Un JOIN y un GROUP BY en la misma consulta.
        select c.country, sum(o.sales) as ventasPorPais
        from sales.customers c 
        left join sales.orders o 
        on c.customerID = o.customerID
        group by c.country 
        order by ventasPorPais



-- @7  Por categoria de producto: cuantas ordenes tiene.
--     Solo las categorias con mas de 3 ordenes.
--     Devuelve Category y el conteo.  Ordena por Category.
        select p.category, count(o.quantity) as totalOrdenes
        from sales.products p
        left join sales.orders o
        on p.productid = o.productid
        group by p.category
        having count(o.quantity) > 3
        order by p.category


-- @8  Cada orden con el nombre del vendedor que la hizo.
--     Devuelve OrderID, FirstName del vendedor, Sales.  Ordena por OrderID.
--     Pista: Orders.SalesPersonID apunta a Employees.EmployeeID.
--     Es un empleado, no un cliente. Lee bien la columna.
        select o.orderID as orden , e.FirstName as vendedor , o.sales as ventas
        from sales.orders o 
        left join sales.employees e 
        on o.salespersonID = e.EmployeeID
        order by o.orderID


-- @9  Los CustomerID que compraron en las DOS tablas: en Sales.Orders y
--     tambien en Sales.OrdersArchive.  Ordena por CustomerID.
--     Esto no es un JOIN: es un operador de conjuntos.
        select o.customerID
        from sales.orders o
        intersect 
        select oa.customerID
        from sales.ordersarchive oa


-- @10 Los CustomerID que compraron en Sales.Orders pero NO aparecen en
--     Sales.OrdersArchive.  Ordena por CustomerID.
--     El otro operador de conjuntos.
        select o.customerID
        from sales.orders o
        except 
        select oa.customerID
        from sales.ordersarchive oa


