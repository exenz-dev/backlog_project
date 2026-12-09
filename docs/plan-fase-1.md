# Plan de la fase 1

Un hito no está terminado hasta que cumple su criterio, `flutter analyze` está limpio y las pruebas pasan.

## Hito 0. Repositorio
- [ ] `git init` (si no existe), rama `main`, `.gitignore` conservado y `origin` apuntando al repositorio del usuario
- [ ] Primer commit con `AGENTS.md`, `GUIA.md` y `docs/`, y push a `main`
**Criterio:** el repositorio de GitHub muestra los documentos y `git status` está limpio.

## Hito 1. Base
- [ ] Proyecto Flutter, estructura de módulos, router con las tres pestañas
- [ ] Temas claro y oscuro (RF-21), localización
- [ ] Conexión con Supabase mediante variables de entorno
**Criterio:** la app arranca, se navega y el tema se recuerda al reiniciar.

## Hito 2. Cuenta y perfil (RF-01 a RF-04, RF-06)
- [ ] Migraciones de profiles con RLS y almacenamiento de fotos
- [ ] Registro, login, recuperación, edición de perfil y borrado de cuenta
**Criterio:** no se pueden crear dos @nombres que solo difieran en mayúsculas; borrar la cuenta elimina sus datos.
Nota: la recuperación de contraseña solo llegará a correos del equipo de Supabase hasta configurar SMTP.

## Hito 3. Buscador y ficha (RF-17 a RF-19)
- [ ] Funciones de IGDB con caché y atribución
- [ ] Búsqueda con filtros y ficha de juego
**Criterio:** un juego multiplataforma sale una sola vez; se puede buscar sin cuenta.

## Hito 4. Listas (RF-05, RF-07 a RF-10, RF-20)
- [ ] Listas fijas y personalizadas, privacidad y orden
- [ ] Añadir y mover desde la ficha y la biblioteca; consulta sin conexión
**Criterio:** pruebas de la exclusividad y de que nadie lee una lista privada ajena.

## Hito 5. Reseñas y moderación (RF-11 a RF-16)
- [ ] Editor con medias estrellas y marca de spoilers; nota media
- [ ] Denuncias y bloqueos
**Criterio:** no se puede reseñar un juego sin terminar, ni siquiera llamando a la API.

## Hito 6. Feedback (RF-22 a RF-24)
- [ ] Pantalla en ajustes y función send-feedback
**Criterio:** llega el correo y la dirección no aparece en la app ni en el repositorio.

## Hito 7. Pulido (RNF)
- [ ] Animaciones y transiciones, estados de carga y vacío
- [ ] Accesibilidad, rendimiento en un móvil real, exportación de datos y consentimiento
**Criterio:** repaso de todos los RF y RNF, marcando en progreso.md cuál se cumple.
