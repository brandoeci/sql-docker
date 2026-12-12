"""Califica un reto comparando tu consulta contra la solucion, en el motor.

    python calificar.py 01-diagnostico           califica las ocho
    python calificar.py 01-diagnostico -n 3      solo la 3
    python calificar.py 01-diagnostico -p 3      muestra la PISTA de la 3
    python calificar.py 01-diagnostico -s 3      muestra la solucion de la 3

COMO CALIFICA
  No compara el texto de tu SQL con el mio: compara los RESULTADOS. Corre tu
  consulta y la solucion contra la misma base y mira si devuelven las mismas
  filas. Hay mas de una forma de escribir cada respuesta y todas valen.

  Si las filas son las mismas pero en otro orden, lo dice aparte, porque a
  veces el enunciado pide un orden y a veces no.

  Las cifras esperadas no estan escritas en ningun lado: salen de correr la
  solucion. Asi no hay numero inventado que se desactualice.

EL FORMATO DE LOS ARCHIVOS
  Cada pregunta arranca con una linea '-- @N'. Lo que sigue en comentarios es
  el enunciado; lo que sigue en SQL es la respuesta. El archivo de soluciones
  usa las mismas marcas.
"""

from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path

CONTENEDOR = "sql-curso"
SQLCMD = "/opt/mssql-tools18/bin/sqlcmd"
USUARIO = "sa"
CLAVE = "SqlServer!2026"
BASE = "SalesDB"

NL = chr(10)
AQUI = Path(__file__).resolve().parent
RETOS = AQUI / "retos"


def ejecutar(consulta: str) -> tuple[bool, list[str]]:
    """Devuelve (salio_bien, filas). Sin encabezados: solo datos.

    El 'set nocount on' y el 'USE' van en SU PROPIO lote, separados por GO.
    Tienen que ir separados porque una consulta que empieza con WITH -una CTE-
    debe ser la primera instruccion de su lote; pegada a un SET, SQL Server la
    rechaza.
    """
    entrada = ("set nocount on;" + NL + "USE " + BASE + ";" + NL + "GO" + NL
               + consulta + NL)
    cmd = [
        "docker", "exec", "-i", CONTENEDOR, SQLCMD,
        "-S", "localhost", "-U", USUARIO, "-P", CLAVE,
        "-C", "-d", BASE,
        "-h", "-1",      # sin encabezados
        "-W", "-s", "|",
    ]
    try:
        r = subprocess.run(cmd, input=entrada, text=True, encoding="utf-8",
                           errors="replace", capture_output=True)
    except FileNotFoundError:
        return False, ["no encuentro docker en el PATH"]
    salida = (r.stdout or "") + (r.stderr or "")
    filas = [l.rstrip() for l in salida.splitlines() if l.strip()]
    errores = [l for l in filas if l.startswith("Msg ") or "Sqlcmd:" in l]
    if errores:
        # el mensaje de SQL Server viene en la linea siguiente al 'Msg'
        detalle = []
        for i, l in enumerate(filas):
            if l.startswith("Msg "):
                detalle.append(filas[i + 1] if i + 1 < len(filas) else l)
        return False, detalle or errores
    return True, [l for l in filas if "Changed database context" not in l]


def leer(ruta: Path) -> dict[str, dict[str, str]]:
    preguntas: dict[str, dict[str, str]] = {}
    numero = None
    enunciado: list[str] = []
    pistas: list[str] = []
    consulta: list[str] = []
    vio_sql = False

    def guardar():
        if numero is not None:
            preguntas[numero] = {
                "enunciado": " ".join(enunciado).strip(),
                "pista": NL.join(pistas).strip(),
                "consulta": NL.join(consulta).strip(),
            }

    for linea in ruta.read_text(encoding="utf-8").splitlines():
        s = linea.strip()
        if s.startswith("-- @"):
            guardar()
            resto = s[4:]
            digitos = ""
            i = 0
            while i < len(resto) and resto[i].isdigit():
                digitos += resto[i]
                i += 1
            numero = digitos
            enunciado = [resto[i:].strip()] if resto[i:].strip() else []
            pistas = []
            consulta = []
            vio_sql = False
            continue
        if numero is None:
            continue
        if s.startswith("--") and not vio_sql:
            texto = s.lstrip("-").strip()
            # las lineas '-- pista:' son ayuda, no enunciado: van aparte para
            # que no se las lea de una quien solo queria el enunciado.
            if texto.lower().startswith("pista:"):
                pistas.append(texto[6:].strip())
            else:
                enunciado.append(texto)
            continue
        if s.startswith("/*") or s.startswith("*"):
            continue
        if s:
            vio_sql = True
        if vio_sql:
            consulta.append(linea)
    guardar()
    return preguntas


