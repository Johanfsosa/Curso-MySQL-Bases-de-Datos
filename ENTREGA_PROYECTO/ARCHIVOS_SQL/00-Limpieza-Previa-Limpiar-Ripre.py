
"""
Limpieza RIPREE -> CSV listos para MySQL
Entrada (tal cual se descarga de la web, UTF-16-LE, separador ;):
  - EmpresasPublicas_*.csv
  - InstalacionesPublicas_*.csv
Salida (UTF-8, separador coma, con cabecera):
  - operadores_limpio.csv       (1 fila por empresa, PK = codigo_operador)
  - CORRECCION 1FN: antes tipo_empresa = 'CPO,EMSP' (multivalor en un campo).
    Ahora es_cpo / es_emsp (0/1, dos columnas atomicas). La BD real no guarda
    tipo_empresa, pero el CSV de staging ya no viola 1FN.
  - estaciones_limpio.csv       (1 fila por instalacion, PK = codigo_instalacion)
  - puntos_carga_limpio.csv     (1 fila por CONECTOR, PK = codigo_punto + id_conector)
Reglas aplicadas:
  1. Quita el formato Excel:  ="39.59"  ->  39.59   y  ="28025" -> 28025
  2. Potencia: "350,00 kW" -> 350.00 | Voltaje: "400 V" -> 400 | Intensidad: "32,00 A" -> 32.00
  3. Fecha: "19/01/2024 12:09:05" -> "2024-01-19 12:09:05"
  4. ESTATUS vacio -> NULL (en el CSV queda vacio). NO se filtra por ESTATUS:
     solo 375 de 43484 filas ponen OPERATIVO, el resto viene vacio.
  5. Operador: si un mismo codigo tiene 2 nombres (ej. ES*ATE), se queda
     el nombre mas frecuente en Instalaciones. En Empresas se queda la razon social tal cual.
  6. Sin duplicados: operadores por codigo, estaciones por codigo_instalacion,
     puntos por (codigo_punto, id_conector).
"""
import csv, re, sys
from collections import Counter, defaultdict
from datetime import datetime
from pathlib import Path

BASE = Path(__file__).parent
# Si ejecutas desde otro sitio, cambia estas 2 rutas:
# Busca los CSV en la misma carpeta que este script (asi vale en tu PC y aqui)
def _buscar(patron):
    hits = sorted(BASE.glob(patron)) + sorted(Path.cwd().glob(patron))
    if not hits: raise FileNotFoundError(f"No encuentro {patron}. Pon el CSV junto al script.")
    return hits[0]
EMPRESAS_IN = _buscar("EmpresasPublicas_*.csv")
INSTALACIONES_IN = _buscar("InstalacionesPublicas_*.csv")
SALIDA = BASE / "limpios"
SALIDA.mkdir(exist_ok=True)

def limpia_excel(v):
    """Quita ="..." , " y espacios.  ="39.59" -> 39.59"""
    if v is None: return ""
    v = str(v).strip()
    if v.startswith('="') and v.endswith('"'): v = v[2:-1]
    elif v.startswith("="): v = v[1:]
    return v.strip().strip('"').strip()

def limpia_numero(v, unidad):
    """'350,00 kW' -> '350.00' | '400 V' -> '400' | '' -> ''"""
    v = limpia_excel(v)
    if not v: return ""
    v = v.replace(unidad, "").strip().replace(",", ".")
    try: float(v)
    except ValueError: return ""
    return v

def limpia_fecha(v):
    """'19/01/2024 12:09:05' -> '2024-01-19 12:09:05' | '' -> ''"""
    v = limpia_excel(v)
    if not v: return ""
    try: return datetime.strptime(v, "%d/%m/%Y %H:%M:%S").strftime("%Y-%m-%d %H:%M:%S")
    except ValueError: return ""

def leer_csv_ruta(p):
    with open(p, encoding="utf-16-le", newline="") as f:
        return list(csv.DictReader(f, delimiter=";"))

