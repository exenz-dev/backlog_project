# Progreso

Antigravity actualiza este fichero al cerrar cada hito y lo sube a GitHub. Al acabar la fase 1 se usa para revisar la especificación.

## Estado de los hitos
| Hito | Estado | Fecha | Rama / commit | Cómo se ha probado |
|---|---|---|---|---|
| 0 Repositorio | Completado | 2026-12-09 | `main` (commit inicial) | Verificados `git status` limpio, `.gitignore` conservado, remoto `origin` apuntando a GitHub y push inicial en `main` |
| 1 Base | Completado | 2026-12-09 | `hito-1-base` (`cf69c69`) | `flutter analyze` sin avisos y `flutter test` (15/15 en verde): navegación por 3 pestañas + Ajustes, persistencia del tema tras reinicio (`RF-21`), extensibilidad de temas (`RNF-02`), estados comunes en español y aviso de configuración de Supabase |
| 2 Cuenta y perfil | Completado | 2026-12-09 | `hito-2-cuenta` | `flutter analyze` (0 avisos), `flutter test` (26/26 en verde), `get_advisors` de Supabase (0 avisos de esquema/RLS) y pruebas E2E reales en remoto (registro, unicidad case-insensitive de `@nombre`, límite de 250 caracteres en `bio`, rechazo de frase/contraseña erróneas en `delete-account` y borrado completo) |
| 3 Buscador y ficha | Completado | 2026-12-09 | `hito-3-catalogo` | `flutter analyze` (0 avisos), `flutter test` (37/37 en verde), `get_advisors` (0 avisos de esquema/RLS) y pruebas E2E reales contra IGDB sin sesión (relevancia mejorada con *Elden Ring* primero, filtros configurables de DLCs/Mods/Fan games verificados contra IGDB, paginación `offset`/`hasMore`, 4 grupos de plataformas desde `/v4/platforms`, caché en `public.games` < 2 s, sin duplicados) + pruebas de widget de las mejoras de calidad de vida de cuenta/perfil |
| 4 Listas | Completado | 2026-12-09 | `hito-4-listas` | `flutter analyze` (0 avisos), `flutter test` (41/41 en verde: caché Hive CE offline, CRUD de listas, protección de listas fijas, rechazo de duplicados, exclusividad `RF-10` con movimiento automático, añadir desde ficha con/sin sesión, consulta sin conexión y bloqueo de escritura sin red, listas públicas en Perfil), `get_advisors` (0 avisos de esquema/RLS) y prueba transaccional real en Supabase remoto (creación automática de 4 listas fijas privadas, bloqueo de borrado de fijas con cascada limpia en `RF-06`, bloqueo de doble exclusiva en BD y aislamiento RLS de listas privadas ajenas) |
| 5 Reseñas y moderación | Pendiente | | | |
| 6 Feedback | Pendiente | | | |
| 7 Pulido | Pendiente | | | |

## Decisiones tomadas durante el desarrollo
- **Identificador de la app (Hito 1):** paquete Dart `backlog_project` y organización `dev.exenz` (`--org dev.exenz`).
- **Variables de entorno de Supabase (Hito 1):** se pasarán mediante `--dart-define-from-file=.env.json` con plantilla `env.example.json` (sin punto inicial para no quedar ignorada por `.gitignore`). Si la app arranca sin variables configuradas, mostrará un aviso claro.
- **Tema por defecto (RF-21):** la app arranca usando el tema del sistema del usuario hasta que el usuario elija un tema concreto (claro u oscuro) y guarde su elección.
- **Clave pública de Supabase (Hito 1):** `supabase_flutter 2.18.4` deprecó el parámetro `anonKey` en favor de `publishableKey`; `env.example.json` usa `SUPABASE_PUBLISHABLE_KEY` y `AppEnv` acepta también `SUPABASE_ANON_KEY` por compatibilidad.
- **Persistencia local del tema (Hito 1):** almacenada con `shared_preferences` detrás de la interfaz `ThemePreferenceRepository` para poder sincronizarla con `profiles.theme` en el Hito 2 sin acoplar la UI.
- **Importación de Material (Flutter 3.50.2):** se usa `package:material_ui/material_ui.dart` en toda la base de código para mantener `flutter analyze` sin avisos de deprecación.
- **Edición y unicidad de `@nombre` (Hito 2, RF-02):** el `@nombre` se elige en el registro y también puede editarse desde *Editar perfil*. La unicidad case-insensitive se garantiza en Postgres mediante una columna generada `username_lower` con restricción `UNIQUE` (evitando además falsos positivos de `ILIKE` con el carácter `_`).
- **Aislamiento modular de sesión y cuenta (Hito 2, RNF-01):** los contratos compartidos (`authSessionProvider`, `AccountActionsPort`, `RemoteThemeSyncPort`, `currentUsernameProvider`) viven en `lib/core/auth/auth_session.dart` y se enlazan en `lib/core/composition/app_composition.dart`, evitando importaciones cruzadas entre módulos de `lib/features/`.
- **Confirmación de borrado de cuenta (Hito 2, RF-06):** el diálogo de *Eliminar cuenta* exige `@nombre`, contraseña (verificada en servidor dentro de `delete-account`) y escribir `"ELIMINAR MI CUENTA"` antes de eliminar la cuenta, `profiles`, `avatars` y `banners`.
- **Recortador/redimensionador de imágenes en puro Flutter (Hito 2, RF-04):** implementado en `ImageCropScreen` con `InteractiveViewer` + `dart:ui` (gestos táctiles + controles accesibles de zoom), evitando dependencias nativas que rompan compilación multiplataforma (`RNF-03`).
- **Filtros de plataforma en el buscador (Hito 3, RF-17):** 4 chips principales combinables (**PC**, **PlayStation**, **Xbox**, **Nintendo Switch**). Los IDs de plataforma de IGDB se consultan dinámicamente desde `/v4/platforms` y se cachean en `private.igdb_platform_groups` (sin IDs escritos de memoria).
- **Respeto del límite de IGDB y caché (Hito 3, RNF-04):** el token OAuth de Twitch, los grupos de plataforma y un control de ritmo (`>= 260 ms` entre llamadas, <= 4 req/s) viven en el esquema `private` accesibles solo por `service_role` vía RPCs internas; los juegos consultados se cachean en `public.games` (TTL 24 h para ficha) con fallback a caché si IGDB cae.
- **Caché local offline de listas (Hito 4, RNF-05):** implementada con `hive_ce` + `hive_ce_flutter` (puro Dart, sin `build_runner`, compatible con Android, iOS y futura web) detrás de `LocalListsCacheRepository` (`HiveListsCacheRepository`), con limpieza automática al cerrar sesión o eliminar cuenta.
- **Exclusividad y orden de listas en Postgres (Hito 4, RF-05, RF-07, RF-10):** el trigger `private.enforce_exclusive_game_lists` impide en base de datos que un juego esté en dos listas exclusivas a la vez incluso por API directa, y las RPCs atómicas `public.set_game_exclusive_list` (con movimiento automático y aviso breve en la UI) y `public.reorder_my_lists` garantizan operaciones consistentes. Las listas se reordenan arrastrando en *Mi biblioteca* y ese orden se respeta en *Perfil* para las públicas.
- **Puertos desacoplados de listas (Hito 4, RNF-01, RNF-02):** `catalog` (`GameDetailScreen`, `RF-20`) y `profile` (`ProfileScreen`, `RF-05`) consumen los contratos de `lib/core/lists/lists_ports.dart` enlazados en `app_composition.dart`, manteniendo cero importaciones cruzadas entre módulos de `lib/features/`.

