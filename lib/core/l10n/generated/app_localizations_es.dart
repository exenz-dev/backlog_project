// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Backlog Project';

  @override
  String get navLibrary => 'Mi biblioteca';

  @override
  String get navSearch => 'Buscar';

  @override
  String get navProfile => 'Perfil';

  @override
  String get libraryTitle => 'Mi biblioteca';

  @override
  String get libraryPlaceholderTitle =>
      'Tus listas de videojuegos aparecerán aquí';

  @override
  String get libraryPlaceholderSubtitle =>
      'Podrás organizar tus juegos en Backlog, Jugando, Terminados, Favoritos y listas personalizadas.';

  @override
  String get searchTitle => 'Buscar';

  @override
  String get searchHint => 'Buscar videojuegos por título…';

  @override
  String get searchClearTooltip => 'Limpiar búsqueda';

  @override
  String get searchPlaceholderTitle => 'Explora el catálogo de videojuegos';

  @override
  String get searchPlaceholderSubtitle =>
      'Escribe un título o selecciona una plataforma para descubrir juegos y consultar su ficha.';

  @override
  String get searchEmptyResultsTitle => 'No se han encontrado videojuegos';

  @override
  String get searchEmptyResultsSubtitle =>
      'Prueba con otro título o ajusta los filtros de plataforma.';

  @override
  String get searchStaleCacheNotice =>
      'Mostrando resultados guardados en caché porque IGDB no responde en este momento.';

  @override
  String get searchRecentTitle => 'Búsquedas recientes';

  @override
  String get searchClearHistory => 'Borrar historial';

  @override
  String get searchRemoveRecentTooltip => 'Eliminar búsqueda reciente';

  @override
  String get searchClearFilters => 'Quitar filtros';

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados',
      one: '1 resultado',
    );
    return '$_temp0';
  }

  @override
  String get searchLoadMore => 'Cargar más';

  @override
  String get searchSortLabel => 'Ordenar';

  @override
  String get searchSortRelevance => 'Relevancia';

  @override
  String get searchSortNewest => 'Más recientes';

  @override
  String get searchSortOldest => 'Más antiguos';

  @override
  String get searchSortTitleAsc => 'Alfabético (A–Z)';

  @override
  String get platformFilterPc => 'PC';

  @override
  String get platformFilterPlayStation => 'PlayStation';

  @override
  String get platformFilterXbox => 'Xbox';

  @override
  String get platformFilterSwitch => 'Nintendo Switch';

  @override
  String get catalogAttribution =>
      'Datos de videojuegos proporcionados por IGDB.com';

  @override
  String get catalogErrorNotConfigured =>
      'El catálogo de IGDB aún no tiene configuradas sus credenciales en el servidor de Supabase.';

  @override
  String get catalogErrorIgdbUnavailable =>
      'IGDB no está disponible en este momento. Inténtalo de nuevo más tarde.';

  @override
  String get catalogErrorGameNotFound =>
      'No se encontró la ficha de este videojuego.';

  @override
  String get gameDetailTitle => 'Ficha del juego';

  @override
  String get gameDetailDeveloperLabel => 'Desarrolladora';

  @override
  String get gameDetailReleaseDateLabel => 'Fecha de lanzamiento';

  @override
  String get gameDetailUnknownValue => 'No disponible';

  @override
  String get gameDetailPlatformsSection => 'Plataformas';

  @override
  String get gameDetailGenresSection => 'Géneros';

  @override
  String get gameDetailSummarySection => 'Descripción';

  @override
  String get gameDetailNoSummary =>
      'Este videojuego todavía no tiene descripción disponible.';

  @override
  String get gameDetailRatingSection => 'Nota media y reseñas';

  @override
  String get gameDetailNoRatings => 'Sin valoraciones todavía';

  @override
  String get gameDetailReviewsEmptySubtitle =>
      'Todavía no hay reseñas para este videojuego.';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profilePlaceholderTitle => 'Tu perfil y tus ajustes';

  @override
  String get profilePlaceholderSubtitle =>
      'Desde aquí gestionarás tu cuenta, tus listas públicas y las preferencias de la aplicación.';

  @override
  String get profileGuestTitle => 'Inicia sesión para gestionar tu perfil';

  @override
  String get profileGuestSubtitle =>
      'Sin cuenta puedes buscar juegos y leer fichas. Crea una cuenta o inicia sesión para organizar tus listas y reseñar.';

  @override
  String get profileEditButton => 'Editar perfil';

  @override
  String get profileCopyUsernameTooltip => 'Copiar @nombre';

  @override
  String profileUsernameCopiedMessage(String username) {
    return '@$username copiado al portapapeles.';
  }

  @override
  String get profilePublicListsSection => 'Listas públicas';

  @override
  String get profilePublicListsEmptyTitle =>
      'Todavía no tienes listas públicas';

  @override
  String get profilePublicListsEmptySubtitle =>
      'Haz pública cualquier lista desde «Mi biblioteca» para mostrarla aquí en el orden que elijas.';

  @override
  String get editProfileTitle => 'Editar perfil';

  @override
  String get editProfileDisplayNameLabel => 'Nombre de perfil';

  @override
  String get editProfileDisplayNameHelper =>
      'Puede repetirse y cambiarse cuando quieras. Máximo 50 caracteres.';

  @override
  String get editProfileUsernameLabel => '@nombre';

  @override
  String get editProfileUsernameHelper =>
      'Único sin distinguir mayúsculas. Entre 3 y 20 caracteres (letras, números y guion bajo).';

  @override
  String get editProfileBioLabel => 'Descripción';

  @override
  String get editProfileBioHelper =>
      'Cuéntales qué juegas o qué géneros te gustan. Máximo 250 caracteres.';

  @override
  String get editProfileBannerSection => 'Banner de perfil';

  @override
  String get editProfileChangeBanner => 'Cambiar banner';

  @override
  String get editProfileRemoveBanner => 'Quitar banner';

  @override
  String get editProfileBannerHelper =>
      'Se mostrará como fondo de tu tarjeta de perfil. JPG, PNG o WebP de hasta 5 MB.';

  @override
  String get editProfileBannerUpdatedMessage => 'Banner de perfil actualizado.';

  @override
  String get editProfileBannerRemovedMessage => 'Banner de perfil eliminado.';

  @override
  String get imageCropAvatarTitle => 'Ajustar foto de perfil';

  @override
  String get imageCropBannerTitle => 'Ajustar banner de perfil';

  @override
  String get imageCropInstructions =>
      'Arrastra y pellizca (o usa los botones) para encuadrar y redimensionar la imagen.';

  @override
  String get imageCropZoomInTooltip => 'Acercar imagen';

  @override
  String get imageCropZoomOutTooltip => 'Alejar imagen';

  @override
  String get imageCropResetTooltip => 'Restablecer encuadre';

  @override
  String get imageCropRotateTooltip => 'Rotar 90°';

  @override
  String get imageCropApplyButton => 'Aplicar';

  @override
  String get imageCropErrorLoad => 'No se pudo abrir la imagen seleccionada.';

  @override
  String get editProfileChangePhoto => 'Cambiar foto';

  @override
  String get editProfileRemovePhoto => 'Quitar foto';

  @override
  String get editProfilePhotoHelper => 'JPG, PNG o WebP de hasta 5 MB.';

  @override
  String get editProfileChooseGallery => 'Elegir de la galería';

  @override
  String get editProfileTakePhoto => 'Hacer una foto';

  @override
  String get editProfileSaveButton => 'Guardar cambios';

  @override
  String get editProfileSavedMessage => 'Perfil actualizado correctamente.';

  @override
  String get editProfileDiscardDialogTitle => '¿Descartar cambios?';

  @override
  String get editProfileDiscardDialogMessage =>
      'Tienes cambios sin guardar en tu perfil. Si sales ahora se perderán.';

  @override
  String get editProfileKeepEditing => 'Seguir editando';

  @override
  String get editProfileDiscardConfirm => 'Descartar';

  @override
  String get usernameStatusChecking => 'Comprobando disponibilidad…';

  @override
  String get usernameStatusAvailable => '@nombre disponible';

  @override
  String get usernameStatusTaken => 'Ese @nombre ya está en uso';

  @override
  String get editProfilePhotoUpdatedMessage => 'Foto de perfil actualizada.';

  @override
  String get editProfilePhotoRemovedMessage => 'Foto de perfil eliminada.';

  @override
  String get authLoginTitle => 'Iniciar sesión';

  @override
  String get authLoginSubtitle =>
      'Accede a tus listas, reseñas y preferencias.';

  @override
  String get authLoginButton => 'Entrar';

  @override
  String get authRegisterTitle => 'Crear cuenta';

  @override
  String get authRegisterSubtitle =>
      'Elige tu @nombre único y empieza a organizar tus videojuegos.';

  @override
  String get authRegisterButton => 'Crear cuenta';

  @override
  String get authForgotPasswordTitle => 'Recuperar contraseña';

  @override
  String get authForgotPasswordSubtitle =>
      'Introduce tu correo electrónico y te enviaremos un enlace para restablecer tu contraseña.';

  @override
  String get authForgotPasswordButton => 'Enviar enlace';

  @override
  String get authForgotPasswordLink => '¿Has olvidado tu contraseña?';

  @override
  String get authForgotPasswordSuccess =>
      'Si existe una cuenta con ese correo, recibirás un enlace para restablecer tu contraseña.';

  @override
  String get authNoAccountPrompt => '¿No tienes cuenta?';

  @override
  String get authHasAccountPrompt => '¿Ya tienes cuenta?';

  @override
  String get authEmailLabel => 'Correo electrónico';

  @override
  String get authPasswordLabel => 'Contraseña';

  @override
  String get authPasswordHelper => 'Mínimo 8 caracteres.';

  @override
  String get authConfirmPasswordLabel => 'Confirmar contraseña';

  @override
  String get authUsernameLabel => '@nombre';

  @override
  String get authShowPasswordTooltip => 'Mostrar contraseña';

  @override
  String get authHidePasswordTooltip => 'Ocultar contraseña';

  @override
  String get passwordStrengthWeak => 'Seguridad: débil';

  @override
  String get passwordStrengthFair => 'Seguridad: aceptable';

  @override
  String get passwordStrengthStrong => 'Seguridad: fuerte';

  @override
  String get validationEmailRequired => 'Introduce tu correo electrónico.';

  @override
  String get validationEmailInvalid =>
      'Introduce un correo electrónico válido.';

  @override
  String get validationPasswordRequired => 'Introduce tu contraseña.';

  @override
  String get validationPasswordTooShort =>
      'La contraseña debe tener al menos 8 caracteres.';

  @override
  String get validationPasswordMismatch => 'Las contraseñas no coinciden.';

  @override
  String get validationUsernameRequired => 'Introduce un @nombre.';

  @override
  String get validationUsernameInvalid =>
      'Debe tener entre 3 y 20 caracteres (solo letras, números y guion bajo).';

  @override
  String get validationDisplayNameTooLong =>
      'El nombre de perfil no puede superar los 50 caracteres.';

  @override
  String get validationBioTooLong =>
      'La descripción no puede superar los 250 caracteres.';

  @override
  String get validationAvatarInvalidFormat =>
      'Formato de imagen no válido. Usa JPG, PNG o WebP.';

  @override
  String get validationAvatarTooLarge =>
      'La imagen supera el tamaño máximo permitido de 5 MB.';

  @override
  String get authErrorUsernameTaken =>
      'Ese @nombre ya está en uso. Prueba con otro.';

  @override
  String get authErrorEmailInUse =>
      'Ya existe una cuenta registrada con ese correo electrónico.';

  @override
  String get authErrorInvalidCredentials =>
      'Correo electrónico o contraseña incorrectos.';

  @override
  String get authErrorInvalidPassword =>
      'La contraseña introducida no es correcta.';

  @override
  String get authErrorRateLimited =>
      'Demasiados intentos seguidos. Espera un momento e inténtalo de nuevo.';

  @override
  String get authErrorUnauthenticated =>
      'Tu sesión ha caducado. Vuelve a iniciar sesión.';

  @override
  String get authErrorSupabaseNotConfigured =>
      'Supabase no está configurado. Añade .env.json para usar cuentas.';

  @override
  String get authErrorGeneric =>
      'No se pudo completar la operación. Inténtalo de nuevo.';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsOpenTooltip => 'Abrir ajustes';

  @override
  String get settingsAppearanceSection => 'Apariencia';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get settingsThemeDescription =>
      'La aplicación usa por defecto el tema del dispositivo hasta que elijas uno.';

  @override
  String get themeOptionSystem => 'Sistema';

  @override
  String get themeOptionSystemSubtitle => 'Sigue el ajuste del dispositivo';

  @override
  String get themeOptionLight => 'Claro';

  @override
  String get themeOptionLightSubtitle => 'Fondo claro con texto oscuro';

  @override
  String get themeOptionDark => 'Oscuro';

  @override
  String get themeOptionDarkSubtitle => 'Fondo oscuro con texto claro';

  @override
  String get settingsAccountSection => 'Cuenta';

  @override
  String get settingsActiveAccountLabel => 'Sesión iniciada';

  @override
  String get settingsChangePasswordTitle => 'Cambiar contraseña';

  @override
  String get settingsChangePasswordSubtitle => 'Actualiza tu contraseña actual';

  @override
  String get settingsChangePasswordDialogTitle => 'Cambiar contraseña';

  @override
  String get settingsCurrentPasswordLabel => 'Contraseña actual';

  @override
  String get settingsNewPasswordLabel => 'Nueva contraseña';

  @override
  String get settingsConfirmNewPasswordLabel => 'Confirmar nueva contraseña';

  @override
  String get settingsChangePasswordConfirm => 'Guardar contraseña';

  @override
  String get settingsPasswordChangedMessage =>
      'Contraseña actualizada correctamente.';

  @override
  String get settingsSignOutTitle => 'Cerrar sesión';

  @override
  String get settingsSignOutSubtitle => 'Cierra tu sesión en este dispositivo';

  @override
  String get settingsSignOutDialogTitle => 'Cerrar sesión';

  @override
  String get settingsSignOutDialogMessage =>
      '¿Seguro que quieres cerrar sesión en este dispositivo?';

  @override
  String get settingsSignOutConfirm => 'Cerrar sesión';

  @override
  String get settingsSignedOutMessage => 'Has cerrado sesión.';

  @override
  String get settingsDeleteAccountTitle => 'Eliminar cuenta';

  @override
  String get settingsDeleteAccountSubtitle =>
      'Borra permanentemente tu cuenta, tu perfil, tu foto y tu banner';

  @override
  String get settingsDeleteAccountDialogTitle =>
      'Eliminar cuenta permanentemente';

  @override
  String settingsDeleteAccountDialogMessage(String username, String phrase) {
    return 'Esta acción no se puede deshacer y eliminará tu cuenta, tu perfil, tu foto y tu banner. Introduce tu @nombre ($username), tu contraseña y escribe \"$phrase\" para confirmar.';
  }

  @override
  String settingsDeleteAccountFieldLabel(String username) {
    return 'Tu @nombre (@$username)';
  }

  @override
  String get settingsDeleteAccountPasswordLabel => 'Tu contraseña';

  @override
  String settingsDeleteAccountPhraseLabel(String phrase) {
    return 'Escribe $phrase';
  }

  @override
  String get settingsDeleteAccountPhraseValue => 'ELIMINAR MI CUENTA';

  @override
  String get settingsDeleteAccountConfirm => 'Eliminar cuenta';

  @override
  String get settingsAccountDeletedMessage =>
      'Tu cuenta y tus datos han sido eliminados.';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get stateLoading => 'Cargando…';

  @override
  String get stateEmptyTitle => 'No hay nada por aquí todavía';

  @override
  String get stateEmptySubtitle =>
      'Cuando haya contenido disponible aparecerá en esta pantalla.';

  @override
  String get stateErrorTitle => 'Ha ocurrido un error';

  @override
  String get stateErrorSubtitle =>
      'No se ha podido completar la operación. Inténtalo de nuevo.';

  @override
  String get stateOfflineTitle => 'Sin conexión a internet';

  @override
  String get stateOfflineSubtitle =>
      'Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get actionRetry => 'Reintentar';

  @override
  String get supabaseMissingConfigTitle => 'Supabase no está configurado';

  @override
  String supabaseMissingConfigMessage(String missingKeys) {
    return 'Faltan las variables de entorno: $missingKeys. Arranca la app con --dart-define-from-file=.env.json usando env.example.json como plantilla.';
  }

  @override
  String get supabaseInvalidConfigTitle =>
      'Configuración de Supabase no válida';

  @override
  String get supabaseInvalidConfigMessage =>
      'Revisa el valor de SUPABASE_URL en .env.json: debe ser una URL válida con https://.';

  @override
  String get supabaseInitErrorTitle => 'No se pudo inicializar Supabase';

  @override
  String get supabaseInitErrorMessage =>
      'Comprueba las credenciales en .env.json y tu conexión a internet.';

  @override
  String get supabaseStatusSection => 'Conexión';

  @override
  String get supabaseStatusConnected => 'Supabase configurado correctamente';

  @override
  String get searchFiltersButton => 'Filtros';

  @override
  String get searchFiltersSheetTitle => 'Filtros de contenido';

  @override
  String get searchFiltersReset => 'Restablecer';

  @override
  String get searchFilterIncludeDlcsTitle => 'Incluir DLCs y expansiones';

  @override
  String get searchFilterIncludeDlcsSubtitle =>
      'Muestra contenido descargable y expansiones oficiales.';

  @override
  String get searchFilterIncludeModsTitle => 'Incluir Mods';

  @override
  String get searchFilterIncludeModsSubtitle =>
      'Muestra modificaciones creadas por la comunidad.';

  @override
  String get searchFilterIncludeFangamesTitle => 'Incluir Fan games';

  @override
  String get searchFilterIncludeFangamesSubtitle =>
      'Muestra juegos hechos por fans y versiones no oficiales etiquetadas en IGDB.';

  @override
  String get listsErrorDuplicateName => 'Ya tienes una lista con ese nombre.';

  @override
  String get listsErrorFixedProtected =>
      'Las listas fijas no se pueden renombrar ni eliminar.';

  @override
  String get listsErrorExclusiveConflict =>
      'Un juego solo puede estar a la vez en Backlog, Jugando o Terminados.';

  @override
  String get listsErrorNotFound => 'No se ha encontrado la lista solicitada.';

  @override
  String get listsErrorOfflineWrite =>
      'Sin conexión a internet. No se han guardado los cambios.';

  @override
  String get listsGuestTitle => 'Tu biblioteca de videojuegos';

  @override
  String get listsGuestSubtitle =>
      'Inicia sesión para organizar tus juegos en Backlog, Jugando, Terminados, Favoritos y tus listas personalizadas.';

  @override
  String get listsOfflineBanner =>
      'Mostrando tu biblioteca guardada sin conexión. Para hacer cambios necesitas internet.';

  @override
  String get listsCreateButton => 'Nueva lista';

  @override
  String get listsCreateDialogTitle => 'Crear lista';

  @override
  String get listsRenameDialogTitle => 'Renombrar lista';

  @override
  String get listsNameLabel => 'Nombre de la lista';

  @override
  String get listsNameHint => 'Por ejemplo: Must-play';

  @override
  String get listsNameRequired => 'Escribe un nombre para la lista.';

  @override
  String get listsNameTooLong => 'Máximo 60 caracteres.';

  @override
  String get listsVisibilityPublicLabel => 'Lista pública';

  @override
  String get listsVisibilityPublicSubtitle =>
      'Visible en tu perfil en el orden que elijas.';

  @override
  String get listsVisibilityPublicBadge => 'Pública';

  @override
  String get listsVisibilityPrivateBadge => 'Privada';

  @override
  String get listsMakePublicAction => 'Hacer pública';

  @override
  String get listsMakePrivateAction => 'Hacer privada';

  @override
  String get listsRenameAction => 'Renombrar';

  @override
  String get listsDeleteAction => 'Eliminar lista';

  @override
  String get listsDeleteDialogTitle => 'Eliminar lista';

  @override
  String listsDeleteDialogMessage(String name) {
    return '¿Seguro que quieres eliminar «$name»? Los juegos se quitarán de esta lista, pero no de tus demás listas.';
  }

  @override
  String get listsDeletedMessage => 'Lista eliminada.';

  @override
  String get listsCreatedMessage => 'Lista creada.';

  @override
  String get listsRenamedMessage => 'Lista renombrada.';

  @override
  String get listsVisibilityUpdatedMessage =>
      'Privacidad de la lista actualizada.';

  @override
  String get listsReorderHint =>
      'Mantén pulsado y arrastra para cambiar el orden (también en tu perfil).';

  @override
  String get listsReorderToggleTooltip => 'Reordenar listas';

  @override
  String get listsReorderDoneButton => 'Listo';

  @override
  String listsGamesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count juegos',
      one: '1 juego',
      zero: 'Sin juegos',
    );
    return '$_temp0';
  }

  @override
  String get listsFixedKindBacklog => 'Backlog';

  @override
  String get listsFixedKindPlaying => 'Jugando';

  @override
  String get listsFixedKindFinished => 'Terminados';

  @override
  String get listsFixedKindFavorites => 'Favoritos';

  @override
  String get listsDetailEmptyTitle => 'Esta lista está vacía';

  @override
  String get listsDetailEmptySubtitle =>
      'Busca videojuegos en el catálogo y añádelos a esta lista desde su ficha.';

  @override
  String get listsDetailGoToSearch => 'Buscar juegos';

  @override
  String get listsEntryRemoveAction => 'Quitar de esta lista';

  @override
  String get listsEntryMoveAction => 'Mover a otra lista';

  @override
  String listsEntryRemovedMessage(String listName) {
    return 'Juego quitado de «$listName».';
  }

  @override
  String listsEntryAddedMessage(String listName) {
    return 'Añadido a «$listName».';
  }

  @override
  String listsEntryMovedMessage(String fromList, String toList) {
    return 'Movido de «$fromList» a «$toList».';
  }

  @override
  String get gameDetailAddToListsButton => 'Añadir a listas';

  @override
  String gameDetailManageListsButton(int count) {
    return 'En tus listas ($count)';
  }

  @override
  String get gameDetailListsSignInTitle => 'Inicia sesión para guardar juegos';

  @override
  String get gameDetailListsSignInSubtitle =>
      'Necesitas una cuenta para añadir videojuegos a tus listas.';

  @override
  String get gameDetailListsSheetTitle => 'Guardar en listas';

  @override
  String get gameDetailListsExclusiveSection => 'Estado (solo una a la vez)';

  @override
  String get gameDetailListsExclusiveHelper =>
      'Un juego solo puede estar en Backlog, Jugando o Terminados. Al elegir otra se moverá automáticamente.';

  @override
  String get gameDetailListsOtherSection => 'Favoritos y personalizadas';

  @override
  String get gameDetailListsNoExclusive => 'Sin estado';

  @override
  String get profilePublicListsManageButton => 'Gestionar en Mi biblioteca';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get reviewsErrorGameNotFinished =>
      'Solo puedes publicar una reseña si el juego está en tu lista Terminados.';

  @override
  String get reviewsErrorInvalidRating =>
      'Selecciona una puntuación entre 1 y 5 estrellas (con medias).';

  @override
  String get reviewsErrorBodyTooLong =>
      'La reseña no puede superar los 5000 caracteres.';

  @override
  String get reviewsErrorDuplicate =>
      'Ya tienes una reseña para este videojuego. Puedes editarla.';

  @override
  String get reviewsErrorNotFound => 'No se ha encontrado la reseña.';

  @override
  String get moderationErrorAlreadyReported =>
      'Ya has denunciado este contenido anteriormente.';

  @override
  String get moderationErrorCannotReportOwn =>
      'No puedes denunciar tu propio contenido.';

  @override
  String get moderationErrorCannotBlockSelf =>
      'No puedes bloquearte a ti mismo.';

  @override
  String get moderationErrorInvalidReason =>
      'Indica un motivo válido para la denuncia.';

  @override
  String reviewsCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reseñas',
      one: '1 reseña',
      zero: 'Sin reseñas',
    );
    return '$_temp0';
  }

  @override
  String get reviewsWriteButton => 'Escribir reseña';

  @override
  String get reviewsEditMyReviewButton => 'Editar mi reseña';

  @override
  String get reviewsSignInToReview => 'Inicia sesión para escribir una reseña.';

  @override
  String get reviewsRequiresFinishedHint =>
      'Añade este juego a «Terminados» para poder reseñarlo.';

  @override
  String get reviewsEditorCreateTitle => 'Escribir reseña';

  @override
  String get reviewsEditorEditTitle => 'Editar reseña';

  @override
  String get reviewsRatingLabel => 'Tu puntuación (obligatoria)';

  @override
  String reviewsRatingValue(String rating) {
    return '$rating / 5';
  }

  @override
  String get reviewsBodyLabel => 'Reseña (opcional)';

  @override
  String get reviewsBodyHint => 'Comparte tu opinión sobre este videojuego…';

  @override
  String get reviewsSpoilersSectionTitle => 'Aviso de spoilers (obligatorio)';

  @override
  String get reviewsSpoilersContainsOption => 'Contiene spoilers';

  @override
  String get reviewsSpoilersFreeOption => 'Spoiler-free';

  @override
  String get reviewsSpoilersRequiredError =>
      'Debes indicar si la reseña contiene spoilers o es spoiler-free.';

  @override
  String get reviewsPublishButton => 'Publicar reseña';

  @override
  String get reviewsUpdateButton => 'Guardar reseña';

  @override
  String get reviewsDeleteButton => 'Eliminar reseña';

  @override
  String get reviewsDeleteDialogTitle => 'Eliminar reseña';

  @override
  String get reviewsDeleteDialogMessage =>
      '¿Seguro que quieres eliminar tu reseña? Esta acción no se puede deshacer.';

  @override
  String get reviewsPublishedMessage => 'Reseña publicada.';

  @override
  String get reviewsUpdatedMessage => 'Reseña actualizada.';

  @override
  String get reviewsDeletedMessage => 'Reseña eliminada.';

  @override
  String get reviewsSpoilerBadge => 'Contiene spoilers';

  @override
  String get reviewsSpoilerFreeBadge => 'Spoiler-free';

  @override
  String get reviewsSpoilerHiddenTitle => 'Esta reseña contiene spoilers';

  @override
  String get reviewsSpoilerRevealButton => 'Mostrar reseña';

  @override
  String get reviewsSpoilerHideButton => 'Ocultar spoilers';

  @override
  String get reviewsEditedBadge => 'Editada';

  @override
  String get reviewsYourReviewBadge => 'Tu reseña';

  @override
  String get moderationReportReviewAction => 'Denunciar reseña';

  @override
  String get moderationReportProfileAction => 'Denunciar perfil';

  @override
  String get moderationBlockUserAction => 'Bloquear usuario';

  @override
  String get moderationUnblockUserAction => 'Desbloquear';

  @override
  String get moderationReportDialogTitle => 'Denunciar contenido';

  @override
  String moderationReportDialogSubtitle(String target) {
    return 'Indica el motivo por el que denuncias $target. Nuestro equipo lo revisará.';
  }

  @override
  String get moderationReasonSpam => 'Spam o publicidad';

  @override
  String get moderationReasonHarassment => 'Acoso o discurso de odio';

  @override
  String get moderationReasonUnmarkedSpoilers => 'Spoilers sin marcar';

  @override
  String get moderationReasonInappropriate => 'Contenido inapropiado';

  @override
  String get moderationReasonOther => 'Otro motivo';

  @override
  String get moderationReasonDetailsLabel => 'Detalles adicionales (opcional)';

  @override
  String get moderationReasonDetailsHint =>
      'Añade contexto si lo consideras útil…';

  @override
  String get moderationReportSubmitButton => 'Enviar denuncia';

  @override
  String get moderationReportSentMessage =>
      'Denuncia enviada. Gracias por ayudarnos a cuidar la comunidad.';

  @override
  String moderationBlockDialogTitle(String username) {
    return 'Bloquear a @$username';
  }

  @override
  String get moderationBlockDialogMessage =>
      'Dejaréis de veros los perfiles, las listas públicas y las reseñas mutuamente. Podrás desbloquear a este usuario desde Ajustes.';

  @override
  String get moderationBlockConfirmButton => 'Bloquear';

  @override
  String moderationBlockedMessage(String username) {
    return 'Has bloqueado a @$username.';
  }

  @override
  String moderationUnblockedMessage(String username) {
    return 'Has desbloqueado a @$username.';
  }

  @override
  String get settingsBlockedUsersTitle => 'Usuarios bloqueados';

  @override
  String get settingsBlockedUsersSubtitle =>
      'Consulta y desbloquea cuentas bloqueadas';

  @override
  String get blockedUsersTitle => 'Usuarios bloqueados';

  @override
  String get blockedUsersEmptyTitle => 'No tienes usuarios bloqueados';

  @override
  String get blockedUsersEmptySubtitle =>
      'Cuando bloquees a alguien desde una reseña o perfil, aparecerá aquí para poder desbloquearlo si cambias de opinión.';

  @override
  String get publicProfileTitle => 'Perfil';

  @override
  String get publicProfileNotFoundTitle => 'Perfil no disponible';

  @override
  String get publicProfileNotFoundSubtitle =>
      'Este perfil no existe o ya no es visible para tu cuenta.';

  @override
  String get settingsFeedbackSection => 'Feedback';

  @override
  String get settingsSendFeedbackTitle => 'Enviar feedback';

  @override
  String get settingsSendFeedbackSubtitle =>
      'Reporta un error o propón una mejora';

  @override
  String get feedbackTitle => 'Enviar feedback';

  @override
  String get feedbackGuestTitle => 'Inicia sesión para enviar feedback';

  @override
  String get feedbackGuestSubtitle =>
      'Necesitas iniciar sesión para reportar un error o enviar una sugerencia.';

  @override
  String get feedbackTypeLabel => 'Tipo de mensaje';

  @override
  String get feedbackTypeBug => 'Bug / Error';

  @override
  String get feedbackTypeSuggestion => 'Sugerencia';

  @override
  String get feedbackDescriptionLabel => 'Descripción';

  @override
  String get feedbackDescriptionHint =>
      'Cuéntanos qué ha ocurrido o qué mejora te gustaría ver…';

  @override
  String get feedbackDescriptionRequired =>
      'Escribe una descripción antes de enviar.';

  @override
  String get feedbackDescriptionTooLong => 'Máximo 2000 caracteres.';

  @override
  String get feedbackMetadataNoticeTitle => 'Datos técnicos que se adjuntarán';

  @override
  String get feedbackMetadataNoticeSubtitle =>
      'Para ayudarnos a diagnosticar problemas, al enviar este formulario se adjuntarán automáticamente los siguientes datos:';

  @override
  String get feedbackMetadataAppVersionLabel => 'Versión de la app';

  @override
  String get feedbackMetadataOsLabel => 'Sistema operativo';

  @override
  String get feedbackMetadataDeviceLabel => 'Modelo del dispositivo';

  @override
  String get feedbackMetadataLoading => 'Obteniendo datos del dispositivo…';

  @override
  String get feedbackSubmitButton => 'Enviar feedback';

  @override
  String get feedbackSentTitle => '¡Feedback enviado!';

  @override
  String get feedbackSentMessage =>
      'Hemos recibido tu mensaje correctamente. ¡Gracias por ayudarnos a mejorar Backlog Project!';

  @override
  String get feedbackSendAnotherButton => 'Enviar otro mensaje';

  @override
  String get feedbackErrorDailyLimit =>
      'Has alcanzado el límite de 5 envíos de feedback en las últimas 24 horas. Inténtalo más tarde.';

  @override
  String get feedbackErrorNotConfigured =>
      'El envío de feedback por correo todavía no está configurado en el servidor.';

  @override
  String get feedbackErrorDeliveryFailed =>
      'No hemos podido enviar tu feedback en este momento. Inténtalo de nuevo más tarde.';

  @override
  String get registerConsentLabel =>
      'He leído y acepto la Política de privacidad y las normas de la comunidad.';

  @override
  String get registerConsentViewPolicy =>
      'Leer política de privacidad y normas';

  @override
  String get registerConsentRequiredError =>
      'Debes aceptar la política de privacidad para crear una cuenta.';

  @override
  String get settingsLegalSection => 'Privacidad y legal';

  @override
  String get settingsPrivacyPolicyTitle => 'Privacidad y normas de uso';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'Cómo tratamos tus datos y tus derechos RGPD';

  @override
  String get settingsExportDataTitle => 'Exportar mis datos (RGPD)';

  @override
  String get settingsExportDataSubtitle =>
      'Descarga o comparte una copia en JSON de tu cuenta';

  @override
  String get exportDataDialogTitle => 'Tus datos exportados';

  @override
  String get exportDataDialogSubtitle =>
      'Incluye tu perfil, listas, juegos guardados, reseñas, usuarios bloqueados y feedback enviado.';

  @override
  String get exportDataShareButton => 'Guardar / Compartir JSON';

  @override
  String get exportDataCopyButton => 'Copiar JSON';

  @override
  String get exportDataCopiedMessage => 'Datos JSON copiados al portapapeles.';

  @override
  String get exportDataErrorMessage =>
      'No se pudieron exportar tus datos en este momento.';

  @override
  String get privacyPolicyTitle => 'Privacidad y normas';

  @override
  String get privacyPolicyDataTitle => '1. Datos que guardamos';

  @override
  String get privacyPolicyDataBody =>
      'Solo almacenamos los datos necesarios para ofrecerte el servicio: correo electrónico, @nombre, nombre visible, descripción, avatar y banner opcionales, tus listas y videojuegos guardados, tus reseñas, bloqueos y el feedback que envíes.';

  @override
  String get privacyPolicySecurityTitle => '2. Uso y seguridad';

  @override
  String get privacyPolicySecurityBody =>
      'Las contraseñas se almacenan con hash seguro, toda comunicación usa HTTPS y las tablas están protegidas con Row Level Security. No vendemos tus datos ni mostramos publicidad personalizada.';

  @override
  String get privacyPolicyRightsTitle => '3. Tus derechos (RGPD)';

  @override
  String get privacyPolicyRightsBody =>
      'Puedes consultar tu información, exportar una copia completa en formato JSON desde Ajustes → Exportar mis datos y eliminar permanentemente tu cuenta y todos tus datos desde Ajustes → Eliminar cuenta.';

  @override
  String get privacyPolicyCommunityTitle => '4. Normas de la comunidad';

  @override
  String get privacyPolicyCommunityBody =>
      'Las reseñas son públicas y deben ser respetuosas. Es obligatorio indicar si contienen spoilers. Puedes denunciar reseñas o perfiles inapropiados y bloquear usuarios para ocultar mutuamente vuestro contenido.';

  @override
  String librarySummaryUniqueGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count juegos',
      one: '1 juego',
      zero: '0 juegos',
    );
    return '$_temp0';
  }

  @override
  String librarySummaryPlaying(int count) {
    return 'Jugando: $count';
  }

  @override
  String librarySummaryFinished(int count) {
    return 'Terminados: $count';
  }

  @override
  String listsOfflineBannerWithDate(String date) {
    return 'Sin conexión: mostrando copia local ($date).';
  }

  @override
  String get listsDetailSearchHint => 'Filtrar juegos en esta lista…';

  @override
  String get listsDetailClearSearchTooltip => 'Limpiar filtro';

  @override
  String get listsDetailNoFilterMatchesTitle => 'Sin coincidencias';

  @override
  String listsDetailNoFilterMatchesSubtitle(String query) {
    return 'Ningún juego de esta lista coincide con «$query».';
  }

  @override
  String get listsDetailSortTooltip => 'Ordenar juegos';

  @override
  String get listsDetailSortAddedNewest => 'Recién añadidos';

  @override
  String get listsDetailSortTitleAsc => 'Título (A–Z)';

  @override
  String get listsDetailSortTitleDesc => 'Título (Z–A)';

  @override
  String get listsDetailSortReleaseDate => 'Fecha de lanzamiento';

  @override
  String get listsDetailViewGridTooltip => 'Ver en cuadrícula';

  @override
  String get listsDetailViewListTooltip => 'Ver en lista';

  @override
  String get listsQuickMoveToPlayingTooltip => 'Mover a Jugando';

  @override
  String get listsQuickMoveToFinishedTooltip => 'Marcar como terminado';

  @override
  String get listsQuickMoveToPlayingShort => 'A Jugando';

  @override
  String get listsQuickMoveToFinishedShort => 'Terminar';

  @override
  String get commonUndo => 'Deshacer';

  @override
  String listsEntryRestoredMessage(String listName) {
    return 'Juego devuelto a $listName.';
  }

  @override
  String get searchQuickAddTooltip => 'Añadir a listas';

  @override
  String searchInLibraryListsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En $count listas',
      one: 'En 1 lista',
    );
    return '$_temp0';
  }

  @override
  String get searchScrollToTopTooltip => 'Volver arriba';

  @override
  String get gameDetailShareTooltip => 'Compartir ficha';

  @override
  String gameDetailShareSummary(String title, String year, String platforms) {
    return '$title ($year) — $platforms';
  }

  @override
  String gameDetailShareNoYear(String title, String platforms) {
    return '$title — $platforms';
  }

  @override
  String get gameDetailSummaryReadMore => 'Ver más';

  @override
  String get gameDetailSummaryReadLess => 'Ver menos';

  @override
  String get gameDetailRateNowButton => 'Valorar ahora';

  @override
  String get gameDetailCoverViewerTooltip => 'Ampliar portada';

  @override
  String get gameDetailCloseCoverTooltip => 'Cerrar portada';

  @override
  String get reviewsSortTooltip => 'Ordenar reseñas';

  @override
  String get reviewsSortNewest => 'Más recientes';

  @override
  String get reviewsSortHighest => 'Mejor valoradas';

  @override
  String get reviewsSortLowest => 'Peor valoradas';

  @override
  String get reviewsFilterSpoilerFree => 'Solo spoiler-free';

  @override
  String get reviewsFilterWithText => 'Con texto';

  @override
  String get reviewsFilteredEmptyMessage =>
      'Ninguna reseña coincide con los filtros actuales.';

  @override
  String get reviewsClearFiltersButton => 'Quitar filtros';

  @override
  String get reviewsDiscardTitle => '¿Descartar reseña?';

  @override
  String get reviewsDiscardMessage =>
      'Tienes cambios sin publicar en esta reseña. Si sales ahora se perderán.';

  @override
  String get reviewsDiscardConfirm => 'Descartar';

  @override
  String get profileReviewsSection => 'Reseñas';

  @override
  String get profileReviewsEmptyTitle => 'Todavía no hay reseñas publicadas';

  @override
  String get profileReviewsEmptySubtitle =>
      'Cuando termines un juego y lo valores, tus reseñas aparecerán aquí.';

  @override
  String get publicProfileReviewsEmptySubtitle =>
      'Este usuario todavía no ha publicado reseñas.';

  @override
  String profileStatsListsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listas públicas',
      one: '1 lista pública',
      zero: '0 listas públicas',
    );
    return '$_temp0';
  }

  @override
  String profileStatsGamesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count juegos',
      one: '1 juego',
      zero: '0 juegos',
    );
    return '$_temp0';
  }

  @override
  String profileStatsReviewsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reseñas',
      one: '1 reseña',
      zero: '0 reseñas',
    );
    return '$_temp0';
  }

  @override
  String get profileReorderListsAction => 'Ordenar listas';

  @override
  String get profileAvatarViewerTooltip => 'Ver foto de perfil';

  @override
  String get profileCloseImageTooltip => 'Cerrar imagen';

  @override
  String settingsAppVersionLabel(String version) {
    return 'Versión $version';
  }

  @override
  String settingsAppVersionCopied(String version) {
    return 'Versión $version copiada al portapapeles.';
  }

  @override
  String get feedbackDiscardTitle => '¿Descartar mensaje?';

  @override
  String get feedbackDiscardMessage =>
      'Tienes un borrador escrito. Si sales ahora se perderá.';

  @override
  String get feedbackDiscardConfirm => 'Descartar';

  @override
  String get globalOfflineBannerMessage =>
      'Sin conexión a internet. Algunas funciones pueden no estar disponibles.';

  @override
  String get globalOfflineRetryTooltip => 'Comprobar conexión';
}
