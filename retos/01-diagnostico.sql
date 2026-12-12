/* =============================================================================
   RETO 1 - DIAGNOSTICO
   Base: SalesDB.  Ocho preguntas, de menos a mas.
   No es un examen: es para saber que capitulos del curso te puedes saltar.

   Escribe tu consulta debajo de cada enunciado y califica:

       cd C:\Users\Asus Tuf Gaming\cursos\sql-docker
       python calificar.py 01-diagnostico           todas
       python calificar.py 01-diagnostico -n 3      solo la 3
       python calificar.py 01-diagnostico -s 3      muestrame la solucion de la 3

   Las tablas: Sales.Customers, Sales.Employees, Sales.Products,
   Sales.Orders, Sales.OrdersArchive.  Para mirarlas:
       python consultar.py -q "select * from Sales.Orders"
============================================================================= */

USE SalesDB;

-- @1  Los clientes de Estados Unidos ('USA'), del score mas alto al mas bajo.
--     Devuelve FirstName, LastName, Score.  El orden SI importa.
       Select customers.FirstName, customers.LastName, customers.Score 
       from sales.customers 
       where country ='USA'
       order by score desc 



-- @2  Por pais: cuantos clientes hay y la suma de sus scores.
--     Solo los paises con mas de un cliente.  Ordena por pais.
--     Devuelve Country, cuantos, suma.
       select Country, count (*) as cuantos, sum(Score) as suma
       from sales.customers
       group by country
       having count(Customers.country) > 1 
       order by country 
       
       
       


-- @3  Cada orden con el nombre del cliente y el nombre del producto.
--     Devuelve OrderID, FirstName del cliente, Product, Sales.
--     Ordena por OrderID.



-- @4  Los clientes que no han hecho NINGUNA orden.
--     Devuelve CustomerID, FirstName.  Ordena por CustomerID.
--     Pista: esto NO se resuelve con un INNER JOIN.



-- @5  Clasifica a cada cliente por su score:
--       score >= 750            -> 'Alto'
--       score entre 1 y 749     -> 'Medio'
--       score en 0, o sin score -> 'Sin score'
--     Devuelve CustomerID, FirstName, Score, Nivel.  Ordena por CustomerID.



-- @6  La orden MAS RECIENTE de cada cliente.
--     Si un cliente tiene dos en la misma fecha, gana la de OrderID mayor.
--     Devuelve CustomerID, OrderID, OrderDate.  Ordena por CustomerID.



-- @7  El total acumulado de ventas, orden por orden, en el tiempo.
--     Devuelve OrderID, OrderDate, Sales, y el acumulado.
--     Acumula y ordena por OrderDate y, si empatan, por OrderID.



-- @8  Cada empleado con el nombre de su jefe.
--     Quien no tiene jefe debe aparecer igual, con el jefe vacio.
--     Devuelve EmployeeID, FirstName del empleado, FirstName del jefe.
--     Ordena por EmployeeID.


