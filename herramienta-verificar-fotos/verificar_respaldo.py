#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
verificar_respaldo.py
=====================

Verifica que las fotos y videos de una carpeta local (por ejemplo, las del
equipo) esten respaldados en Google Photos.

Como no es posible listar toda tu biblioteca de Google Photos con la API
publica (Google la restringio en marzo de 2025), este script compara tu
carpeta local contra una exportacion oficial de tu cuenta hecha con
**Google Takeout** (https://takeout.google.com). De esa forma el acceso a tus
fotos pasa siempre por TU descarga y TU cuenta: es verificable y no depende de
ninguna API que Google pueda cambiar.

Uso basico:

    python3 verificar_respaldo.py --local RUTA_CARPETA_EQUIPO --takeout RUTA_TAKEOUT

Ejemplo:

    python3 verificar_respaldo.py \\
        --local "/home/jorge/Fotos_del_equipo" \\
        --takeout "/home/jorge/Takeout/Google Fotos"

Solo usa la libreria estandar de Python 3. No necesitas instalar nada.
"""

import argparse
import csv
import hashlib
import os
import re
import sys
from collections import defaultdict

# Extensiones que consideramos "foto" o "video".
EXTENSIONES_FOTO = {
    ".jpg", ".jpeg", ".png", ".heic", ".heif", ".gif", ".webp",
    ".bmp", ".tif", ".tiff", ".dng", ".raw", ".cr2", ".cr3",
    ".nef", ".arw", ".rw2", ".orf", ".raf",
}
EXTENSIONES_VIDEO = {
    ".mp4", ".mov", ".avi", ".mkv", ".m4v", ".3gp", ".3g2",
    ".webm", ".mts", ".m2ts", ".mpg", ".mpeg", ".wmv", ".flv",
}
EXTENSIONES_MEDIA = EXTENSIONES_FOTO | EXTENSIONES_VIDEO

# Sufijos que Google Takeout suele agregar y que conviene ignorar al comparar
# por nombre (p. ej. "IMG_1234-editado.jpg" o "IMG_1234(1).jpg").
_SUFIJOS_EDITADO = [
    "-editado", "-edited", "-ha editado", "-modifie",
]
_RE_DUPLICADO = re.compile(r"\(\d+\)$")          # "(1)", "(2)", ...
_RE_NUM_TRAILING = re.compile(r"[_-]?\d+$")       # numeracion final residual


def es_media(nombre):
    """Devuelve True si el archivo tiene una extension de foto o video."""
    _, ext = os.path.splitext(nombre)
    return ext.lower() in EXTENSIONES_MEDIA


def tipo_media(nombre):
    _, ext = os.path.splitext(nombre)
    ext = ext.lower()
    if ext in EXTENSIONES_FOTO:
        return "foto"
    if ext in EXTENSIONES_VIDEO:
        return "video"
    return "otro"


def normalizar_nombre(nombre):
    """
    Normaliza el nombre de un archivo para comparar de forma tolerante:
    - pasa a minusculas
    - quita la extension
    - quita sufijos que agrega Takeout (-editado, (1), etc.)
    """
    base, _ = os.path.splitext(nombre)
    base = base.lower().strip()

    for suf in _SUFIJOS_EDITADO:
        if base.endswith(suf):
            base = base[: -len(suf)]
            base = base.strip()

    base = _RE_DUPLICADO.sub("", base).strip()
    return base


def sha256_archivo(ruta, bloque=1024 * 1024):
    """Calcula el hash SHA-256 del contenido de un archivo."""
    h = hashlib.sha256()
    with open(ruta, "rb") as f:
        for trozo in iter(lambda: f.read(bloque), b""):
            h.update(trozo)
    return h.hexdigest()


def recorrer_media(raiz):
    """
    Recorre 'raiz' recursivamente y devuelve una lista de dicts con la
    informacion de cada archivo de foto/video encontrado.
    """
    encontrados = []
    for carpeta, _dirs, archivos in os.walk(raiz):
        for nombre in archivos:
            if not es_media(nombre):
                continue
            ruta = os.path.join(carpeta, nombre)
            try:
                tam = os.path.getsize(ruta)
            except OSError:
                tam = -1
            encontrados.append(
                {
                    "ruta": ruta,
                    "nombre": nombre,
                    "nombre_norm": normalizar_nombre(nombre),
                    "tam": tam,
                    "tipo": tipo_media(nombre),
                }
            )
    return encontrados


def construir_indice(items, usar_hash=False):
    """
    Construye indices del lado de Takeout para buscar rapido:
    - por nombre normalizado
    - por (nombre_norm, tamano)
    - por hash de contenido (opcional)
    """
    por_nombre = defaultdict(list)
    por_nombre_tam = defaultdict(list)
    por_hash = {}

    for it in items:
        por_nombre[it["nombre_norm"]].append(it)
        por_nombre_tam[(it["nombre_norm"], it["tam"])].append(it)
        if usar_hash:
            try:
                it["hash"] = sha256_archivo(it["ruta"])
                por_hash[it["hash"]] = it
            except OSError:
                it["hash"] = None

    return por_nombre, por_nombre_tam, por_hash


def clasificar(local_items, indices, estricto, usar_hash):
    """
    Para cada archivo local decide si esta respaldado o no.
    Devuelve (respaldados, faltantes, dudosos).
    """
    por_nombre, por_nombre_tam, por_hash = indices
    respaldados, faltantes, dudosos = [], [], []

    for it in local_items:
        if usar_hash:
            try:
                h = sha256_archivo(it["ruta"])
            except OSError:
                h = None
            it["hash"] = h
            if h and h in por_hash:
                it["motivo"] = "coincidencia exacta por contenido (hash)"
                respaldados.append(it)
                continue

        clave_exacta = (it["nombre_norm"], it["tam"])
        if clave_exacta in por_nombre_tam:
            it["motivo"] = "coincide nombre + tamano"
            respaldados.append(it)
            continue

        candidatos = por_nombre.get(it["nombre_norm"], [])
        if candidatos:
            if estricto:
                # En modo estricto, si el nombre coincide pero el tamano no,
                # lo marcamos como dudoso (podria ser otra version del archivo).
                it["motivo"] = (
                    "mismo nombre pero distinto tamano "
                    "(posible version comprimida o archivo diferente)"
                )
                dudosos.append(it)
            else:
                it["motivo"] = "coincide por nombre (tamano distinto)"
                respaldados.append(it)
            continue

        it["motivo"] = "no se encontro en la exportacion de Google Photos"
        faltantes.append(it)

    return respaldados, faltantes, dudosos


def formatear_tam(n):
    if n is None or n < 0:
        return "?"
    for unidad in ["B", "KB", "MB", "GB"]:
        if n < 1024:
            return f"{n:.0f} {unidad}" if unidad == "B" else f"{n:.1f} {unidad}"
        n /= 1024
    return f"{n:.1f} TB"


def escribir_csv(ruta_csv, respaldados, faltantes, dudosos):
    with open(ruta_csv, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["estado", "tipo", "nombre", "tamano_bytes", "ruta_local", "detalle"])
        for grupo, estado in (
            (faltantes, "FALTANTE"),
            (dudosos, "DUDOSO"),
            (respaldados, "RESPALDADO"),
        ):
            for it in grupo:
                w.writerow(
                    [estado, it["tipo"], it["nombre"], it["tam"], it["ruta"], it.get("motivo", "")]
                )


def main():
    p = argparse.ArgumentParser(
        description="Verifica que tus fotos/videos locales esten respaldados "
        "en Google Photos, comparando contra una exportacion de Google Takeout.",
    )
    p.add_argument(
        "--local",
        required=True,
        help="Carpeta con las fotos/videos del equipo que quieres verificar.",
    )
    p.add_argument(
        "--takeout",
        required=True,
        help="Carpeta de la exportacion de Google Takeout (tu Google Photos).",
    )
    p.add_argument(
        "--estricto",
        action="store_true",
        help="Exige que coincidan nombre Y tamano. Si el nombre coincide pero "
        "el tamano no, lo marca como DUDOSO en vez de RESPALDADO.",
    )
    p.add_argument(
        "--hash",
        dest="usar_hash",
        action="store_true",
        help="Compara por contenido exacto (SHA-256). Es lo mas seguro, pero "
        "mas lento y NO coincidira si Google guardo una version comprimida "
        "(calidad 'Ahorro de almacenamiento').",
    )
    p.add_argument(
        "--csv",
        default="reporte_respaldo.csv",
        help="Ruta del reporte CSV a generar (por defecto: reporte_respaldo.csv).",
    )
    args = p.parse_args()

    for etiqueta, ruta in (("--local", args.local), ("--takeout", args.takeout)):
        if not os.path.isdir(ruta):
            print(f"ERROR: la carpeta {etiqueta} no existe: {ruta}", file=sys.stderr)
            return 2

    print("Escaneando carpeta LOCAL:", args.local)
    local_items = recorrer_media(args.local)
    print(f"  -> {len(local_items)} fotos/videos encontrados.\n")

    print("Escaneando exportacion de Google Takeout:", args.takeout)
    takeout_items = recorrer_media(args.takeout)
    print(f"  -> {len(takeout_items)} fotos/videos encontrados.\n")

    if not local_items:
        print("No hay fotos ni videos en la carpeta local. Nada que verificar.")
        return 0
    if not takeout_items:
        print(
            "ATENCION: no se encontraron fotos/videos en la carpeta de Takeout.\n"
            "Verifica que apuntas a la carpeta correcta (suele ser 'Takeout/Google Fotos')."
        )
        return 1

    if args.usar_hash:
        print("Calculando hashes (esto puede tardar)...\n")

    indices = construir_indice(takeout_items, usar_hash=args.usar_hash)
    respaldados, faltantes, dudosos = clasificar(
        local_items, indices, args.estricto, args.usar_hash
    )

    print("=" * 60)
    print("RESULTADO")
    print("=" * 60)
    total = len(local_items)
    print(f"Total local:   {total}")
    print(f"  Respaldados: {len(respaldados)}")
    print(f"  Faltantes:   {len(faltantes)}")
    if args.estricto:
        print(f"  Dudosos:     {len(dudosos)}")
    print()

    if faltantes:
        print("--- NO RESPALDADAS (revisar/subir a Google Photos) ---")
        for it in faltantes:
            print(f"  [{it['tipo']}] {it['nombre']}  ({formatear_tam(it['tam'])})")
            print(f"        {it['ruta']}")
        print()

    if args.estricto and dudosos:
        print("--- DUDOSAS (mismo nombre, distinto tamano) ---")
        for it in dudosos:
            print(f"  [{it['tipo']}] {it['nombre']}  ({formatear_tam(it['tam'])})")
            print(f"        {it['motivo']}")
        print()

    escribir_csv(args.csv, respaldados, faltantes, dudosos)
    print(f"Reporte completo guardado en: {args.csv}")

    if faltantes:
        print("\nConclusion: hay archivos que NO parecen estar respaldados.")
        return 1
    print("\nConclusion: todas tus fotos/videos locales aparecen respaldados. ✅")
    return 0


if __name__ == "__main__":
    sys.exit(main())
