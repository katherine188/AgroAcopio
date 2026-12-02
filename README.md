# AgroAcopio

Plataforma de gestión de un centro de acopio agropecuario, en tres piezas que comparten datos a través de un servidor central:

| Carpeta | Pieza | Tecnología |
|---|---|---|
| `backend/` | Servidor que guarda los datos y **hace cumplir todas las reglas** | PocketBase + hooks JS (`pb_hooks/`) |
| `web/` | Panel del personal del centro | React + Vite + TypeScript, Tailwind, React Router, TanStack Query |
| `mobile/` | App Android de los productores | Flutter (Material 3, Riverpod) |

Las dos apps no se comunican entre sí: todo pasa por PocketBase con su SDK oficial (JS en la web, Dart en Flutter).

## Versiones usadas

> Complete estas dos líneas con las versiones reales de su equipo antes de entregar.

- **PocketBase**: `____` (`./pocketbase --version`). Mínimo 0.23: hooks y migraciones usan la API JS de 0.23+.
- **Flutter**: `____` canal *stable* (`flutter --version`), Dart ≥ 3.4.
- **Node.js**: 20 o superior.
- **Application id Android**: `com.agroacopio.productor`.

## Levantar el proyecto desde cero (máquina limpia)

### 1. Servidor (backend)

1. Descargue PocketBase para su sistema desde <https://pocketbase.io/docs/>, extraiga el ejecutable (`pocketbase.exe` en Windows, `pocketbase` en Linux/macOS) y cópielo **dentro de `backend/`**, junto a `pb_hooks/` y `pb_migrations/`.
2. Desde `backend/`:
   ```bash
   ./pocketbase serve            # Windows: pocketbase.exe serve
   ```
3. Servidor en `http://127.0.0.1:8090`. Si en el repo ya está `pb_data/` con los datos de prueba, arranca con datos. Si `pb_data/` no existe, el primer arranque aplica `pb_migrations/` (esquema + datos de prueba con fechas calculadas a partir de **hoy**) y lo crea.
4. **Para entregar `pb_data/` con datos:** arranque una vez, deténgalo con `Ctrl+C` (así SQLite vuelca el WAL a `data.db`) y haga commit de `backend/pb_data/`. El `.gitignore` excluye logs y bloqueos locales.
5. El panel de administración de PocketBase (`/_/`) pide crear un superusuario la primera vez; **la plataforma no lo necesita**, es solo para inspeccionar la base.

Para que el teléfono lo alcance: `./pocketbase serve --http=0.0.0.0:8090`.

### 2. Panel web

```bash
cd web
npm install
cp .env.example .env     # ajuste VITE_PB_URL si el servidor no está en 127.0.0.1:8090
npm run dev              # http://localhost:5173
```
Compilar para producción: `npm run build`.

### 3. App móvil (Flutter, Android)

```bash
cd mobile
./scripts/setup_android.sh      # genera android/ con com.agroacopio.productor, permiso INTERNET y http
flutter run --dart-define=PB_URL=http://10.0.2.2:8090     # emulador Android
```
- **Drift genera código.** Después de `flutter pub get` ejecute una vez `dart run build_runner build --delete-conflicting-outputs` (crea `lib/data/app_database.g.dart`, que debe incluirse en el repositorio). El script ya lo hace.
- La dirección del servidor también se puede cambiar **dentro de la app**: icono de engranaje (Ajustes) en la pantalla de inicio, con botón "Probar conexión". Se guarda en el teléfono.
- Emulador: `10.0.2.2` es el PC anfitrión. Teléfono real (misma red Wi-Fi): `--dart-define=PB_URL=http://IP_DEL_PC:8090`.
- Si el script no puede usarse (Windows sin Bash): ejecute a mano `flutter create --platforms=android --org com.agroacopio --project-name productor .` (conserve `lib/` y `pubspec.yaml`), agregue `<uses-permission android:name="android.permission.INTERNET"/>` y `android:usesCleartextTraffic="true"` en `android/app/src/main/AndroidManifest.xml`, y ejecute `flutter pub get`.

