# Progreso

Antigravity actualiza este fichero al cerrar cada hito y lo sube a GitHub. Al acabar la fase 1 se usa para revisar la especificación.

## Estado de los hitos
| Hito | Estado | Fecha | Rama / commit | Cómo se ha probado |
|---|---|---|---|---|
| 0 Repositorio | Completado | 2026-12-09 | `main` (commit inicial) | Verificados `git status` limpio, `.gitignore` conservado, remoto `origin` apuntando a GitHub y push inicial en `main` |
| 1 Base | Pendiente | | | |
| 2 Cuenta y perfil | Pendiente | | | |
| 3 Buscador y ficha | Pendiente | | | |
| 4 Listas | Pendiente | | | |
| 5 Reseñas y moderación | Pendiente | | | |
| 6 Feedback | Pendiente | | | |
| 7 Pulido | Pendiente | | | |

## Decisiones tomadas durante el desarrollo
- **Identificador de la app (Hito 1):** paquete Dart `backlog_project` y organización `dev.exenz` (`--org dev.exenz`).
- **Variables de entorno de Supabase (Hito 1):** se pasarán mediante `--dart-define-from-file=.env.json` con plantilla `env.example.json` (sin punto inicial para no quedar ignorada por `.gitignore`). Si la app arranca sin variables configuradas, mostrará un aviso claro.
- **Tema por defecto (RF-21):** la app arranca usando el tema del sistema del usuario hasta que el usuario elija un tema concreto (claro u oscuro) y guarde su elección.

## Cambios respecto a la especificación

## Requisitos sin cumplir

## Bugs conocidos

## Dudas e ideas para la siguiente fase
