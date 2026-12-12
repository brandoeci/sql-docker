-- Tu hoja de borrador. Escribe aqui y corre:
--
--   cd C:\Users\Asus Tuf Gaming\cursos\sql-docker
--   python consultar.py mis-consultas.sql
--
-- La base la manda la linea USE. Los primeros capitulos del curso usan
-- MyDatabase; del 8 en adelante, SalesDB.
--
-- Para una sola consulta rapida, sin archivo:
--   python consultar.py -q "select * from Sales.Customers"
-- Para ver que tablas hay:
--   python consultar.py --tablas
--   python consultar.py --tablas -b MyDatabase

USE MyDatabase;

-- Capitulo 4: primera consulta del curso.
SELECT * FROM customers;
