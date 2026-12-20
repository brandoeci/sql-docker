# Hoja de ruta de SQL

Siete bloques. El temario NO lo invente yo: sale de la tabla de contenidos que trae
cada script del curso de DataWithBaraa (`cursos/sql-ultimate-course`). Lo que agrego
es el orden, el recorte y un laboratorio por bloque que se califica solo.

**La regla**: un bloque no se cierra por haber leido el script. Se cierra cuando su
laboratorio da `10 de 10` sin mirar la solucion.

```
cd C:\Users\Asus Tuf Gaming\cursos\sql-docker
python calificar.py 02-esqueleto          califica todo el laboratorio
python calificar.py 02-esqueleto -n 4     solo la 4
python calificar.py 02-esqueleto -p 4     la pista de la 4
python calificar.py 02-esqueleto -s 4     la solucion de la 4  (ultimo recurso)
```

---

## El estado de cada bloque

| # | Bloque | Scripts del curso | PDF | Laboratorio | Estado |
|---|--------|-------------------|-----|-------------|--------|
| 0 | Diagnostico | — | — | `01-diagnostico` (8) | **2 de 8** (1 y 2 cerradas el 2026-12-05) |
| 1 | El esqueleto | `01_Query_Data_SELECT`, `04_Filtering_Data` | `02_Query_Data_SELECT.pdf`, `05_Filtering_Data.pdf` | `02-esqueleto` (10) | **10 de 10, cerrado el 2026-12-05** |
| 2 | Juntar tablas | `05_JOINs`, `06_SETs` | `06_JOINS_and_SET.pdf` | `03-joins` (10) | **5 de 10** (el 2026-12-08) |
| — | **Repaso 1+2** | los de los bloques 1 y 2 | — | `03b-examen` (10) | **10 de 10, cerrado el 2026-12-11** |
| 3 | Arreglar valores | `07_String`, `08_Number`, `11_NULL`, `12_Case` | `07_Row_Level_Functions.pdf` | `04-valores` (10) | **10 de 10, cerrado el 2026-12-19** |
| — | **Repaso 1+2+3** | los de los bloques 1, 2 y 3 | — | `04b-examen` (10) | listo para hacer |
| 4 | Fechas | `09_Date_Time`, `10a`–`10d` | `07_Row_Level_Functions.pdf` | `05-fechas` | se escribe al llegar |
| 5 | Agregar y ventanas | `13_Aggregate`, `14`–`17_Window` | `08_Aggregation_Analytical_Functions.pdf` | `06-ventanas` | se escribe al llegar |
| 6 | Armar por partes | `18_Subqueries`, `19_CTE`, `20_Views`, `21_Temp`, `02_DDL`, `03_DML` | `09_Advanced_SQL_Techniques.pdf` | `07-piezas` | se escribe al llegar |
| 7 | La entrevista | `22`–`26` (procedimientos, triggers, indices, particiones, rendimiento) | `10_Performance_Optimization.pdf`, `10_SQL_30_Performance_Tips.pdf` | `08-rendimiento` | se escribe al llegar |

Los laboratorios 4 a 7 no estan escritos todavia **a proposito**: los armo cuando
cierres el 3, con lo que haya fallado en los anteriores. Un laboratorio escrito hoy
para dentro de un mes apunta a los errores equivocados.

---

## Bloque 1 — El esqueleto

Las seis clausulas y el orden en que el motor las ejecuta. Es el bloque que no se
puede saltar: todo lo demas se para encima.

```
FROM -> WHERE -> GROUP BY -> HAVING -> SELECT -> ORDER BY
```

Ese orden explica dos cosas que parecen caprichos:
- un alias del `SELECT` **sirve** en el `ORDER BY` y **no sirve** en el `WHERE`
  (cuando corre el `WHERE`, el `SELECT` no ha pasado);
- `WHERE` filtra **filas**, `HAVING` filtra **grupos** ya agregados.

**Leer**: `03_scripts/01_Query_Data_SELECT.sql` secciones 4 a 10, y
`03_scripts/04_Filtering_Data.sql` completo (son 121 lineas).

**Laboratorio**: `python calificar.py 02-esqueleto`

---

## Bloque 2 — Juntar tablas

El `JOIN` no es una clausula nueva: es la linea del `FROM` con dos tablas en vez de
una. Lo unico que hay que entender de verdad es **cuantas filas salen**.

| | de donde manda | filas |
|---|---|---|
| `INNER JOIN` | solo las parejas | las que emparejan |
| `LEFT JOIN` | la tabla de la izquierda | todas las de la izquierda |
| anti-join (`LEFT` + `WHERE ... IS NULL`) | la izquierda sin pareja | las huerfanas |

