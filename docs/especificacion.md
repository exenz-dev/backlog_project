# Backlog Project: especificación (fase 1)

## Alcance
App móvil para organizar los juegos que quieres jugar, estás jugando o has terminado, y opinar sobre ellos. Android e iOS, con posible versión web en el futuro.

**Entra:** cuenta y perfil, listas, reseñas, buscador multiplataforma, ficha de juego, temas claro y oscuro y feedback.

**Fuera por ahora:** seguir usuarios, chat, notificaciones, recomendaciones, importar bibliotecas de Steam o consolas, tiempo estimado de juego, donaciones y versión web.

La prioridad es pulir bien las funciones principales.

## Requisitos funcionales

### Cuenta y perfil
- RF-01. Registro, inicio y cierre de sesión y recuperación de contraseña.
- RF-02. @nombre único por usuario, sin distinguir mayúsculas de minúsculas.
- RF-03. Nombre de perfil libre, que puede repetirse.
- RF-04. Foto de perfil editable.
- RF-05. Cada lista es pública o privada (por defecto, privada). Las públicas se muestran en el perfil en el orden que elija el usuario.
- RF-06. El usuario puede eliminar su cuenta y sus datos desde la app.

### Listas
- RF-07. Listas fijas Backlog, Jugando, Terminados y Favoritos, que no se pueden borrar.
- RF-08. Crear, renombrar y borrar listas personalizadas (por ejemplo, "Must-play").
- RF-09. Añadir, quitar y mover juegos entre listas.
- RF-10. Un juego solo puede estar a la vez en una de estas: Backlog, Jugando o Terminados. En Favoritos y en las personalizadas puede estar además.

### Valoraciones y reseñas
- RF-11. Puntuación de 1 a 5 estrellas, con medias, solo para juegos de la lista Terminados.
- RF-12. La puntuación puede ir acompañada de texto.
- RF-13. Al publicar es obligatorio marcar "Contiene spoilers" o "Spoiler-free".
- RF-14. Las reseñas con spoilers se muestran ocultas hasta que el lector decide verlas.
- RF-15. Una reseña por usuario y juego, que se puede editar o borrar. Es pública y se conserva aunque el juego salga de Terminados.
- RF-16. Denunciar reseñas y perfiles, y bloquear usuarios.

### Buscador y ficha
- RF-17. Buscar por título y filtrar por plataforma: PC (Steam, Epic Games), PlayStation, Xbox y Nintendo Switch.
- RF-18. Un juego presente en varias plataformas aparece una sola vez.
- RF-19. La ficha muestra portada, descripción, plataformas, géneros, desarrolladora, fecha de lanzamiento, nota media y reseñas.
- RF-20. Desde la ficha se puede añadir el juego a cualquier lista.

### Apariencia
- RF-21. Tema claro u oscuro; la app recuerda la elección.

### Feedback
- RF-22. Desde ajustes, enviar un bug o una sugerencia con una descripción.
- RF-23. La app adjunta su versión, el sistema operativo y el modelo del dispositivo, avisando al usuario, y confirma el envío.
- RF-24. El feedback llega por correo al creador. Su dirección solo está en el servidor y los usuarios nunca la ven.

## Requisitos no funcionales
- RNF-01. Modularidad: cada funcionalidad es un módulo independiente que se comunica mediante interfaces.
- RNF-02. Extensibilidad: añadir un tema, una fuente de datos o un tipo de lista no obliga a modificar los módulos existentes.
- RNF-03. Una sola base de código para Android e iOS, reutilizable en la web.
- RNF-04. Búsqueda y ficha cargan en menos de 2 segundos con una conexión normal.
- RNF-05. Las listas propias se pueden consultar sin internet.
- RNF-06. Contraseñas con hash, HTTPS y claves externas solo en el servidor.
- RNF-07. RGPD: consentimiento, exportación y borrado de datos.
- RNF-08. Cumplir las normas de App Store y Google Play sobre contenido de usuarios y borrado de cuentas.
- RNF-09. Contraste suficiente en ambos temas, texto escalable y compatibilidad con lectores de pantalla.
- RNF-10. Textos separados del código. Español en la primera versión.
- RNF-11. Animaciones fluidas (mínimo 60 fps) y respuesta visual a cada toque en menos de 100 ms.

## Casos de uso

| ID | Flujo principal | Excepciones | Requisitos |
|---|---|---|---|
| CU-01 Registrarse | Correo, contraseña y @nombre | @nombre o correo en uso | RF-01, RF-02 |
| CU-02 Buscar un juego | Escribe, filtra y abre la ficha | Sin resultados o IGDB caída | RF-17 a RF-19 |
| CU-03 Añadir a una lista | Desde la ficha elige listas | Sin sesión: se pide iniciarla | RF-09, RF-10, RF-20 |
| CU-04 Mover de lista | De Backlog a Jugando o Terminados | Sin conexión: se avisa y no se guarda | RF-09, RF-10 |
| CU-05 Reseñar | Puntúa, escribe, marca spoilers y publica | El juego no está en Terminados | RF-11 a RF-15 |
| CU-06 Personalizar perfil | Cambia nombre, foto y privacidad de listas | Imagen no válida o muy grande | RF-03 a RF-05 |
| CU-07 Gestionar listas | Crea, renombra o borra una lista propia | Nombre repetido | RF-08 |
| CU-08 Denunciar o bloquear | Denuncia una reseña o bloquea al autor | Ya denunciada | RF-16 |
| CU-09 Enviar feedback | Desde ajustes elige tipo, describe y envía | Descripción vacía o sin conexión | RF-22 a RF-24 |

Sin cuenta solo se puede buscar y leer.

## Navegación
- **Mi biblioteca:** listas propias y su detalle.
- **Buscar:** buscador, resultados, ficha y editor de reseñas.
- **Perfil:** perfil público, edición y ajustes (tema, cuenta y feedback).
