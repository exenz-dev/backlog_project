# Backlog Project

App móvil (Android e iOS) para organizar videojuegos en listas y reseñarlos.
Flutter en el cliente, Supabase en el servidor, IGDB como catálogo, Resend para el feedback.

## Antes de hacer nada
Lee, en este orden:
1. `docs/especificacion.md` (qué hay que construir; manda sobre todo lo demás)
2. `docs/arquitectura.md` (cómo construirlo)
3. `docs/plan-fase-1.md` (en qué orden)
4. `docs/progreso.md` (qué está hecho)

## Forma de trabajar
- Responde en español de España.
- Trabaja hito a hito. Antes de cada hito presenta un plan y espera aprobación.
- Al terminar un hito, para, explica cómo probarlo, actualiza `docs/progreso.md` y sube el progreso a GitHub (ver "Git y GitHub").
- No añadas funcionalidades que no estén en la especificación.
- Si algo es ambiguo o contradice la especificación, pregunta. No lo decidas por tu cuenta.
- No modifiques `docs/especificacion.md`. Anota las propuestas de cambio en `docs/progreso.md`.

## Código
- Arquitectura modular por funcionalidades (ver `docs/arquitectura.md`). Un módulo no importa los detalles internos de otro.
- Identificadores en inglés; textos de la interfaz en español, en ficheros de localización.
- Colores, tipografías y espaciados salen del tema. Nada fijo en los widgets.
- Cada pantalla contempla carga, vacío, error y sin conexión.
- `flutter analyze` sin avisos y `flutter test` en verde antes de dar un hito por terminado.
- Commits pequeños que citen el requisito, por ejemplo `feat(lists): crear lista (RF-08)`.

## Seguridad
- Ningún secreto en la app ni en el repositorio: claves de IGDB y Resend, `service_role` y correo del creador van solo como secretos de Supabase.
- Todas las tablas con Row Level Security activado y políticas probadas.
- Los cambios de base de datos van en migraciones dentro de `supabase/migrations/`.
- Pregunta antes de borrar datos o ejecutar migraciones sobre el proyecto remoto.

## Git y GitHub
- El repositorio remoto es `origin`: https://github.com/exenz-dev/backlog_project.git. Si `origin` no está configurado, configúralo con esa URL. Si apunta a otra distinta, pregunta antes de cambiarlo.
- Rama principal: `main`. Cada hito se desarrolla en su propia rama: `hito-1-base`, `hito-2-cuenta`, etc.
- Haz commits pequeños mientras trabajas (formato en "Código").
- Al terminar un hito:
  1. Pasa `flutter analyze` y `flutter test`.
  2. Actualiza `docs/progreso.md` (estado, fecha, cómo se ha probado, decisiones y bugs).
  3. Comprueba con `git status` que no hay secretos ni archivos de `.gitignore` en el commit.
  4. Haz commit y `git push -u origin <rama-del-hito>`.
  5. Dile al usuario qué rama has subido y cómo revisarla.
- No hagas merge a `main` sin que el usuario lo apruebe. Si hay `gh` instalado, puedes abrir un pull request y enlazarlo en `docs/progreso.md`.
- Nunca uses `--force`, no reescribas la historia ya subida ni borres ramas remotas.
- No cambies la configuración global de Git. Usa la identidad y las credenciales que ya tenga el usuario.
- Si el push pide autenticación, pídele al usuario que la resuelva él. No le pidas ni guardes tokens, contraseñas o claves SSH.
- Si `docs/especificacion.md` cambia, será porque el usuario lo ha actualizado en su conversación con Claude. Vuelve a leerlo antes de cada hito.

## Fuera de alcance
Seguir usuarios, chat, notificaciones, recomendaciones, importar bibliotecas, tiempo de juego, donaciones y versión web.