def main() -> None:
    p = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("reto", help="nombre del reto, por ejemplo 01-diagnostico")
    p.add_argument("-n", "--numero", help="califica solo esa pregunta")
    p.add_argument("-p", "--pista", help="muestra la pista de esa pregunta")
    p.add_argument("-s", "--solucion", help="muestra la solucion de esa pregunta")
    a = p.parse_args()

    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")

    mio = RETOS / (a.reto + ".sql")
    suyo = RETOS / (a.reto + ".solucion.sql")
    for f in (mio, suyo):
        if not f.exists():
            p.error("no existe " + str(f))

    mias = leer(mio)
    soluciones = leer(suyo)

    if a.pista:
        s = soluciones.get(a.pista)
        if not s:
            p.error("no hay pregunta " + a.pista)
        print("--- pista de la " + a.pista + " ---")
        print(s["enunciado"])
        print()
        if s["pista"]:
            for l in s["pista"].splitlines():
                print("  " + l)
        else:
            print("  esa pregunta no tiene pista escrita.")
        return

    if a.solucion:
        s = soluciones.get(a.solucion)
        if not s:
            p.error("no hay solucion para la pregunta " + a.solucion)
        print("--- pregunta " + a.solucion + " ---")
        print(s["enunciado"])
        print()
        print(s["consulta"])
        return

    numeros = [a.numero] if a.numero else sorted(soluciones, key=int)
    buenas = 0
    sin_responder = 0

    for n in numeros:
        sol = soluciones.get(n)
        mia = mias.get(n)
        if sol is None:
            print("  " + n + ": no hay solucion para esa pregunta")
            continue
        print()
        print("=" * 72)
        print(n + ". " + (mia or sol)["enunciado"])
        print("=" * 72)

        if mia is None or not mia["consulta"]:
            print("  SIN RESPONDER")
            sin_responder += 1
            continue

        ok_sol, esperado = ejecutar(sol["consulta"])
        if not ok_sol:
            print("  la solucion misma fallo, avisame:", esperado[:2])
            continue
        ok_mia, obtenido = ejecutar(mia["consulta"])
        if not ok_mia:
            print("  tu consulta no corre:")
            for l in obtenido[:3]:
                print("    " + l)
            if sol["pista"]:
                print("    pista:  python calificar.py " + a.reto + " -p " + n)
            continue

        if obtenido == esperado:
            print("  BIEN  (" + str(len(obtenido)) + (" fila)" if len(obtenido) == 1 else " filas)"))
            buenas += 1
        elif sorted(obtenido) == sorted(esperado):
            print("  CASI: las filas son las correctas, el ORDEN no.")
            print("  relee el enunciado y mira si pedia un orden.")
        else:
            print("  MAL")
            print("  esperaba " + str(len(esperado)) + " filas:")
            for l in esperado[:8]:
                print("    " + l)
            print("  tu devolviste " + str(len(obtenido)) + ":")
            for l in obtenido[:8]:
                print("    " + l)
            if sol["pista"]:
                print("  pista:  python calificar.py " + a.reto + " -p " + n)

    if not a.numero:
        print()
        print("=" * 72)
        print("  " + str(buenas) + " de " + str(len(numeros)) + " bien"
              + (", " + str(sin_responder) + " sin responder" if sin_responder else ""))
        print("=" * 72)


if __name__ == "__main__":
    main()