## Cambios respecto a la especificación
- **Edición de `@nombre` (RF-02 / CU-06):** además de elegirse al registrarse, se permite modificar el `@nombre` desde *Editar perfil* siempre que sea único sin distinguir mayúsculas/minúsculas.
- **Redimensionado/recorte de foto de perfil (RF-04):** al establecer la foto de perfil (y el banner) se abre un editor para encuadrar y redimensionar la imagen antes de subirla.
- **Descripción en el perfil (RF-03 / CU-06):** añadido campo opcional `bio` (máximo 250 caracteres, validado en cliente y en Postgres) visible bajo el `@nombre` con espaciado diferenciado.
- **Banner de perfil (RF-04 / CU-06):** añadido campo `banner_url` y bucket `banners` en Storage (JPG/PNG/WebP hasta 5 MB) mostrado como fondo de la tarjeta del perfil con velo de contraste adaptado al tema.
- **Confirmación reforzada de borrado de cuenta (RF-06):** se exige introducir `@nombre`, contraseña actual (validada en servidor) y la frase `"ELIMINAR MI CUENTA"`.
- **Avatar en la barra de navegación:** la pestaña *Perfil* del menú inferior muestra la foto de perfil del usuario cuando tiene una establecida, o el icono por defecto en caso contrario.
- **Mejoras de calidad de vida del buscador (Hito 3, RF-17 / CU-02):** historial local de últimas 10 búsquedas al enfocar la barra (con borrado individual y total), ocultación del teclado al hacer scroll (`onDrag`), botón rápido *Quitar filtros*, paginación (*Cargar más*), ordenación (*Relevancia*, *Más recientes*, *Más antiguos*, *A–Z*), contador de resultados, esqueletos de carga animados y botón *Filtros* (hoja inferior persistida entre sesiones) para decidir si incluir **DLCs y expansiones** (activado por defecto), **Mods** (desactivado por defecto) y **Fan games** (desactivado por defecto, filtrando etiquetas de comunidad y *forks* de IGDB).
- **Mejoras de calidad de vida de cuenta y perfil (retrospectiva Hito 2, RF-01 a RF-06):** comprobación en vivo (con *debounce*) de disponibilidad de `@nombre` en *Registro* y *Editar perfil*; vista previa en directo en `ProfileHeaderCard` al editar nombre, `@nombre`, descripción, foto de perfil y banner; cambios y eliminaciones de foto/banner diferidos hasta pulsar *Guardar cambios* (descartables al volver atrás sin guardar); aviso de confirmación al salir de *Editar perfil* con cambios sin guardar (`PopScope`); cambio de contraseña desde *Ajustes → Cuenta* (verificando la contraseña actual) e indicador visual de fortaleza de contraseña; botón de rotación de 90° y doble toque de zoom (`1.0x` ↔ `2.0x`) en `ImageCropScreen`; muestra de la cuenta activa (`@nombre` y correo) en *Ajustes → Cuenta*; y copia rápida del `@nombre` al portapapeles con un toque en la tarjeta del perfil.

## Requisitos sin cumplir

## Bugs conocidos

## Dudas e ideas para la siguiente fase
