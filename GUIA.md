# Guía de arranque

## 1. Instalar
- Flutter (comprueba con `flutter doctor`), Git, Supabase CLI y Antigravity.
- Android Studio para el emulador. Para compilar en iOS hace falta un Mac con Xcode; sin Mac, desarrolla en Android.
- Opcional: GitHub CLI (`gh`), que permite abrir pull requests desde Antigravity.

## 2. Crear cuentas y repositorio
- **GitHub:** crea un repositorio vacío, sin README ni .gitignore (si se crean, el primer push da conflictos). Te recomiendo que sea privado. Copia su URL.
- **Git:** comprueba que tienes tu identidad configurada (`git config user.name` y `git config user.email`) y que puedes hacer push desde tu equipo, con el gestor de credenciales o con SSH.
- **Supabase:** crea un proyecto (región europea). Apunta la URL y la clave pública.
- **IGDB:** cuenta de Twitch con verificación en dos pasos, registra una aplicación en dev.twitch.tv (tipo Confidential) y apunta el Client ID y el Client Secret.
- **Resend:** regístrate con el mismo correo en el que quieres recibir el feedback y crea una API key.

## 3. Secretos
Nunca los pegues en el chat de Antigravity ni los subas a Git (el `.gitignore` ya excluye los archivos habituales). Cuando exista la carpeta `supabase/` (hitos 3 y 6), ejecuta tú en la terminal:

```
supabase login
supabase link --project-ref TU_REFERENCIA
supabase secrets set IGDB_CLIENT_ID=... IGDB_CLIENT_SECRET=...
supabase secrets set RESEND_API_KEY=... FEEDBACK_EMAIL=TU_CORREO
```

## 4. Empezar
Descomprime esta carpeta, ábrela en Antigravity y pega:

> Lee AGENTS.md y los documentos de docs/. El repositorio de GitHub es https://github.com/exenz-dev/backlog_project.git. No escribas código todavía. Resume lo que has entendido, dime tus dudas y presenta el plan del hito 0 (repositorio) y del hito 1.

Para los siguientes: "Empieza el hito N. Preséntame antes el plan."

## 5. Cómo se sube el progreso
- Antigravity trabaja cada hito en su propia rama y, al terminarlo, actualiza `docs/progreso.md` y hace push de esa rama.
- Revisa la rama en GitHub y, si todo está bien, haz tú el merge a `main` (o dile a Antigravity que lo haga).
- Si el push pide autenticación, resuélvela tú en la terminal. Nunca le pases tokens por el chat.

## 6. Volver a la especificación
Al terminar la fase 1, vuelve a la conversación con Claude y adjunta `docs/progreso.md` (o el enlace al repositorio si es público).