def escribir(nombre, fieldnames, filas):
    ruta = SALIDA / nombre
    with open(ruta, "w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fieldnames, delimiter=",", quoting=csv.QUOTE_MINIMAL)
        w.writeheader(); w.writerows(filas)
    print(f"{nombre}: {len(filas)} filas -> {ruta}")

# ---------- 1. OPERADORES ----------
empresas = leer_csv_ruta(EMPRESAS_IN)
# OJO: 345 filas pero solo 281 empresas distintas.
# 64 empresas aparecen 2 veces: una como CPO y otra como EMSP, con el mismo
# CIF y el mismo codigo. Si guardamos 345 filas, codigo_operador no puede ser PK.
# Solucion: 1 fila por empresa, con tipo_empresa = 'CPO', 'EMSP' o 'CPO,EMSP'.
from collections import OrderedDict
por_codigo = OrderedDict()
for e in empresas:
    codigo = limpia_excel(e["Código Id"])
    tipo = limpia_excel(e["Tipo Empresa"])
    if codigo not in por_codigo:
        por_codigo[codigo] = {
            "codigo_operador": codigo,
            "cif": limpia_excel(e["CIF"]),
            "razon_social": limpia_excel(e["Razón Social"]),
            "tipo_empresa": tipo,
            "domicilio": limpia_excel(e["Domicilio"]),
            "pais": limpia_excel(e["País"]),
            "comunidad_autonoma": limpia_excel(e["Comunidad Autónoma"]),
            "provincia": limpia_excel(e["Provincia"]),
            "municipio": limpia_excel(e["Municipio"]),
            "codigo_postal": limpia_excel(e["Código Postal"]),
            "web": limpia_excel(e["Web"]),
            "es_cpo": 1 if tipo == "CPO" else 0,
            "es_emsp": 1 if tipo == "EMSP" else 0,
        }
    else:
        if tipo == "CPO": por_codigo[codigo]["es_cpo"] = 1
        if tipo == "EMSP": por_codigo[codigo]["es_emsp"] = 1
operadores = []
for o in por_codigo.values():
    operadores.append(o)
print(f"Empresas: 345 filas en bruto -> {len(operadores)} empresas distintas (64 son CPO y EMSP a la vez: es_cpo=1 y es_emsp=1)")

# Nombre mas frecuente por codigo en Instalaciones (para detectar los 3 casos con 2 nombres)
inst = leer_csv_ruta(INSTALACIONES_IN)
nombres_por_codigo = defaultdict(Counter)
for r in inst:
    nombres_por_codigo[limpia_excel(r["COD.OPERADOR"])][limpia_excel(r["NOMBRE OPERADOR"])] += 1
for codigo, contador in nombres_por_codigo.items():
    if len(contador) > 1:
        print(f"AVISO operador {codigo} con {len(contador)} nombres: {dict(contador)} -> se usa '{contador.most_common(1)[0][0]}'")

# ---------- 2. ESTACIONES (1 fila por COD.INSTALACION) ----------
estaciones, vistos_est = [], set()
for r in inst:
    codigo = limpia_excel(r["COD.INSTALACION"])
    if codigo in vistos_est: continue
    vistos_est.add(codigo)
    estaciones.append({
        "codigo_instalacion": codigo,
        "nombre_instalacion": limpia_excel(r["NOMBRE INSTALACION"]),
        "direccion": limpia_excel(r["DIRECCIÓN"]),
        "codigo_postal": limpia_excel(r["CODIGO POSTAL"]),
        "municipio": limpia_excel(r["MUNICIPIO"]),
        "provincia": limpia_excel(r["PROVINCIA"]),
        "comunidad_autonoma": limpia_excel(r["COMUNIDAD AUTONOMA"]),
        "latitud": limpia_numero(r["LATITUD"], ""),
        "longitud": limpia_numero(r["LONGITUD"], ""),
        "localizacion": limpia_excel(r["LOCALIZACION"]),
        "tipo_horario_apertura": limpia_excel(r["TIPO HORARIO APERTURA"]),
        "horario_apertura": limpia_excel(r["HORARIO APERTURA"]),
        "tipos_servicios": limpia_excel(r["TIPOS DE SERVICIOS"]),
        "codigo_operador": limpia_excel(r["COD.OPERADOR"]),
        "nombre_operador_instalaciones": nombres_por_codigo[limpia_excel(r["COD.OPERADOR"])].most_common(1)[0][0],
        "fecha_ultima_modificacion": limpia_fecha(r["FECHA DE ULTIMA MODIFICACION"]),
    })

# ---------- 3. PUNTOS DE CARGA (1 fila por CONECTOR) ----------
puntos, vistos_p = [], set()
for r in inst:
    clave = (limpia_excel(r["COD. PUNTO DE RECARGA"]), limpia_excel(r["ID. CONECTOR"]))
    if clave in vistos_p: continue
    vistos_p.add(clave)
    puntos.append({
        "codigo_punto": clave[0],
        "id_punto_recarga": limpia_excel(r["ID. PUNTO DE RECARGA"]),
        "id_conector": clave[1],
        "codigo_instalacion": limpia_excel(r["COD.INSTALACION"]),
        "tipo_conector": limpia_excel(r["TIPO CONECTOR"]),
        "tipo_carga": limpia_excel(r["TIPO DE CARGA"]),
        "formato": limpia_excel(r["FORMATO"]),
        "potencia_kw": limpia_numero(r["POTENCIA MAXIMA"], "kW"),
        "voltaje_v": limpia_numero(r["VOLTAJE"], "V"),
        "intensidad_a": limpia_numero(r["INTENSIDAD"], "A"),
        "accesibilidad": limpia_excel(r["ACCESIBILIDAD"]),
        "estatus": limpia_excel(r["ESTATUS"]),  # vacio = sin dato, NO filtrar
        "metodos_pago": limpia_excel(r["METODOS DE PAGOS"]),
    })

escribir("operadores_limpio.csv",
    ["codigo_operador","cif","razon_social","es_cpo","es_emsp","domicilio","pais","comunidad_autonoma","provincia","municipio","codigo_postal","web"], operadores)
escribir("estaciones_limpio.csv",
    ["codigo_instalacion","nombre_instalacion","direccion","codigo_postal","municipio","provincia","comunidad_autonoma","latitud","longitud","localizacion","tipo_horario_apertura","horario_apertura","tipos_servicios","codigo_operador","nombre_operador_instalaciones","fecha_ultima_modificacion"], estaciones)
escribir("puntos_carga_limpio.csv",
    ["codigo_punto","id_punto_recarga","id_conector","codigo_instalacion","tipo_conector","tipo_carga","formato","potencia_kw","voltaje_v","intensidad_a","accesibilidad","estatus","metodos_pago"], puntos)

print("Hecho. Comprueba: operadores=281 empresas distintas, estaciones=12197, puntos=43484")
print("Si un operador de estaciones no esta en operadores, el LOAD DATA fallara por FK: revisa el aviso de arriba.")
