# Integración de Frankie con Langpacks (descarga bajo demanda)

## Arquitectura

Frankie descarga modelos de idioma desde este repo cuando el usuario lo solicita en la UI de OCR.

### Flujo

1. **UI (React)** — OcrView.tsx muestra selector de calidad (Rápido / Preciso) + checkbox de idiomas
2. **Descarga (Rust)** — comando `download_langpacks` descarga desde GitHub Releases, verifica SHA-256
3. **Almacenamiento** — `LocalAppData\Frankie\tessdata\` (paralelo al bundleado)
4. **Uso** — ocr.rs incluye automáticamente los descargados en la búsqueda de tessdata

## URLs y versionado

Base de descarga:
```
https://github.com/leoderja/frankie-langpacks/releases/download/v1.0.0/
```

Ejemplo:
```
GET https://github.com/leoderja/frankie-langpacks/releases/download/v1.0.0/best-spa.traineddata
```

**Nota:** El nombre de archivo en Release es `{quality}-{lang}.traineddata` (ej: `best-spa.traineddata`)

## Verificación de integridad

Cada archivo se descarga en temporal, se verifica el SHA-256 contra el valor en `HASHES.json`, y solo entonces se mueve a `LocalAppData\Frankie\tessdata\`.

```rust
// pseudocódigo
let remote_hash = calculate_sha256(&temp_file);
let expected_hash = hashes.models[quality][lang].sha256;
if remote_hash != expected_hash {
  return Err("Hash mismatch — archivo corrupto o alterado");
}
```

## Mapeo de calidades en la UI

### Rápido (tessdata_fast)
Bundleado (es/en) + descargables: deu, fra, ita, por

### Preciso (tessdata_best)
Descargables: deu, eng, fra, ita, por, spa

## Implementación Rust

### 1. Comando `download_langpacks`

```rust
#[tauri::command]
pub async fn download_langpacks(
    quality: String,        // "fast" o "best"
    langs: Vec<String>,     // ["spa", "eng"]
) -> Result<Vec<String>, String> {
    // descargar + verificar + instalar en LocalAppData
    // retornar lista de idiomas descargados exitosamente
}
```

### 2. Helper: actualizar búsqueda de tessdata

Modificar `find_tesseract` en ocr.rs para buscar TAMBIÉN en `LocalAppData\Frankie\tessdata\`:

```rust
fn find_tessdata_dir() -> PathBuf {
    // intentar LocalAppData\Frankie\tessdata primero
    // fallback al bundleado (resources\tesseract\tessdata)
}
```

## Implementación React

### UI en OcrView.tsx

```jsx
// Agregar selector de calidad (hoy no existe)
<div className="ocr-quality">
  <span className="ocr-label">Calidad:</span>
  <div className="ocr-quality-opts">
    <label>
      <input type="radio" name="quality" value="fast" checked={quality === "fast"} onChange={...} />
      Rápido (en línea)
    </label>
    <label>
      <input type="radio" name="quality" value="best" checked={quality === "best"} onChange={...} />
      Preciso (descargar)
    </label>
  </div>
</div>

// Mostrar estado de descarga (si es "best")
{quality === "best" && (
  <div className="ocr-download-status">
    {/* lista de idiomas con botón "descargar" si falta, "listo" si presente */}
  </div>
)}

// Al hacer OCR, pasar quality al comando
await ocrImageNative(tmp, langs, 300, quality);
```

## Estado del almacenamiento

La app puede chequear cuáles idiomas están disponibles:

```rust
pub fn list_available_langpacks() -> Vec<InstalledLangpack> {
    // listar tessdata en LocalAppData\Frankie\tessdata
    // retornar [{lang: "spa", quality: "best", path: "..."}]
}
```

Esto alimenta la UI para mostrar ✓ disponibles vs "descargar" faltantes.

## Consideraciones

- **Espacio en disco:** total ~63 MB. Alertar si espacio disponible < 500 MB
- **Progreso:** mostrar KB/s, MB totales, ETA durante descarga
- **Errores:** red caída, descarga truncada, hash incorrecto — reintentar hasta 3 veces, luego indicar error
- **Limpieza:** (futuro) UI para borrar idiomas descargados + recuperar espacio