Y los operadores de conjuntos, que son otra cosa: `UNION` apila **filas**, el `JOIN`
pega **columnas**.

**Leer**: `05_JOINs.sql` y `06_SETs.sql`. Ojo: el script 05 usa `MyDatabase`, no
`SalesDB`. El diagrama de las tablas esta en `02_docs/00_SalesDB_DataModel.png`.

**Laboratorio**: `python calificar.py 03-joins`

---

## Repaso — examen de los bloques 1 y 2

No trae tema nuevo: mezcla lo de los dos bloques anteriores en la misma
consulta, que es como lo piden en una entrevista. Un JOIN con WHERE, un JOIN
con GROUP BY y HAVING, un self-join con conteo, un anti-join con filtro, y un
operador de conjuntos sobre una consulta que ya trae join.

Se hace **despues** de cerrar `03-joins` en 10 de 10. Antes no sirve: si el
join todavia falla, el examen solo repite el mismo error diez veces.

**Laboratorio**: `python calificar.py 03b-examen`

---

## Repaso — examen de los bloques 1, 2 y 3

El segundo examen. El primero (`03b-examen`) mezclo las clausulas con los
joins; este agrega la tercera capa: lo que se hace con el VALOR una vez
traido. Un join con un CASE encima, una agregacion condicional, un promedio
con el CAST en su sitio, un self-join con COALESCE y un UNION.

No trae tema nuevo. Lo que mide es si sabes **en que orden** van las piezas
cuando estan las tres juntas, que es como se pregunta en una entrevista.

**Laboratorio**: `python calificar.py 04b-examen`

---

## Bloque 3 — Arreglar valores

Lo que uno hace de verdad el 80 % del tiempo con datos reales: pegar textos, cortar,
decidir que hacer con los `NULL` y clasificar con `CASE`. Es el bloque que mas se
parece al trabajo del proyecto de SECOP.

Los dos que se preguntan en entrevista:
- **`NULL` no es cero y no es vacio.** No se compara con `=`, se compara con
  `IS NULL`. Y cualquier operacion aritmetica con `NULL` da `NULL`.
- **`NULLIF` para no dividir por cero**: `Sales / NULLIF(Quantity, 0)`.

**Leer**: `07_String_Functions.sql`, `08_Number_Functions.sql`,
`11_NULL_Functions.sql`, `12_Case_Statements.sql`.

**Laboratorio**: `python calificar.py 04-valores`

---

## Bloques 4 a 7 — el resto

**4. Fechas.** 275 lineas de `09_Date_Time_Functions.sql` mas cuatro scripts de
formatos. Mucho de eso es referencia, no estudio: `DATEDIFF`, `DATEADD`,
`DATETRUNC`, `EOMONTH` y `FORMAT` son los que se usan. Los otros se consultan.

**5. Agregar y ventanas.** El salto de nivel. Una funcion de ventana agrega **sin
colapsar las filas** — es la diferencia entre `GROUP BY` y `OVER()`. `ROW_NUMBER`
para quedarse con la ultima fila por grupo, y la suma acumulada, son las dos que
aparecen en toda prueba tecnica.

**6. Armar por partes.** Subconsultas, CTE (`WITH`), vistas y tablas temporales.
Cuatro formas de guardar un resultado intermedio. Aqui tambien caen `CREATE` /
`INSERT` / `UPDATE` / `DELETE`, que hasta ahora no hemos tocado porque no hacen
falta para consultar.

**7. La entrevista.** Procedimientos, triggers, indices, particiones y los 30 tips
de rendimiento. Esto **no es para dominarlo**: es para poder contestar "si, se que
existe, se para que sirve y he visto un plan de ejecucion". Un indice clustered vs
non-clustered y para que sirve mirar el plan: con eso alcanza.

---

## Lo que esto deja en la hoja de vida

No es "hice un curso de SQL". Es que al cerrar el bloque 5 puedes decir, y
sostener, que resuelves con SQL el tipo de pregunta que ya resolviste con Power BI
en el proyecto de SECOP: ranking de entidades, porcentaje ejecutado, variacion
contra el periodo anterior. Las mismas preguntas, el otro lenguaje.

La segunda pista, que no necesita Docker, es `cursos/practica-sql`: diez ejercicios
tipo entrevista sobre **tus propios datos de SECOP** con DuckDB. Esa es la que da
tema de conversacion. La de aqui es la que da la tecnica.
