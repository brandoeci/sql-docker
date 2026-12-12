"""Corre SQL contra el contenedor sql-curso. No necesita cliente instalado.

    python consultar.py mis-consultas.sql          corre un archivo
    python consultar.py -q "select * from Sales.Customers"
    python consultar.py -b MyDatabase archivo.sql  arranca en otra base
    python consultar.py --tablas                   que tablas hay
    python consultar.py --entero archivo.sql       un solo lote, sin cortar

POR QUE CORTA EL ARCHIVO EN PEDAZOS
  Los scripts del curso NO tienen ni un GO. Estan escritos para SSMS, donde
  uno selecciona una consulta y aprieta F5. Si se mandan de corrido, SQL
  Server compila TODO como un solo lote: basta una consulta mala para que no
  corra ninguna. Y el curso incluye consultas malas a proposito, para
  ensenar el error -el GROUP BY del capitulo 4, por ejemplo-.

  Asi que este script corta por lineas en blanco, le pega el comentario que
  venia encima a la consulta que describe, y manda un GO entre cada una. Cada
  consulta es su propio lote: la que falla falla sola y las demas siguen.

  Con --entero se manda sin cortar. Hace falta en los capitulos de
  procedimientos, triggers y transacciones, donde un BEGIN...END con lineas en
  blanco adentro SI es una sola cosa.

COMO LLEGA EL SQL AL MOTOR
  Por la entrada estandar, no con el -i de sqlcmd: el -i espera una ruta
  DENTRO del contenedor. Por entrada estandar sirve cualquier archivo.

OJO, LA TRAMPA DE GIT BASH
  Desde Git Bash, 'docker exec' convierte las rutas que empiezan en / a rutas
  de Windows: /opt/mssql-tools18/... se vuelve C:/Program Files/Git/opt/... y
  el error parece de la imagen. Se evita con MSYS_NO_PATHCONV=1, o usando este
  script, que llama a docker sin pasar por el shell.
"""

from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path

CONTENEDOR = "sql-curso"
SQLCMD = "/opt/mssql-tools18/bin/sqlcmd"
USUARIO = "sa"
CLAVE = "SqlServer!2026"   # local, la del curso; el motor no sale de esta maquina

NL = chr(10)


def correr(base: str, sql: str) -> int:
    cmd = [
        "docker", "exec", "-i", CONTENEDOR, SQLCMD,
        "-S", "localhost", "-U", USUARIO, "-P", CLAVE,
        "-C",            # confia en el certificado autofirmado del contenedor
        "-d", base,
        "-W",            # recorta los espacios de relleno
        "-s", "|",       # separador de columnas
    ]
    try:
        r = subprocess.run(cmd, input=sql, text=True, encoding="utf-8",
                           errors="replace", capture_output=True)
    except FileNotFoundError:
        print("no encuentro docker en el PATH", file=sys.stderr)
        return 1
    sys.stdout.write(r.stdout)
    if r.stderr.strip():
        sys.stderr.write(r.stderr)
    return r.returncode


def partir_en_bloques(texto: str) -> list[list[str]]:
    """Corta por lineas en blanco. Es el separador que usa el curso."""
    bloques: list[list[str]] = []
    actual: list[str] = []
    for linea in texto.splitlines():
        if linea.strip() == "":
            if actual:
                bloques.append(actual)
                actual = []
        else:
            actual.append(linea)
    if actual:
        bloques.append(actual)
    return bloques


def es_solo_comentario(bloque: list[str]) -> bool:
    lineas = [l.strip() for l in bloque]
    if all(l.startswith("--") for l in lineas):
        return True
    return lineas[0].startswith("/*") and lineas[-1].endswith("*/")


def rotulo(bloque: list[str]) -> str:
    """La primera linea de verdad del bloque, para saber que esta corriendo."""
    dentro = False
    for linea in bloque:
        l = linea.strip()
        if dentro:
            if l.endswith("*/"):
                dentro = False
            continue
        if l.startswith("/*"):
            if not l.endswith("*/"):
                dentro = True
            continue
        if l.startswith("--") or not l:
            continue
        return l[:70].replace("'", "''")
    return "(sin consulta)"


