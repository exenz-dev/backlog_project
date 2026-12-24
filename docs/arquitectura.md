# Arquitectura

## Cliente (Flutter)
- **Lenguaje y UI:** Dart / Flutter (`material_ui`), temas claro/oscuro/sistema y localización `l10n` (`lib/core/l10n/app_es.arb`).
- **Estado e inyección de dependencias:** Riverpod (`flutter_riverpod`).
- **Navegación:** `go_router` con 3 ramas persistentes (*Mi biblioteca*, *Buscar*, *Perfil*) y coordinador de repulsación de pestañas (`tabReselectProvider`).
- **Servidor:** `supabase_flutter`.
- **Caché local y rendimiento (RNF-04, RNF-05, RNF-11):**
  - Listas offline y carga *cache-first*: `hive_ce` + `hive_ce_flutter` (puro Dart, multiplataforma).
  - Preferencias, tema, historial/filtros de búsqueda y caché de perfil: `shared_preferences`.
  - Imágenes en disco con decodificación redimensionada por densidad de pantalla: `cached_network_image` detrás de `AppNetworkImage`.
  - Caché en memoria LRU + TTL en el repositorio de catálogo para búsquedas y fichas repetidas.

```text
lib/
  main.dart        arranque paralelo (SharedPreferences, Hive, Supabase)
  app.dart         configuración global de MaterialApp, tema y localización
  core/            tema, router, puertos entre módulos, composición, conectividad, errores, l10n, widgets comunes
  features/
    auth/  profile/  catalog/  lists/  reviews/  moderation/  feedback/  settings/
      data/          repositorios, caché local y acceso a Supabase
      domain/        entidades e interfaces
      presentation/  pantallas, widgets y controladores de estado
supabase/
  migrations/      esquema PostgreSQL, triggers, RPCs y políticas RLS
  functions/       Edge Functions en TypeScript (Deno)
```

### Principios de diseño del cliente
- **Aislamiento modular (RNF-01):** ningún módulo dentro de `lib/features/` importa archivos de otro módulo. La comunicación entre funcionalidades se realiza únicamente mediante contratos en `lib/core/` conectados en `lib/core/composition/app_composition.dart`.
- **Extensibilidad (RNF-02):** los temas se registran en un único punto (`AppThemeRegistry`) para poder añadir más sin modificar pantallas; las fuentes de datos y cachés se ocultan tras interfaces de dominio.
- **Multiplataforma (RNF-03):** recortador de imágenes (`ImageCropScreen` en `dart:ui`), caché local (`hive_ce`) y abstracciones de plataforma pensados para Android, iOS y reutilización en web.

## Servidor (Supabase)

### Tablas principales (`public`)
| Tabla | Campos principales |
|---|---|
| `profiles` | `id` (= `auth.users`), `username`, `username_lower` (generada única), `display_name`, `bio`, `avatar_url`, `banner_url`, `theme`, `privacy_consent_at`, `created_at`, `updated_at` |
| `lists` | `id`, `owner_id`, `name`, `kind` (`backlog`, `playing`, `finished`, `favorites`, `custom`), `is_public`, `position` |
| `list_entries` | `list_id`, `game_id`, `added_at`, `position` |
| `games` | `igdb_id`, `title`, `cover_url`, `summary`, `platforms`, `genres`, `developer`, `release_date`, `cached_at` |
| `reviews` | `id`, `user_id`, `game_id`, `rating`, `body`, `has_spoilers`, `created_at`, `updated_at` |
| `reports` | `id`, `reporter_id`, `review_id` o `profile_id`, `reason`, `status`, `created_at` |
| `blocks` | `blocker_id`, `blocked_id`, `blocked_username`, `blocked_display_name`, `created_at` |
| `feedback` | `id`, `user_id`, `type` (`bug`, `suggestion`), `description`, `app_version`, `os`, `device`, `status`, `created_at` |

