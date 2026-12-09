# Backlog Project

App móvil (Android e iOS) en Flutter para organizar videojuegos en listas y reseñarlos, con Supabase en el servidor e IGDB como catálogo.

## Documentación

- [Especificación](docs/especificacion.md)
- [Arquitectura](docs/arquitectura.md)
- [Plan de fase 1](docs/plan-fase-1.md)
- [Progreso](docs/progreso.md)

## Cómo ejecutar la app en local

1. Copia `env.example.json` a `.env.json` (archivo ignorado por Git) y completa `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY` (también se admite `SUPABASE_ANON_KEY`).
2. Ejecuta:

```bash
flutter run --dart-define-from-file=.env.json
```

Si ejecutas `flutter run` sin `.env.json`, la app arrancará igualmente mostrando un aviso claro de que faltan las variables de entorno de Supabase.
