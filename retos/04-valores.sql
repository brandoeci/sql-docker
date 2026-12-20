/* =============================================================================
   BLOQUE 3 - ARREGLAR VALORES
   Base: SalesDB.  Diez preguntas.

   Esto es lo que uno hace de verdad el 80 % del tiempo con datos reales:
   pegar textos, cortar, decidir que hacer con los NULL, y clasificar.

   Las tres cosas que hay que tener claras:

   1. NULL no es cero y no es vacio. Es 'no se'. No se compara con = sino
      con IS NULL, y cualquier cuenta que lo toque da NULL.
   2. CONCAT ignora los NULL. El operador + NO: un NULL envenena todo el texto.
   3. CASE WHEN ... THEN ... ELSE ... END es un if. Devuelve un valor, asi que
      cabe en el SELECT, en el WHERE y en el ORDER BY.

       python calificar.py 04-valores
       python calificar.py 04-valores -n 4
       python calificar.py 04-valores -p 4      la pista
       python calificar.py 04-valores -s 4      la solucion
============================================================================= */

USE SalesDB;

-- @1  El nombre completo de cada cliente, en una sola columna.
--     Devuelve CustomerID y el nombre completo ('Jossef Goldberg').
--     Ordena por CustomerID.
--     Ojo: a Mary le falta el apellido. Que pasa con su fila.
      select c.customerid, concat(c.firstname, ' ', c.lastname)
      from sales.customers c
      order by c.customerid


-- @2  Los paises de los clientes, en MAYUSCULAS y sin repetir.
--     Una sola columna.  Orden alfabetico.
   select distinct upper(c.country)
   from sales.customers c 


-- @3  Cada cliente con su apellido, y si no tiene apellido, el texto
--     'sin apellido' en su lugar.
--     Devuelve CustomerID, FirstName, y esa columna.  Ordena por CustomerID.
   select c.customerid, c.firstname, coalesce(c.lastname, 'sin apellido') as lastname
   from sales.customers c


-- @4  El precio unitario de cada orden: Sales dividido por Quantity.
--     Devuelve OrderID, Sales, Quantity y el unitario.  Ordena por OrderID.
--     Cuidado: hay una orden con Quantity en 0. La division por cero
--     revienta la consulta entera. Tiene que dar vacio para esa fila,
--     no un error.
   select o.orderid, o.sales, o.quantity, o.sales/nullif(o.quantity,0) as precioUnitario
   from sales.orders o
   order by o.orderid


-- @5  Clasifica cada producto por su precio:
--       Price >= 25   -> 'Caro'
--       Price >= 15   -> 'Medio'
--       el resto      -> 'Barato'
--     Devuelve ProductID, Product, Price y la clasificacion.
--     Ordena por ProductID.
      select p.productid, p.product, p.price, case when p.price >= 25 then 'Caro'
      when p.price >= 15 then 'Medio'
      else 'Barato'
      end as clasificacion
      from sales.products p 
      




-- @6  Los empleados con su genero escrito completo:
--     'M' -> 'Masculino', 'F' -> 'Femenino'.
--     Devuelve EmployeeID, FirstName y esa columna.  Ordena por EmployeeID.
   select e.employeeid, e.firstname, case when e.gender like 'M%' then 'Masculino'
   when e.gender like 'F%' then 'Femenino' end as genero 
   from sales.employees e
   order by e.EmployeeID


-- @7  Por pais: cuantos clientes tienen Score y cuantos no lo tienen.
--     Devuelve Country, con_score, sin_score.  Ordena por Country.
--     Pista: un CASE DENTRO de un SUM. Se llama agregacion condicional y es
--     una de las cosas que mas se preguntan en entrevista.
      select c.country, count(case when c.score > 0 then 'tiene' end) as con_score , count(case when c.score is null then 'no tiene' end) as sin_score
      from sales.customers c 
      group by c.country
      order by c.country 



-- @8  El promedio de Sales por producto, con un decimal.
--     Devuelve ProductID y el promedio.  Ordena por ProductID.
--     Cuidado: Sales es entero, y el promedio de enteros en SQL Server
--     devuelve un entero. 37.5 te va a salir 37 si no haces nada.
      select o.productid , round(avg(cast(o.sales as float)), 1) as promedio 
      from sales.orders o 
      group by o.productid
      order by o.ProductID







-- @9  Las tres primeras letras del nombre de cada producto, y cuantas letras
--     tiene el nombre completo.
--     Devuelve Product, las tres letras, el largo.  Ordena por Product.
      select p.product, left(p.product,3) letras, len(p.product) as cuantasLetras
      from sales.products p
      order by p.product



-- @10 Todos los clientes ordenados por Score del mas alto al mas bajo,
--     pero los que NO tienen score van de ultimas, no de primeras.
--     Devuelve CustomerID, FirstName, Score.
--     Pista: en SQL Server, ORDER BY Score DESC ya pone los NULL al final;
--     ORDER BY Score ASC los pone al principio. Aqui queremos: score alto
--     primero, score bajo despues, y sin score hasta el final.
--     Se resuelve con un CASE dentro del ORDER BY.
      select c.customerid, c.firstname, c.score
      from sales.customers c 
      order by c.score desc


