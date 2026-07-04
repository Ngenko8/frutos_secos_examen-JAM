# Verificar respaldo de fotos y videos en Google Photos

Herramienta local en Python para comprobar que las fotos y videos de una
carpeta (por ejemplo, las del equipo) **estén respaldados en tu Google Photos**.

## ¿Por qué funciona así (con Google Takeout)?

Desde el **31 de marzo de 2025**, Google restringió su API de Google Photos.
Una aplicación de terceros **ya no puede listar toda tu biblioteca**; solo puede
ver lo que ella misma subió o lo que tú elijas manualmente. Por eso, la forma
**confiable, verificable y 100 % controlada por ti** es comparar tu carpeta
local contra una **exportación oficial de tu propia cuenta**, hecha con
**Google Takeout**.

Ventajas de este enfoque:

- El acceso a tus fotos pasa siempre por **tu** descarga y **tu** cuenta de Google.
- No depende de ninguna API que Google pueda cambiar o cerrar.
- Puedes **leer todo el código** antes de ejecutarlo (son ~250 líneas, sin librerías externas).
- La herramienta **no sube nada, no borra nada y no se conecta a internet**: solo lee y compara archivos.

---

## Paso 1 — Exportar tu Google Photos con Takeout

1. Entra a **https://takeout.google.com** con tu cuenta.
2. Pulsa **"Anular selección de todo"**.
3. Baja hasta **"Google Fotos"** y actívalo (puedes elegir álbumes concretos, como el del equipo, para que sea más rápido).
4. Pulsa **"Siguiente paso"** y crea la exportación (formato `.zip`).
5. Cuando llegue el correo, **descarga y descomprime** el archivo. Obtendrás una carpeta parecida a:

   ```
   Takeout/
     └── Google Fotos/
           ├── 2023/
           ├── 2024/
           └── Álbum del equipo/
   ```

> Nota: en cuentas grandes la exportación puede tardar desde minutos hasta
> varias horas. Si solo te interesa el equipo, exporta solo ese álbum.

## Paso 2 — Tener a mano la carpeta local del equipo

Ubica en tu computadora la carpeta con las fotos/videos del equipo que quieres
verificar (por ejemplo, `C:\Fotos del equipo` o `/home/jorge/Fotos_del_equipo`).

## Paso 3 — Ejecutar la verificación

Necesitas **Python 3** instalado (`python3 --version` para comprobarlo). No hace
falta instalar nada más.

```bash
python3 verificar_respaldo.py \
    --local "RUTA/DE/TU/CARPETA_DEL_EQUIPO" \
    --takeout "RUTA/DE/Takeout/Google Fotos"
```

Ejemplo real:

```bash
python3 verificar_respaldo.py \
    --local "/home/jorge/Fotos_del_equipo" \
    --takeout "/home/jorge/Descargas/Takeout/Google Fotos"
```

La herramienta te mostrará en pantalla:

- cuántas fotos/videos hay en cada lado,
- **cuáles NO están respaldados** (los que deberías subir a Google Photos),
- y generará un reporte `reporte_respaldo.csv` con el detalle completo.

El programa termina con código de salida `1` si encuentra archivos faltantes, o
`0` si todo está respaldado (útil si algún día lo automatizas).

---

## Opciones

| Opción        | Para qué sirve |
|---------------|----------------|
| `--local`     | Carpeta local a verificar (obligatoria). |
| `--takeout`   | Carpeta de la exportación de Google Takeout (obligatoria). |
| `--estricto`  | Exige que coincidan **nombre Y tamaño**. Si el nombre coincide pero el tamaño no, lo marca como **DUDOSO** en vez de RESPALDADO. |
| `--hash`      | Compara por **contenido exacto** (SHA-256). Es lo más seguro, pero más lento. Ojo: no coincidirá si Google guardó una versión comprimida (calidad "Ahorro de almacenamiento"). |
| `--csv`       | Ruta del reporte CSV (por defecto `reporte_respaldo.csv`). |

### ¿Qué modo usar?

- **Por defecto (recomendado):** empareja por **nombre de archivo** (tolerando
  los sufijos que agrega Takeout como `-editado` o `(1)`). Es lo más práctico.
- **`--estricto`:** úsalo si quieres detectar casos donde el nombre coincide
  pero el archivo podría ser distinto (otra versión, recorte, etc.).
- **`--hash`:** úsalo solo si subiste tus fotos en calidad **"Original"**. Si
  usaste "Ahorro de almacenamiento", Google recomprime las imágenes y el hash
  no coincidirá aunque sí estén respaldadas.

---

## Cómo interpretar el resultado

- **RESPALDADO**: el archivo local aparece en tu exportación de Google Photos. ✅
- **FALTANTE**: no se encontró en la exportación → conviene subirlo a Google Photos. ⚠️
- **DUDOSO** (solo con `--estricto`): mismo nombre pero distinto tamaño; revísalo a mano.

## Privacidad y seguridad

- Todo corre **en tu propia computadora**. La herramienta **no envía datos a
  ningún servidor** ni requiere claves ni contraseñas.
- No modifica, no sube y no borra tus fotos: solo **lee** los archivos para
  comparar nombres, tamaños y (opcionalmente) su contenido.
- Puedes revocar el acceso de Google Takeout en cualquier momento desde tu
  cuenta de Google; la herramienta no guarda ninguna credencial.
