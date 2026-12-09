# Progreso

Antigravity actualiza este fichero al cerrar cada hito y lo sube a GitHub. Al acabar la fase 1 se usa para revisar la especificación.

## Estado de los hitos
| Hito | Estado | Fecha | Rama / commit | Cómo se ha probado |
|---|---|---|---|---|
| 0 Repositorio | Completado | 2026-12-09 | `main` (commit inicial) | Verificados `git status` limpio, `.gitignore` conservado, remoto `origin` apuntando a GitHub y push inicial en `main` |
| 1 Base | Completado | 2026-12-09 | `hito-1-base` (`cf69c69`) | `flutter analyze` sin avisos y `flutter test` (15/15 en verde): navegación por 3 pestañas + Ajustes, persistencia del tema tras reinicio (`RF-21`), extensibilidad de temas (`RNF-02`), estados comunes en español y aviso de configuración de Supabase |
| 2 Cuenta y perfil | Completado | 2026-12-09 | `hito-2-cuenta` | `flutter analyze` (0 avisos), `flutter test` (23/23 en verde), `get_advisors` de Supabase (0 avisos de seguridad y rendimiento) y prueba E2E real sobre Supabase remoto (registro, bloqueo case-insensitive de `@nombre`, edición y borrado completo con `delete-account`) |
| 3 Buscador y ficha | Pendiente | | | |
| 4 Listas | Pendiente | | | |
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
- **Confirmación de borrado de cuenta (Hito 2, RF-06):** para evitar borrados accidentales, el diálogo de *Eliminar cuenta* exige escribir el `@nombre` actual antes de habilitar el botón destructivo e invocar la Edge Function `delete-account`.

## Cambios respecto a la especificación

## Requisitos sin cumplir

## Bugs conocidos

## Dudas e ideas para la siguiente fase