**Generar el APK release:**
```bash
flutter build apk --release --dart-define=PB_URL=http://IP_DEL_PC:8090
# resultado: build/app/outputs/flutter-apk/app-release.apk
```

## Diseño

Sistema de diseño **Field & Harvest** (`docs/DESIGN.md`): verde esmeralda `#006948`, menta, ámbar para avisos, tipografía Plus Jakarta Sans, tarjetas blancas de esquinas redondeadas con sombra suave y pills de estado. Se aplica en la app (`mobile/lib/core/theme.dart`, `mobile/lib/shared/widgets.dart`) y en el panel web (`web/tailwind.config.js`, `web/src/components/`).

Adaptaciones respecto a las maquetas, para respetar el enunciado (solo funciones pedidas, sin botones muertos): se omitieron "Ordenar", "Rastrear", "Ayuda", "Descargar PDF", el simulador de liquidación, las categorías de producto, el estado "En tránsito" y la cola de envíos sin conexión; los pasos de trazabilidad son las etapas reales del lote; el aviso offline dice "solo lectura" porque las acciones se deshabilitan. La fuente se descarga de Google Fonts la primera vez con internet (sin conexión la app usa la fuente del sistema).

## Datos de prueba

4 productos (vida útil 3, 5, 10 y 30 días), 6 productores, 3 puntos de venta, 12 lotes (todas las etapas y las 3 calidades), pagos y eventos. Códigos de productor de prueba: `PR-ANA001`, `PR-BRU002`, `PR-CAR003`, `PR-DIE004`, `PR-ELE005`, `PR-FAB006` (Fabio no tiene lotes).

- FIFO: dos lotes de **Tomate** aceptados con vencimientos distintos (`LT-A00001` vence antes que `LT-A00002`).
- Lote aceptado **vencido**: `LT-A00003` (Mango). Despachos parciales: `LT-A00001`, `LT-A00004`, `LT-A00005`, a tres puntos de venta.
- Ana: saldo cero. Bruno: saldo pendiente.

## Estructura de carpetas

```
docs/DESIGN.md      sistema de diseño
backend/
  pb_migrations/   esquema de colecciones + datos semilla
  pb_hooks/        main.pb.js (reglas del servidor) y lib.js (utilidades)
  pb_data/         base de datos con datos de prueba (se versiona; se crea al primer arranque)
  tests/reglas.mjs pruebas de las reglas contra el servidor en marcha
web/src/
  components/      layout, tablas/formularios/modales, badge de estado, timeline
  features/        dashboard, productores, productos, puntos, lotes, inventario, despachos, cuentas, historial
  hooks/ lib/      datos (TanStack Query), realtime, cálculos, validaciones, tipos TypeScript
mobile/lib/
  core/ models/ data/ shared/   configuración, modelos Dart, proveedores, caché Drift (data/app_database.dart, cache.dart), widgets
  features/        auth, home, lotes, cuenta, precios
```

## Reglas del servidor (resumen)

Todas viven en `backend/pb_hooks/` y valen también para llamadas directas a la API: máquina de estados estricta (`anunciado→recibido→en_control→aceptado|rechazado`, `anunciado→cancelado`), eventos escritos solo por el servidor, existencias, FIFO, pagos ≤ saldo, valores congelados, códigos generados e inmutables y no borrado. Las operaciones que dependen de saldos o existencias se ejecutan dentro de una sección crítica (candado en `pb_data/.locks`), por lo que dos peticiones simultáneas se procesan una tras otra y solo la que cabe se acepta.

## Decisiones donde el enunciado no especifica

