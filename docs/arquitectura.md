# Arquitectura

## Cliente (Flutter, última versión estable)
- Estado e inyección de dependencias: Riverpod.
- Navegación: go_router.
- Servidor: supabase_flutter.
- Caché local de las listas propias (RNF-05): propón la librería en el hito 4.

```
lib/
  core/        tema, router, errores, localización, widgets comunes
  features/
    auth/  profile/  catalog/  lists/  reviews/  moderation/  feedback/  settings/
      data/          repositorios y acceso a Supabase
      domain/        entidades e interfaces
      presentation/  pantallas, widgets y estado
supabase/
  migrations/
  functions/
```

Los temas se registran en un único punto, para poder añadir más sin tocar las pantallas.

## Servidor (Supabase)

### Tablas
| Tabla | Campos principales |
|---|---|
| profiles | id (= auth.users), username, display_name, avatar_url, theme |
| lists | id, owner_id, name, kind (backlog, playing, finished, favorites, custom), is_public, position |
| list_entries | list_id, game_id, added_at, position |
| games | igdb_id, title, cover_url, summary, platforms, genres, developer, release_date, cached_at |
| reviews | id, user_id, game_id, rating, body, has_spoilers, created_at, updated_at |
| reports | id, reporter_id, review_id o profile_id, reason, status, created_at |
| blocks | blocker_id, blocked_id |
| feedback | id, user_id, type (bug, suggestion), description, app_version, os, device, status, created_at |

Reglas que debe garantizar la base de datos, no solo la app:
- `username` único sin distinguir mayúsculas.
- Las cuatro listas fijas se crean al registrarse y no se pueden borrar (RF-07).
- Exclusividad Backlog / Jugando / Terminados (RF-10).
- Solo se crea una reseña si el juego está en Terminados (RF-11). Editarla sigue permitido después.
- `rating` entre 1 y 5 en pasos de 0,5. Única por (user_id, game_id).

### Row Level Security
- Listas y entradas: las lee el dueño, o cualquiera si son públicas. Solo escribe el dueño.
- Reseñas: las lee cualquiera. Solo escribe su autor.
- Bloqueos: entre dos usuarios bloqueados no se ven perfiles, listas ni reseñas.
- games: lectura para todos; escritura solo desde funciones.
- reports y feedback: el usuario solo inserta. Se revisan desde el panel de Supabase.

### Edge Functions
| Función | Qué hace | Secretos |
|---|---|---|
| igdb-search, igdb-game | Consultan IGDB y cachean en `games`. Respetan 4 peticiones por segundo | IGDB_CLIENT_ID, IGDB_CLIENT_SECRET |
| send-feedback | Guarda el feedback y lo envía por correo con Resend. Máximo 5 al día por usuario | RESEND_API_KEY, FEEDBACK_EMAIL |
| delete-account | Borra la cuenta, sus datos y su foto | (los propios de Supabase) |

IGDB: la app muestra la atribución a IGDB.com. Obtén los identificadores de plataforma desde su endpoint de plataformas, no los escribas de memoria.

Resend sin dominio propio: remitente `onboarding@resend.dev`, y el destinatario debe ser el correo de la cuenta de Resend.

Autenticación: en desarrollo, confirmación de correo desactivada. El SMTP propio se configura antes de publicar.

## Detalles propuestos (se pueden cambiar)
- @nombre: de 3 a 20 caracteres (letras, números y guion bajo).
- Contraseña: mínimo 8 caracteres.
- Reseña: máximo 5000 caracteres. Feedback: máximo 2000.
- Foto: JPG, PNG o WebP de hasta 5 MB.
- Nota media: media de todas las reseñas del juego, con un decimal.
