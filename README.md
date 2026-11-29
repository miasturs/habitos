# Tareas y Hábitos

App móvil (Flutter · Clean Architecture + MVVM) para gestionar tareas y hábitos. Proyecto de **publicación simulada** (Unidad IV).

**Funciones:** tareas con prioridad y fecha, hábitos con rachas, estadísticas, tema claro/oscuro, datos 100 % locales.

## Probar la app sin instalar nada
Cuando actives GitHub Pages (ver abajo), la app queda disponible en:

`https://<tu-usuario>.github.io/<nombre-del-repo>/`  (por ejemplo `https://miasturs.github.io/tareas_habitos/`)

## Instalar en Android (APK)
1. Ve a **Releases** y descarga el `.apk` de la última versión.
2. Ábrelo en el teléfono y permite "instalar apps desconocidas" si lo pide.

## Estructura
```
lib/models      entidades (Task, Habit)
lib/data        almacenamiento local (shared_preferences)
lib/state       ViewModel (AppState) + AppScope
lib/screens     pantallas (Tareas, Hábitos, Perfil)
test/           pruebas unitarias del dominio
store_assets/   icono, feature graphic y capturas para la ficha de tienda
docs/           ficha de tienda y notas
tools/          scripts para crear el keystore
.github/workflows/build-release.yml   CI/CD
```

## Ejecutar en local
```bash
flutter create --platforms=android,web --project-name tareas_habitos --org com.miasturs .   # solo la primera vez
git checkout -- lib test pubspec.yaml analysis_options.yaml                                   # restaura tus archivos si flutter create los tocó
flutter pub get
flutter run            # o: flutter run -d chrome
flutter test
```

## CI/CD (GitHub Actions)
El workflow `build-release.yml` se ejecuta en cada push a `main`:
- Compila **AAB** y **APK**; si existen los secrets del keystore los **firma** (jarsigner / apksigner).
- Valida el AAB con **bundletool**.
- Compila la versión **web** y la publica en **GitHub Pages**.
- Con un tag `v*` (p. ej. `v1.0.0`) crea un **GitHub Release** con los archivos.

### Secrets necesarios (Settings > Secrets and variables > Actions)
| Secret | Contenido |
|---|---|
| `KEYSTORE_BASE64` | keystore `.jks` codificado en Base64 |
| `KEYSTORE_PASSWORD` | contraseña del keystore |
| `KEY_ALIAS` | alias de la llave (`upload`) |
| `KEY_PASSWORD` | contraseña de la llave |

Sin estos secrets el workflow sigue funcionando, pero genera archivos con llave de depuración (no aptos para Play).

### Primer lanzamiento
1. Settings > Pages > **Source: GitHub Actions**.
2. Crea los 4 secrets (genera el keystore con `tools/generar_keystore.ps1` o `.sh`).
3. `git tag v1.0.0 && git push origin v1.0.0`

> Nunca subas el `.jks` ni contraseñas al repositorio (el `.gitignore` ya los excluye).
