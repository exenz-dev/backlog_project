# Backlog Project

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-PostgreSQL%20%2B%20Edge%20Functions-3ECF8E?logo=supabase&logoColor=white)
![Plataformas](https://img.shields.io/badge/Plataformas-Android%20%7C%20iOS-informational)
![Estado](https://img.shields.io/badge/Fase%201-Completada-brightgreen)

Aplicación móvil multiplataforma (**Android e iOS**, con una única base de código reutilizable para una futura versión web) diseñada para organizar videojuegos en listas, llevar el control de tu *backlog*, descubrir títulos en un catálogo multiplataforma y publicar reseñas con control obligatorio de spoilers.

---

## Tabla de contenidos

- [Funcionalidades principales](#funcionalidades-principales)
- [Alcance actual](#alcance-actual)
- [Lenguajes y stack tecnológico](#lenguajes-y-stack-tecnológico)
- [Arquitectura y estructura del proyecto](#arquitectura-y-estructura-del-proyecto)
- [Rendimiento y modo sin conexión](#rendimiento-y-modo-sin-conexión)
- [Seguridad y privacidad (RGPD)](#seguridad-y-privacidad-rgpd)
- [Ejecución en local y pruebas](#ejecución-en-local-y-pruebas)
- [Documentación adicional](#documentación-adicional)
- [Atribución](#atribución)

---

## Funcionalidades principales

### Cuenta y perfil
- Registro, inicio de sesión, cierre de sesión con confirmación, cambio y recuperación de contraseña.
- Identificador `@nombre` único sin distinguir mayúsculas de minúsculas, con comprobación de disponibilidad en directo y editable desde el perfil.
- Perfil personalizable con nombre visible libre, descripción opcional (hasta 250 caracteres), foto de perfil y banner con recortador/redimensionador integrado (rotación y zoom), vista previa en vivo y confirmación de descarte.
- Perfil público con estadísticas rápidas (listas públicas, juegos y reseñas), visor a pantalla completa de avatar, copia rápida del `@nombre` y acceso directo a las listas públicas y reseñas del usuario.
- Eliminación permanente de la cuenta y todos sus datos directamente desde la aplicación con verificación reforzada.

### Mi biblioteca y listas
- **4 listas fijas protegidas** creadas automáticamente al registrarse: *Backlog*, *Jugando*, *Terminados* y *Favoritos*.
- Creación, renombrado, borrado y reordenación (arrastrando) de listas personalizadas.
- Privacidad configurable por lista (privada por defecto; las públicas aparecen en el perfil respetando el orden elegido).
- **Exclusividad automática** garantizada en cliente y base de datos: un juego solo puede estar a la vez en una de *Backlog*, *Jugando* o *Terminados*, pero puede coexistir con *Favoritos* y listas personalizadas.
- Resumen superior de biblioteca, mosaico de portadas por lista, búsqueda local, ordenación (*Recién añadidos*, *A–Z*, *Z–A*, *Fecha de lanzamiento*), vista **lista / cuadrícula** persistida, avance rápido de estado en un toque y acción **Deshacer** al quitar juegos.

### Buscador y ficha de juego
- Búsqueda multiplataforma sin necesidad de cuenta, deduplicando títulos presentes en varias plataformas.
- Filtros combinables de plataforma (**PC**, **PlayStation**, **Xbox**, **Nintendo Switch**) y filtros configurables de contenido (**DLCs y expansiones**, **Mods** y **Fan games**).
- Historial local de búsquedas recientes, ordenación (*Relevancia*, *Más recientes*, *Más antiguos*, *A–Z*), paginación (*Cargar más*), insignias de pertenencia a biblioteca, añadido rápido desde resultados y botón *Volver arriba*.
- Ficha completa con portada ampliable con zoom y transición `Hero`, sinopsis plegable, plataformas, géneros, desarrolladora, fecha de lanzamiento, botón *Compartir ficha*, chips tocables de listas, acceso directo *Valorar ahora*, nota media y reseñas.

### Valoraciones, reseñas y moderación
- Puntuación de **1 a 5 estrellas en pasos de 0,5** con feedback háptico ligero, habilitada únicamente para juegos en *Terminados* (validado tanto en la app como en PostgreSQL).
- Texto opcional, una reseña editable/borrable por usuario y juego (conservada aunque el juego salga de *Terminados*) y confirmación de descarte de borradores.
- **Control obligatorio de spoilers:** cada reseña debe marcarse como *Contiene spoilers* o *Spoiler-free*; las reseñas con spoilers se muestran ocultas tras una cortina interactiva hasta que el lector decide revelarlas.
- Histograma compacto de distribución de estrellas (5★ a 1★), ordenación (*Más recientes*, *Mejor valoradas*, *Peor valoradas*) y filtros rápidos (*Solo spoiler-free*, *Con texto*).
- Denuncia de reseñas y perfiles (sin duplicados) y **bloqueo bilateral inmediato** de usuarios, con gestión de desbloqueo en *Ajustes*.

### Apariencia, accesibilidad y feedback
- **Temas claro, oscuro y automático del sistema**, con persistencia local y sincronización en el perfil, arquitectura extensible de registro de temas y soporte verificado para escalado de texto (hasta 180 %) y lectores de pantalla (`Semantics`).
- Textos desacoplados del código mediante localización (`ARB` / `AppLocalizations`), en español en esta primera versión.
- Formulario integrado en *Ajustes* para reportar errores o enviar sugerencias, mostrando de forma transparente los metadatos técnicos adjuntos (versión de la app, SO y modelo del dispositivo) y límite diario anti-spam.

---

## Alcance actual

La **Fase 1** (y sus bloques posteriores de pulido de experiencia de usuario y rendimiento) prioriza ofrecer un núcleo sólido, rápido y bien probado.

Quedan **fuera de alcance por ahora**: seguimiento entre usuarios, mensajería/chat, notificaciones push, sistema de recomendaciones automáticas, importación de bibliotecas externas (Steam/consolas), seguimiento de horas jugadas, donaciones y versión web desplegada.

---

## Lenguajes y stack tecnológico

| Capa | Lenguaje / Tecnología | Uso en el proyecto |
|---|---|---|
| **App móvil** | **Dart** · **Flutter** (`material_ui`) | Interfaz única para Android e iOS con temas claro/oscuro y localización `l10n`. |
| **Estado e inyección** | **Riverpod** (`flutter_riverpod`) | Gestión reactiva de estado, caché en memoria e inyección desacoplada por puertos. |
| **Navegación** | **go_router** | Navegación declarativa con 3 pestañas persistentes (*Mi biblioteca*, *Buscar*, *Perfil*) y rutas secundarias. |
| **Caché local y medios** | **Hive CE** · **SharedPreferences** · **cached_network_image** | Consulta sin conexión de listas, carga *cache-first*, persistencia de preferencias y caché de imágenes en disco. |
| **Backend y base de datos** | **Supabase** · **PostgreSQL / PLpgSQL** | Autenticación, almacenamiento de imágenes, reglas de negocio en triggers/RPCs y Row Level Security (RLS). |
| **Lógica de servidor** | **TypeScript** (Deno · Supabase Edge Functions) | Integración con el catálogo, exportación RGPD, borrado seguro de cuenta y envío de feedback. |
| **Servicios externos** | **IGDB** · **Resend** | Catálogo multiplataforma de videojuegos y entrega de correo transaccional de feedback (consumidos solo desde servidor). |
| **Envoltorios nativos** | **Kotlin** / **Swift** | Configuración mínima de arranque de plataforma Android e iOS generada por Flutter. |

---

## Arquitectura y estructura del proyecto

El cliente sigue una **arquitectura modular por funcionalidades** dividida en `data/`, `domain/` y `presentation/`. Ningún módulo de `lib/features/` importa detalles internos de otro: toda comunicación entre funcionalidades pasa por contratos/puertos en `lib/core/` conectados en un único punto de composición (`lib/core/composition/app_composition.dart`).

```text
backlog_project/
├── lib/
│   ├── main.dart                     # Arranque paralelo (SharedPreferences, Hive, Supabase)
│   ├── app.dart                      # Raíz de la app, tema y localización
│   ├── core/
│   │   ├── auth/                     # Contratos de sesión y acciones de cuenta
│   │   ├── composition/              # Conexión centralizada de puertos entre módulos
│   │   ├── config/                   # Lectura de variables de entorno, Hive y Supabase
│   │   ├── errors/                   # Jerarquía de fallos y mensajes localizados
│   │   ├── l10n/                     # Ficheros ARB y clases generadas de localización
│   │   ├── lists/                    # Puertos compartidos de listas
│   │   ├── moderation/               # Puertos de denuncias y bloqueos
│   │   ├── network/                  # Estado global de conectividad
│   │   ├── reviews/                  # Puertos compartidos de reseñas
│   │   ├── router/                   # Rutas, AppShell y repulsación de pestañas
│   │   ├── theme/                    # Registro extensible de temas y tokens de espaciado
│   │   ├── validation/               # Validadores reutilizables
│   │   └── widgets/                  # Imágenes cacheadas, estados vacíos/error y banners
│   └── features/
│       ├── auth/                     # Registro, login, recuperación y cambio de contraseña
│       ├── catalog/                  # Buscador, filtros, historial y ficha de juego
│       ├── feedback/                 # Envío de bugs y sugerencias con metadatos técnicos
│       ├── lists/                    # Mi biblioteca, detalle de listas y caché offline
│       ├── moderation/               # Denuncias y gestión de usuarios bloqueados
│       ├── profile/                  # Perfil propio/público, edición y recortador de imágenes
│       ├── reviews/                  # Valoraciones, editor con spoilers e histograma
│       └── settings/                 # Tema, cuenta, exportación RGPD y privacidad
├── supabase/
│   ├── migrations/                   # Esquema PostgreSQL, triggers, RPCs y políticas RLS
│   └── functions/                    # Edge Functions en TypeScript (Deno)
│       ├── igdb-search/              # Búsqueda en IGDB con control de tasa y caché
│       ├── igdb-game/                # Detalle de juego con caché y fallback
│       ├── export-my-data/           # Exportación completa de datos del usuario (RGPD)
│       ├── delete-account/           # Borrado verificado de cuenta, datos y archivos
│       └── send-feedback/            # Registro y envío de feedback con límite diario
├── test/                             # Pruebas unitarias y de widgets (60 tests)
└── docs/                             # Especificación, arquitectura, plan y progreso
```

---

## Rendimiento y modo sin conexión

- **Arranque rápido:** inicialización en paralelo de preferencias, caché local y cliente de backend.
- **Carga *cache-first* (*stale-while-revalidate*):** *Mi biblioteca* y *Perfil* muestran los datos locales al instante al abrir la app y revalidan en segundo plano contra el servidor.
- **Consulta sin conexión:** las listas propias y sus juegos se consultan sin internet mediante **Hive CE**, mostrando la fecha de la última copia y bloqueando escrituras mientras no haya red, junto con un indicador global sutil de conectividad.
- **Actualizaciones optimistas:** acciones frecuentes (mover de lista, cambiar visibilidad, reordenar, añadir/quitar) se reflejan al instante con reversión automática si ocurre un error de red.
- **Imágenes y scroll fluido:** caché persistente en disco (`cached_network_image`) con decodificación redimensionada según `devicePixelRatio`, `RepaintBoundary` en tarjetas complejas, caché en memoria LRU+TTL para búsquedas/fichas repetidas e índice `O(1)` de pertenencia a listas.

---

## Seguridad y privacidad (RGPD)

- **Sin secretos en el cliente ni en el repositorio:** las credenciales de servicios externos y las claves privilegiadas residen exclusivamente en el servidor; las variables locales de desarrollo se cargan mediante `--dart-define-from-file` desde un fichero excluido por `.gitignore`.
- **Reglas garantizadas en base de datos:** unicidad de `@nombre` sin distinguir mayúsculas, protección de listas fijas, exclusividad entre *Backlog* / *Jugando* / *Terminados*, requisito de juego en *Terminados* para crear reseñas y aislamiento bilateral entre usuarios bloqueados mediante **Row Level Security (RLS)** en todas las tablas.
- **Derechos RGPD integrados:** consentimiento explícito en el registro, pantalla de *Privacidad y normas de uso*, exportación completa en JSON (`Ajustes → Exportar mis datos`) y borrado total de cuenta y archivos desde la app.

---

## Ejecución en local y pruebas

### Requisitos previos
- **Flutter SDK** estable instalado y verificado (`flutter doctor`).
- Dispositivo físico o emulador Android (o macOS + Xcode para compilación iOS).
- Un proyecto de **Supabase** propio con las migraciones de `supabase/migrations/` aplicadas y las Edge Functions de `supabase/functions/` desplegadas con sus secretos configurados en el servidor.

### Configuración y arranque
1. Instala las dependencias:
   ```bash
   flutter pub get
   ```
2. Crea tu fichero local de variables a partir de la plantilla [`env.example.json`](env.example.json) (el fichero `.env.json` está ignorado por Git):
   ```bash
   cp env.example.json .env.json
   ```
   Completa `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY` con los valores públicos de tu propio proyecto.
3. Ejecuta la aplicación:
   ```bash
   # Desarrollo
   flutter run --dart-define-from-file=.env.json

   # Rendimiento real (recomendado para probar fluidez en dispositivo físico)
   flutter run --release --dart-define-from-file=.env.json
   ```
   > Si arrancas `flutter run` sin `.env.json`, la app se abre mostrando un aviso claro de que falta configurar Supabase.

### Análisis estático y pruebas
```bash
flutter analyze
flutter test
```

---

## Documentación adicional

- [Especificación funcional y no funcional (Fase 1)](docs/especificacion.md)
- [Arquitectura técnica](docs/arquitectura.md)
- [Plan de desarrollo de la Fase 1](docs/plan-fase-1.md)
- [Registro de progreso y auditoría de requisitos](docs/progreso.md)

---

## Atribución

Los datos y portadas del catálogo de videojuegos provienen de **[IGDB.com](https://www.igdb.com/)**.
