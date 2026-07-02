# Instrucciones: Pushear a tu GitHub

Este repo está listo. Los pasos para publicarlo en tu GitHub (leoderja):

## 1. Crear el repo en GitHub (vía web)

Ve a https://github.com/new y crea un repo **público** llamado `frankie-langpacks`:
- Nombre: `frankie-langpacks`
- Descripción: "Language packs for Frankie PDF OCR module"
- Público: ✓
- NO inicialices con README (ya lo tienes localmente)

## 2. Agregar remote y pushear

En PowerShell/Bash desde esta carpeta (`C:\Proyectos\frankie-langpacks-git`):

```bash
git remote add origin https://github.com/leoderja/frankie-langpacks.git
git branch -M main
git push -u origin main
```

## 3. Crear un Release (v1.0.0)

Vía GitHub web o CLI. Ejemplo con CLI:

```bash
# Primero instala gh (GitHub CLI) si no lo tienes:
# https://cli.github.com/

# Luego:
gh release create v1.0.0 \
  --title "v1.0.0 — Initial langpacks" \
  --notes "Fast (4 idiomas: de/fr/it/pt) + Best (6 idiomas: de/en/fr/it/pt/es)" \
  fast/*.traineddata best/*.traineddata
```

O vía web:
- Ve a "Releases" → "Create a new release"
- Tag: `v1.0.0`
- Title: "v1.0.0 — Initial langpacks"
- Upload los 10 archivos (fast/ + best/)

**Nota:** en el Release, renombra los archivos a `{quality}-{lang}.traineddata`:
- `fast/deu.traineddata` → `fast-deu.traineddata` (o subenlos como están; Frankie sabrá arreglárselas)

## 4. Verificar que funciona

Tras crear el Release, la URL base será:
```
https://github.com/leoderja/frankie-langpacks/releases/download/v1.0.0/
```

Prueba en el navegador:
```
https://github.com/leoderja/frankie-langpacks/releases/download/v1.0.0/best-spa.traineddata
```

Debería descargar el archivo.

## Próximos pasos en Frankie

Una vez el repo público esté listo, la integración en Frankie requiere:

### Rust (ocr.rs)
- Comando `download_langpacks(quality, langs)` que descargue desde el Release
- Verificar SHA-256 contra `HASHES.json`
- Guardar en `LocalAppData\Frankie\tessdata\`
- Actualizar búsqueda de tessdata para incluir LocalAppData

### React (OcrView.tsx)
- Agregar selector de calidad (Rápido / Preciso)
- Mostrar estado de idiomas (descargado / disponible para descargar)
- Botón "descargar" con progreso

Ver `docs/INTEGRATION.md` para detalles técnicos.
