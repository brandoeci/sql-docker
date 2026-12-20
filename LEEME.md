# SQL Server para el curso, en Docker

El motor del curso `sql-ultimate-course` corre aqui, en un contenedor. No hay
nada instalado en Windows: si algo se dana, `docker compose down -v` lo borra
entero y vuelve a levantarse en un minuto.

## Instalacion desde cero (para quien clona esto)

Son ocho pasos. En una maquina limpia toma unos 20 minutos, casi todos de
descarga.

**1. Instalar Docker Desktop.**
<https://www.docker.com/products/docker-desktop/> · Siguiente, siguiente,
reiniciar. En Windows pide **WSL 2**; el instalador lo activa solo. Si pide
reiniciar, reiniciar de verdad.

**2. Instalar Python 3.**
<https://www.python.org/downloads/> · En la primera pantalla **marcar
"Add Python to PATH"**. Sin eso, `python` no se encuentra desde la terminal.
Comprobar con `python --version`.

**3. Clonar los DOS repositorios, uno al lado del otro.**

```
git clone https://github.com/brandoeci/sql-docker.git
git clone https://github.com/DataWithBaraa/sql-ultimate-course.git
```

Tienen que quedar **hermanos en la misma carpeta**, porque el
`docker-compose.yml` monta `../sql-ultimate-course/...`:

```
cursos/
  sql-docker/            <- este
  sql-ultimate-course/   <- el curso (MIT, de DataWithBaraa)
```

Si los dejas en carpetas distintas, el contenedor levanta pero el paso 5 no
encuentra los datos.

**4. Levantar el motor.**

```
cd cursos\sql-docker
docker compose up -d
```

La primera vez baja la imagen de SQL Server 2022: **cerca de 1,5 GB**. Las
siguientes arranca en segundos. Comprobar con `docker ps`: tiene que aparecer
`sql-curso` en `Up`.

**5. Crear las bases.** Al principio el motor esta VACIO: no existen `SalesDB`
ni `MyDatabase`. Se crean con los scripts del curso:

```
python consultar.py --entero -b master ../sql-ultimate-course/01_datasets/00_sql-server/init-sqlserver-salesdb.sql
python consultar.py --entero -b master ../sql-ultimate-course/01_datasets/00_sql-server/init-sqlserver-mydatabase.sql
```

El `-b master` es obligatorio: no puedes conectarte a una base que todavia no
existe. El `--entero` tambien: esos scripts traen bloques `BEGIN...END` que no
se pueden partir.

**OJO**: si las bases ya existen, estos scripts **las borran y las rehacen**.
Solo se corren una vez, al instalar.

**6. Comprobar que quedo.**

```
python consultar.py --tablas
python consultar.py -q "select * from Sales.Customers"
```

Lo segundo tiene que devolver 5 filas, con Mary sin apellido.

**7. Empezar a practicar.**

```
python calificar.py 02-esqueleto
```

Escribes tus respuestas en `retos/02-esqueleto.sql`, debajo de cada `-- @N`,
guardas, y vuelves a correr el comando. El orden esta en `hoja-de-ruta.md`.

**8. Apagar al terminar.**

```
docker compose stop
```

Los datos se quedan en el volumen. Para volver, `docker compose up -d` y listo.

### Si algo falla

| sintoma | que es |
|---|---|
| `docker ps` se queda colgado sin responder | el motor de Docker se colgo. Cerrar Docker Desktop, `wsl --terminate docker-desktop`, y abrirlo de nuevo |
| `python` no se reconoce | falto marcar "Add Python to PATH" en el paso 2 |
| `Cannot open database "SalesDB"` | falta el paso 5 |
| `port is already allocated` | ya tienes un SQL Server en el 1433. Cambia el lado izquierdo del puerto en `docker-compose.yml` a `"1434:1433"` |
| el paso 5 no encuentra el archivo | los dos repos no quedaron hermanos (paso 3) |

### Que hay que saber de la clave

La clave del `sa` esta escrita en claro en el `docker-compose.yml` y en los dos
scripts de Python: `SqlServer!2026`. **Es a proposito y no es una fuga**: es un
motor local de juguete, no acepta conexiones de fuera de la maquina, y las
bases tienen 5 filas por tabla. Si algun dia esto se conecta a algo real, lo
primero es sacarla a un `.env`.

---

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
| `03b-examen` | **repaso**: mezcla los bloques 1 y 2 | 10 |
| `04-valores` | texto, numeros, NULL, CASE | 10 |
| `04b-examen` | **repaso**: mezcla los bloques 1, 2 y 3 | 10 |

Todas las soluciones estan verificadas contra el contenedor: se corrieron y se
comprobo que devuelven lo que pide el enunciado. Las cifras esperadas no estan
escritas a mano en ningun lado, salen de correr la solucion, asi que no se
desactualizan.

Los dos `*-examen` se hacen **despues** de cerrar los bloques que mezclan. Antes
no sirven: si el join todavia falla, el examen solo repite el mismo error diez
veces.
