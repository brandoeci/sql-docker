# SQL Server para el curso, en Docker

El motor del curso `sql-ultimate-course` corre aqui, en un contenedor. No hay
nada instalado en Windows: si algo se dana, `docker compose down -v` lo borra
entero y vuelve a levantarse en un minuto.

## Prender y apagar

```
cd C:\Users\Asus Tuf Gaming\cursos\sql-docker
docker compose up -d        # prender  (las bases ya estan creadas, no se rehace nada)
docker compose stop         # apagar   (los datos se quedan en el volumen)
docker desktop stop         # apagar Docker entero
```

Conexion: `localhost,1433` · usuario `sa` · clave `SqlServer!2026` ·
*Trust server certificate* marcado.

## Correr consultas

```
python consultar.py mis-consultas.sql                    tu hoja de borrador
python consultar.py -q "select * from Sales.Customers"    una consulta sola
python consultar.py --tablas                              que tablas hay
python consultar.py --tablas -b MyDatabase
python consultar.py ../sql-ultimate-course/03_scripts/01_Query_Data_SELECT.sql
python consultar.py --entero archivo.sql                  sin cortar en lotes
```

## Las dos bases

| Base | Capitulos | Tablas |
|---|---|---|
| `MyDatabase` | los primeros | `customers` (5), `orders` (4) |
| `SalesDB` | del 8 en adelante | `Sales.Customers` (5), `Sales.Employees` (5), `Sales.Products` (5), `Sales.Orders` (10), `Sales.OrdersArchive` (10) |

Creadas con los scripts del propio repo, `01_datasets/00_sql-server/init-*.sql`,
que estan montados dentro del contenedor en `/respaldos` de solo lectura.
Los datos son de juguete -5 filas por tabla-: el curso ensena sintaxis, no
volumen.

## Dos trampas que ya costaron tiempo

**Los scripts del curso no tienen ni un `GO`.** Estan escritos para SSMS, donde
uno selecciona una consulta y aprieta F5. Mandados de corrido, SQL Server los
compila como un solo lote, y el curso incluye consultas malas A PROPOSITO para
ensenar el error -el `GROUP BY` de la linea 135 del capitulo 4-. Una sola de
esas tumba el lote completo y no corre ninguna consulta. Por eso
`consultar.py` corta por lineas en blanco y mete un `GO` entre cada una. En los
capitulos de procedimientos y triggers eso estorba: ahi va `--entero`.

**Git Bash le cambia las rutas a `docker exec`.** `/opt/mssql-tools18/bin/sqlcmd`
se convierte en `C:/Program Files/Git/opt/mssql-tools18/bin/sqlcmd` y el error
parece venir de la imagen. Se evita con `MSYS_NO_PATHCONV=1` delante del
comando. `consultar.py` no sufre esto porque llama a docker sin pasar por el
shell.

## Falta

Un cliente con rejilla de resultados y autocompletado. La extension
`ms-mssql.mssql` de VS Code es la opcion liviana; sin ella, `consultar.py`
alcanza para trabajar.

## La ruta de estudio

`hoja-de-ruta.md` tiene los siete bloques, con los scripts y PDFs del curso que
le corresponden a cada uno. `ruta.html` es el mismo contenido clickeable: se abre
con doble clic, marca lo que ya pasaste y guarda el avance en el navegador.

Los laboratorios viven en `retos/`. Cada uno trae su `.solucion.sql` y se califica
comparando RESULTADOS, no texto:

    python calificar.py 02-esqueleto          las diez
    python calificar.py 02-esqueleto -n 4     solo la 4
    python calificar.py 02-esqueleto -p 4     la PISTA de la 4
    python calificar.py 02-esqueleto -s 4     la solucion de la 4

| reto | bloque | preguntas |
|---|---|---|
| `01-diagnostico` | para saber que saltarse | 8 |
| `02-esqueleto` | SELECT / WHERE / GROUP BY / HAVING / ORDER BY | 10 |
| `03-joins` | INNER, LEFT, anti-join, INTERSECT, EXCEPT | 10 |
| `04-valores` | texto, numeros, NULL, CASE | 10 |

Las 30 soluciones se probaron contra el contenedor: las tres dan 10 de 10.