def comentarios_iniciales(bloque: list[str]) -> list[str]:
    """Las lineas de comentario con las que ARRANCA el bloque.

    El curso describe cada consulta justo encima y sin linea en blanco de por
    medio -'-- Retrieve All Customer Data'-, asi que el comentario viaja dentro
    del mismo bloque que la consulta y es el mejor rotulo que hay.
    """
    tomadas: list[str] = []
    for linea in bloque:
        l = linea.strip()
        if l.startswith("--") or l.startswith("/*"):
            tomadas.append(linea)
            continue
        break
    return tomadas


def rotulo_de_comentario(bloque: list[str]) -> str:
    """El texto del comentario que venia encima, limpio de guiones y asteriscos."""
    partes: list[str] = []
    for linea in bloque:
        l = linea.strip().lstrip("-").lstrip("/*").rstrip("*/").strip()
        l = l.strip("=").strip()
        if l:
            partes.append(l)
    texto = " ".join(partes)
    return texto[:70].replace("'", "''")


def armar_lotes(texto: str) -> str:
    """Un GO entre consulta y consulta, y un PRINT que rotula cada una.

    El PRINT va en SU PROPIO lote, antes de la consulta. Si fuera en el mismo
    y la consulta no compilara, el rotulo tampoco saldria y no se sabria cual
    de todas fallo.
    """
    bloques = partir_en_bloques(texto)
    salida: list[str] = []
    comentario_pendiente: list[str] = []
    for bloque in bloques:
        if es_solo_comentario(bloque):
            comentario_pendiente = bloque
            continue
        consulta = comentario_pendiente + bloque
        # El rotulo sale del comentario que el curso escribio encima -'Find the
        # total score por country'- y no de la consulta, porque 28 consultas que
        # empiezan con SELECT dan 28 rotulos identicos.
        etiqueta = (rotulo_de_comentario(comentarios_iniciales(bloque))
                    or rotulo_de_comentario(comentario_pendiente)
                    or rotulo(bloque))
        comentario_pendiente = []
        salida.append("PRINT '';")
        salida.append("PRINT '>>> " + etiqueta + "';")
        salida.append("GO")
        salida.extend(consulta)
        salida.append("GO")
    return NL.join(salida) + NL


def main() -> None:
    p = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("archivo", nargs="?", help="archivo .sql a correr")
    p.add_argument("-q", "--consulta", help="una consulta escrita aqui mismo")
    p.add_argument("-b", "--base", default="SalesDB",
                   help="base donde arranca la sesion (por defecto SalesDB; "
                        "la linea USE del script manda sobre esto)")
    p.add_argument("--tablas", action="store_true",
                   help="lista las tablas de la base con su conteo de filas")
    p.add_argument("--entero", action="store_true",
                   help="manda el archivo sin cortarlo: para procedimientos, "
                        "triggers y transacciones")
    a = p.parse_args()

    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")

    if a.tablas:
        sql = ("set nocount on;"
               " select s.name as esquema, t.name as tabla, p.rows as filas"
               " from sys.tables t"
               " join sys.schemas s on s.schema_id = t.schema_id"
               " join sys.partitions p on p.object_id = t.object_id"
               "   and p.index_id in (0,1)"
               " order by s.name, t.name;")
        raise SystemExit(correr(a.base, sql))

    if a.consulta:
        raise SystemExit(correr(a.base, a.consulta))

    if not a.archivo:
        p.error("dime un archivo, o -q con una consulta, o --tablas")

    ruta = Path(a.archivo)
    if not ruta.is_absolute():
        ruta = Path(__file__).resolve().parent / ruta
    if not ruta.exists():
        p.error(f"no existe {ruta}")

    texto = ruta.read_text(encoding="utf-8")
    raise SystemExit(correr(a.base, texto if a.entero else armar_lotes(texto)))


if __name__ == "__main__":
    main()