- Las fechas son las del reloj **local del servidor**. Un lote está *vencido* cuando hoy es posterior a su fecha de vencimiento; *por vencer* cuando faltan 3 días o menos.
- Los lotes vencidos no bloquean el FIFO de los demás (ya no se pueden despachar).
- El precio por kilo congelado lo copia el servidor del precio vigente del producto al aceptar el lote.
- Cantidad estimada y fecha prevista no se editan después de crear el lote.
- "Registrar lote sin aviso" crea el lote (anunciado, llegada hoy) y lo pasa de inmediato a recibido con sus pesos.
- Desde el panel web no se cancela un lote (el botón no está en la lista de pantallas); se hace desde la app.
- Caché offline de la app: base de datos local **Drift** (SQLite) con una copia del último dato recibido; el código del productor se guarda en `shared_preferences`. El campo `actor` de `eventos` existe pero no se usa (no hay usuarios).

## Limitación de seguridad (no hay autenticación)

No existen usuarios, contraseñas ni roles. El servidor no distingue si una petición viene del panel o de la app: quien conozca la dirección del servidor y el código de otro productor puede ver sus datos, y una petición hecha a mano puede avanzar un lote como si fuera el personal. El código de productor es una comodidad y una barrera mínima, no seguridad. Para cerrarla haría falta **autenticación** (colección de usuarios de PocketBase con login en el panel y en la app) y **roles** (personal vs. productor) con reglas de API que limiten cada productor a sus propios lotes y pagos, y reserven las transiciones de etapa y los despachos al personal.

## Pruebas de las reglas del servidor

Con el servidor en marcha:
```bash
cd backend
node tests/reglas.mjs            # ~45 comprobaciones: estados, eventos, existencias, FIFO, pagos, congelados, códigos, no borrado
```
Incluye **peticiones simultáneas** (dos despachos y dos pagos a la vez: solo uno se acepta). Crea registros propios `TEST-…`; al terminar, borre `backend/pb_data/` y reinicie el servidor para volver a los datos de prueba limpios antes de hacer commit.

### Pruebas manuales (curl)

```bash
API=http://127.0.0.1:8090/api/collections
# Lote en anunciado: intentar saltarse etapas -> 400 "Cambio de etapa no permitido"
curl -X PATCH $API/lotes/records/ID_LOTE -H 'Content-Type: application/json' -d '{"estado":"aceptado","calidad":"A"}'
# Fijar un código -> el servidor lo ignora y genera el suyo
curl -X POST $API/productores/records -H 'Content-Type: application/json' -d '{"nombre":"Prueba","telefono":"53000000","codigo":"HACK"}'
# Escribir un evento -> 403
curl -X POST $API/eventos/records -H 'Content-Type: application/json' -d '{"lote":"ID_LOTE","estado_nuevo":"aceptado"}'
# Despachar lote que no vence primero (LT-A00002 antes que LT-A00001) -> 400 FIFO
# Pagar más que el saldo -> 400 "El pago supera el saldo pendiente"
# Borrar lote/pago/despacho -> 403
```

## Checklist de entrega

1. `backend/`: copiar el ejecutable de PocketBase, `./pocketbase serve`, correr `node tests/reglas.mjs`, detener, **borrar `pb_data/`**, volver a arrancar (semilla limpia con fechas de hoy), detener con `Ctrl+C`.
2. `web/`: `npm install && npm run build` (debe compilar sin errores).
3. `mobile/`: `./scripts/setup_android.sh` (o `flutter pub get` + `dart run build_runner build --delete-conflicting-outputs`), `flutter analyze`, probar en emulador y generar el APK release.
4. Anotar versiones de PocketBase y Flutter en este README.
5. Repositorio con `backend/` (incluida `pb_data/`), `web/`, `mobile/`, `docs/` y este README; **sin** `node_modules/`, `build/`, `.dart_tool/`, `.idea/` ni .zip/.rar.
6. Commits progresivos (abajo), `git push`.
7. Defensa: ver `docs/GUIA_DEFENSA.md`.

## Commits sugeridos

`chore: estructura y .gitignore` → `feat(backend): esquema y reglas` → `feat(web): layout, productores, productos y puntos` → `feat(web): lotes, inventario, despachos, cuentas e historial` → `feat(mobile): login, lotes, anuncio, cuenta y precios` → `chore: datos semilla en pb_data` → `docs: README`.
