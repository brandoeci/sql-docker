/* =============================================================================
   EXAMEN DE REPASO - BLOQUES 1 Y 2 MEZCLADOS
   Base: SalesDB.  Diez preguntas.

   Hasta ahora practicaste las piezas por separado: el bloque 1 te dio las
   clausulas, el bloque 2 te dio los joins. En una entrevista te las piden
   juntas, y es ahi donde se cae la gente: no porque no sepa escribir un JOIN,
   sino porque no sabe donde va el WHERE cuando hay un JOIN y un GROUP BY
   encima.

   Las piezas que entran aqui, todas ya vistas:

       del bloque 1    SELECT  DISTINCT  TOP  WHERE  BETWEEN  LIKE
                       GROUP BY  HAVING  ORDER BY  COUNT  SUM
       del bloque 2    INNER JOIN  LEFT JOIN  anti-join  tres tablas
                       self-join  INTERSECT

   El orden logico es el mapa de todo esto. Si te trabas, vuelve aqui:

       FROM -> WHERE -> GROUP BY -> HAVING -> SELECT -> ORDER BY

   De ahi sale casi todo lo que se pregunta:
     - el JOIN es parte del FROM, asi que pasa ANTES que todo lo demas
     - WHERE filtra FILAS (antes de agrupar), HAVING filtra GRUPOS (despues)
     - una agregacion NUNCA va en el WHERE: ahi todavia no hay grupos
     - el alias del SELECT sirve en el ORDER BY, pero no en el WHERE

   Y tres cosas que te costaron en los bloques anteriores:
     1. lee el "Devuelve ..." COMPLETO y en ORDEN. El SELECT es un contrato.
     2. "de mayor a menor" es DESC. Sin DESC, el ORDER BY es ascendente.
     3. con LEFT JOIN, COUNT(*) y COUNT(columna) NO dan lo mismo.

   Las pistas no estan en este archivo a proposito: se piden una por una.

       python calificar.py 03b-examen
       python calificar.py 03b-examen -n 4
       python calificar.py 03b-examen -p 4      la pista
       python calificar.py 03b-examen -s 4      la solucion
============================================================================= */

USE SalesDB;

-- @1  Las ordenes de productos de la categoria 'Clothing'.
--     Devuelve OrderID, Product, Sales.  De la venta mas alta a la mas baja.
        select o.orderid, p.product, o.sales 
        from sales.products p
        inner join sales.orders o
        on p.productid = o.productid
        where p.category = 'Clothing'
        order by o.sales desc



-- @2  Los paises que han comprado algo de la categoria 'Accessories',
--     sin repetir.
--     Devuelve Country, en orden alfabetico.
      select distinct c.country 
      from sales.customers c
      left join sales.orders o
      on c.customerid = o.customerid
      left join sales.products p
      on o.productid = p.productid
      where p.category = 'Accessories'
      order by c.country


-- @3  Las 3 ordenes mas grandes por valor, con el nombre del cliente.
--     Devuelve OrderID, FirstName, Sales.  De mayor a menor valor; si dos
--     empatan, primero la de OrderID mas bajo.
      select top 3 o.orderid, c.firstname, o.sales
      from sales.customers c 
      left join sales.orders o
      on c.customerid = o.customerid
      order by o.sales desc , o.orderid 




-- @4  Las ordenes con valor entre 20 y 60, los dos incluidos, con el nombre
--     del producto.
--     Devuelve OrderID, Product, Sales.  Ordena por OrderID.
      select o.orderid, p.product, o.sales 
      from sales.orders o 
      left join sales.products p 
      on o.productid = p.productid 
      where o.sales between 20 and 60 
      order by o.orderid
      


-- @5  Las ordenes cuyo CLIENTE tiene un nombre que empieza por M.
--     Devuelve OrderID, FirstName, Product.  Ordena por OrderID.
      select o.orderid, c.FirstName, p.product
      from sales.orders o 
      left join sales.products p
      on o.productid = p.productid
      left join sales.customers c
      on o.customerid = c.customerid
      where c.firstname like 'M%'
      order by o.orderid

      


-- @6  Cuantas ordenes tiene cada cliente, contando tambien a los clientes que
--     no tienen ninguna: esos salen con cero.
--     Devuelve FirstName y el conteo, de mayor a menor conteo; si empatan,
--     en orden alfabetico.
      select c.firstname, count(o.orderid) as cuantasOrdenesTiene
      from sales.customers c 
      left join sales.orders o 
      on c.customerid = o.customerid
      group by c.firstname
      order by count(o.orderid) desc, c.firstname


-- @7  Cuanto se vendio en total, por categoria de producto Y pais del cliente.
--     Solo las combinaciones que pasen de 100.
--     Devuelve Category, Country y el total.  Ordena por Category y Country.
      select p.category, c.country, sum(o.sales) as total
      from sales.products p 
      left join sales.orders o 
      on p.productid = o.productid
      left join sales.customers c
      on o.customerid = c.customerid
      group by p.category, c.country
      having sum(o.sales) > 100
      order by p.category, c.country




-- @8  Cuantos subordinados directos tiene cada jefe.
--     Devuelve el FirstName del JEFE y el conteo, de mayor a menor; si
--     empatan, en orden alfabetico.
      select b.firstname, count(b.firstname) as subordinados
      from sales.employees e
      inner join sales.employees b 
      on e.managerid = b.employeeid
      group by b.firstname
      order by count(*) desc, b.firstname 



-- @9  Los clientes de USA que nunca han comprado nada.
--     Devuelve CustomerID, FirstName.  Ordena por CustomerID.
      select c.customerid, c.firstname
      from sales.customers c
      left join sales.orders o
      on c.customerid = o.customerid
      where o.sales is null and c.country = 'USA'
      order by c.customerid


-- @10 Los CustomerID de clientes de Germany que compraron en LAS DOS tablas:
--     en Sales.Orders y tambien en Sales.OrdersArchive.
--     Devuelve CustomerID.  Ordena por CustomerID.
      select o.customerid 
      from sales.orders o
      left join sales.customers c
      on o.customerid = c.customerid
      where c.country = 'Germany'
      intersect
      select so.customerid 
      from Sales.OrdersArchive so
      order by o.customerid