### Almacenamiento (Supabase Storage)
- Buckets dedicados para imágenes de usuario (`avatars` y `banners`), restringidos a imágenes válidas (JPG, PNG o WebP hasta 5 MB) con políticas de escritura solo para su propietario.

### Reglas garantizadas por PostgreSQL
- `username` único sin distinguir mayúsculas (`username_lower UNIQUE`).
- Las 4 listas fijas se crean automáticamente al registrarse y no se pueden borrar (RF-07).
- Exclusividad *Backlog* / *Jugando* / *Terminados* garantizada por trigger y RPC atómica `set_game_exclusive_list` (RF-10).
- Reordenación atómica de listas mediante RPC `reorder_my_lists` (RF-05).
- Solo se permite insertar una reseña si el juego está en *Terminados* (RF-11); editarla o borrarla sigue permitido aunque salga después.
- `rating` entre 1 y 5 en pasos de 0,5, con unicidad `(user_id, game_id)` (RF-11, RF-15).
- Denuncias únicas por autor y objetivo (`reports`) sin duplicados (RF-16).

### Row Level Security (RLS)
Todas las tablas tienen RLS activado:
- **Listas y entradas:** las lee su propietario, o cualquiera si son públicas (respetando bloqueos). Solo escribe su propietario.
- **Reseñas:** lectura pública (respetando bloqueos). Solo escribe su autor.
- **Bloqueos:** ocultación bilateral en perfiles, listas, entradas y reseñas; cada usuario solo gestiona sus propios bloqueos.
- **Catálogo (`games`):** lectura pública; escritura reservada al servidor.
- **Denuncias (`reports`) y `feedback`:** solo inserción por el usuario autenticado; revisión exclusiva desde el servidor.
- **Estado interno del servidor (`private`):** tablas auxiliares de caché de catálogo y control de ritmo inaccesibles desde el cliente.

### Edge Functions (`supabase/functions/`)
| Función | Responsabilidad |
|---|---|
| `igdb-search` | Consulta el catálogo de IGDB con filtros de plataforma/contenido, paginación, control de tasa (≤ 4 req/s) y caché con fallback en `games`. |
| `igdb-game` | Obtiene y cachea la ficha detallada de un juego por `igdb_id` (TTL 24 h) con fallback si el servicio externo falla. |
| `send-feedback` | Valida el límite diario (máximo 5 envíos cada 24 h por usuario), guarda el registro en `feedback` y entrega el correo al responsable mediante Resend. |
| `export-my-data` | Genera una exportación completa en JSON de los datos del usuario autenticado (perfil, listas, juegos, reseñas, bloqueos y feedback) para cumplimiento RGPD. |
| `delete-account` | Verifica la identidad/contraseña del usuario y elimina de forma permanente la cuenta, sus registros en BD y sus archivos en Storage. |

> Todas las credenciales de terceros y la dirección de destino de feedback se configuran exclusivamente como secretos en el servidor y nunca se incluyen en la app ni en el repositorio.

### Integraciones externas
- **IGDB:** la app muestra atribución a `IGDB.com`. Los identificadores de plataforma se resuelven dinámicamente desde el endpoint de plataformas de IGDB y se cachean en servidor.
- **Resend / correo transaccional:** las entregas de feedback salen desde Edge Functions usando credenciales de servidor; antes de la publicación en tiendas se configurará dominio propio verificado y SMTP personalizado para correos de autenticación.

## Restricciones y límites de datos
- `@nombre`: de 3 a 20 caracteres (letras, números y guion bajo).
- Contraseña: mínimo 8 caracteres.
- Descripción de perfil (`bio`): máximo 250 caracteres.
- Reseña: máximo 5000 caracteres. Feedback: máximo 2000 caracteres.
- Foto de perfil y banner: JPG, PNG o WebP de hasta 5 MB (banner recortado a `960×720` en proporción `4:3`).
- Nota media: media de todas las reseñas visibles del juego, con un decimal.
