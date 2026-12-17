import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('es')];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Backlog Project'**
  String get appTitle;

  /// No description provided for @navLibrary.
  ///
  /// In es, this message translates to:
  /// **'Mi biblioteca'**
  String get navLibrary;

  /// No description provided for @navSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get navSearch;

  /// No description provided for @navProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get navProfile;

  /// No description provided for @libraryTitle.
  ///
  /// In es, this message translates to:
  /// **'Mi biblioteca'**
  String get libraryTitle;

  /// No description provided for @libraryPlaceholderTitle.
  ///
  /// In es, this message translates to:
  /// **'Tus listas de videojuegos aparecerán aquí'**
  String get libraryPlaceholderTitle;

  /// No description provided for @libraryPlaceholderSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Podrás organizar tus juegos en Backlog, Jugando, Terminados, Favoritos y listas personalizadas.'**
  String get libraryPlaceholderSubtitle;

  /// No description provided for @searchTitle.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar videojuegos por título…'**
  String get searchHint;

  /// No description provided for @searchClearTooltip.
  ///
  /// In es, this message translates to:
  /// **'Limpiar búsqueda'**
  String get searchClearTooltip;

  /// No description provided for @searchPlaceholderTitle.
  ///
  /// In es, this message translates to:
  /// **'Explora el catálogo de videojuegos'**
  String get searchPlaceholderTitle;

  /// No description provided for @searchPlaceholderSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Escribe un título o selecciona una plataforma para descubrir juegos y consultar su ficha.'**
  String get searchPlaceholderSubtitle;

  /// No description provided for @searchEmptyResultsTitle.
  ///
  /// In es, this message translates to:
  /// **'No se han encontrado videojuegos'**
  String get searchEmptyResultsTitle;

  /// No description provided for @searchEmptyResultsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Prueba con otro título o ajusta los filtros de plataforma.'**
  String get searchEmptyResultsSubtitle;

  /// No description provided for @searchStaleCacheNotice.
  ///
  /// In es, this message translates to:
  /// **'Mostrando resultados guardados en caché porque IGDB no responde en este momento.'**
  String get searchStaleCacheNotice;

  /// No description provided for @searchRecentTitle.
  ///
  /// In es, this message translates to:
  /// **'Búsquedas recientes'**
  String get searchRecentTitle;

  /// No description provided for @searchClearHistory.
  ///
  /// In es, this message translates to:
  /// **'Borrar historial'**
  String get searchClearHistory;

  /// No description provided for @searchRemoveRecentTooltip.
  ///
  /// In es, this message translates to:
  /// **'Eliminar búsqueda reciente'**
  String get searchRemoveRecentTooltip;

  /// No description provided for @searchClearFilters.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtros'**
  String get searchClearFilters;

  /// No description provided for @searchResultsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 resultado} other{{count} resultados}}'**
  String searchResultsCount(int count);

  /// No description provided for @searchLoadMore.
  ///
  /// In es, this message translates to:
  /// **'Cargar más'**
  String get searchLoadMore;

  /// No description provided for @searchSortLabel.
  ///
  /// In es, this message translates to:
  /// **'Ordenar'**
  String get searchSortLabel;

  /// No description provided for @searchSortRelevance.
  ///
  /// In es, this message translates to:
  /// **'Relevancia'**
  String get searchSortRelevance;

  /// No description provided for @searchSortNewest.
  ///
  /// In es, this message translates to:
  /// **'Más recientes'**
  String get searchSortNewest;

  /// No description provided for @searchSortOldest.
  ///
  /// In es, this message translates to:
  /// **'Más antiguos'**
  String get searchSortOldest;

  /// No description provided for @searchSortTitleAsc.
  ///
  /// In es, this message translates to:
  /// **'Alfabético (A–Z)'**
  String get searchSortTitleAsc;

  /// No description provided for @platformFilterPc.
  ///
  /// In es, this message translates to:
  /// **'PC'**
  String get platformFilterPc;

  /// No description provided for @platformFilterPlayStation.
  ///
  /// In es, this message translates to:
  /// **'PlayStation'**
  String get platformFilterPlayStation;

  /// No description provided for @platformFilterXbox.
  ///
  /// In es, this message translates to:
  /// **'Xbox'**
  String get platformFilterXbox;

  /// No description provided for @platformFilterSwitch.
  ///
  /// In es, this message translates to:
  /// **'Nintendo Switch'**
  String get platformFilterSwitch;

  /// No description provided for @catalogAttribution.
  ///
  /// In es, this message translates to:
  /// **'Datos de videojuegos proporcionados por IGDB.com'**
  String get catalogAttribution;

  /// No description provided for @catalogErrorNotConfigured.
  ///
  /// In es, this message translates to:
  /// **'El catálogo de IGDB aún no tiene configuradas sus credenciales en el servidor de Supabase.'**
  String get catalogErrorNotConfigured;

  /// No description provided for @catalogErrorIgdbUnavailable.
  ///
  /// In es, this message translates to:
  /// **'IGDB no está disponible en este momento. Inténtalo de nuevo más tarde.'**
  String get catalogErrorIgdbUnavailable;

  /// No description provided for @catalogErrorGameNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontró la ficha de este videojuego.'**
  String get catalogErrorGameNotFound;

  /// No description provided for @gameDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Ficha del juego'**
  String get gameDetailTitle;

  /// No description provided for @gameDetailDeveloperLabel.
  ///
  /// In es, this message translates to:
  /// **'Desarrolladora'**
  String get gameDetailDeveloperLabel;

  /// No description provided for @gameDetailReleaseDateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha de lanzamiento'**
  String get gameDetailReleaseDateLabel;

  /// No description provided for @gameDetailUnknownValue.
  ///
  /// In es, this message translates to:
  /// **'No disponible'**
  String get gameDetailUnknownValue;

  /// No description provided for @gameDetailPlatformsSection.
  ///
  /// In es, this message translates to:
  /// **'Plataformas'**
  String get gameDetailPlatformsSection;

  /// No description provided for @gameDetailGenresSection.
  ///
  /// In es, this message translates to:
  /// **'Géneros'**
  String get gameDetailGenresSection;

  /// No description provided for @gameDetailSummarySection.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get gameDetailSummarySection;

  /// No description provided for @gameDetailNoSummary.
  ///
  /// In es, this message translates to:
  /// **'Este videojuego todavía no tiene descripción disponible.'**
  String get gameDetailNoSummary;

  /// No description provided for @gameDetailRatingSection.
  ///
  /// In es, this message translates to:
  /// **'Nota media y reseñas'**
  String get gameDetailRatingSection;

  /// No description provided for @gameDetailNoRatings.
  ///
  /// In es, this message translates to:
  /// **'Sin valoraciones todavía'**
  String get gameDetailNoRatings;

  /// No description provided for @gameDetailReviewsEmptySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay reseñas para este videojuego.'**
  String get gameDetailReviewsEmptySubtitle;

  /// No description provided for @profileTitle.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get profileTitle;

  /// No description provided for @profilePlaceholderTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu perfil y tus ajustes'**
  String get profilePlaceholderTitle;

  /// No description provided for @profilePlaceholderSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Desde aquí gestionarás tu cuenta, tus listas públicas y las preferencias de la aplicación.'**
  String get profilePlaceholderSubtitle;

  /// No description provided for @profileGuestTitle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para gestionar tu perfil'**
  String get profileGuestTitle;

  /// No description provided for @profileGuestSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Sin cuenta puedes buscar juegos y leer fichas. Crea una cuenta o inicia sesión para organizar tus listas y reseñar.'**
  String get profileGuestSubtitle;

  /// No description provided for @profileEditButton.
  ///
  /// In es, this message translates to:
  /// **'Editar perfil'**
  String get profileEditButton;

  /// No description provided for @profileCopyUsernameTooltip.
  ///
  /// In es, this message translates to:
  /// **'Copiar @nombre'**
  String get profileCopyUsernameTooltip;

  /// No description provided for @profileUsernameCopiedMessage.
  ///
  /// In es, this message translates to:
  /// **'@{username} copiado al portapapeles.'**
  String profileUsernameCopiedMessage(String username);

  /// No description provided for @profilePublicListsSection.
  ///
  /// In es, this message translates to:
  /// **'Listas públicas'**
  String get profilePublicListsSection;

  /// No description provided for @profilePublicListsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes listas públicas'**
  String get profilePublicListsEmptyTitle;

  /// No description provided for @profilePublicListsEmptySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Haz pública cualquier lista desde «Mi biblioteca» para mostrarla aquí en el orden que elijas.'**
  String get profilePublicListsEmptySubtitle;

  /// No description provided for @editProfileTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar perfil'**
  String get editProfileTitle;

  /// No description provided for @editProfileDisplayNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de perfil'**
  String get editProfileDisplayNameLabel;

  /// No description provided for @editProfileDisplayNameHelper.
  ///
  /// In es, this message translates to:
  /// **'Puede repetirse y cambiarse cuando quieras. Máximo 50 caracteres.'**
  String get editProfileDisplayNameHelper;

  /// No description provided for @editProfileUsernameLabel.
  ///
  /// In es, this message translates to:
  /// **'@nombre'**
  String get editProfileUsernameLabel;

  /// No description provided for @editProfileUsernameHelper.
  ///
  /// In es, this message translates to:
  /// **'Único sin distinguir mayúsculas. Entre 3 y 20 caracteres (letras, números y guion bajo).'**
  String get editProfileUsernameHelper;

  /// No description provided for @editProfileBioLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get editProfileBioLabel;

  /// No description provided for @editProfileBioHelper.
  ///
  /// In es, this message translates to:
  /// **'Cuéntales qué juegas o qué géneros te gustan. Máximo 250 caracteres.'**
  String get editProfileBioHelper;

  /// No description provided for @editProfileBannerSection.
  ///
  /// In es, this message translates to:
  /// **'Banner de perfil'**
  String get editProfileBannerSection;

  /// No description provided for @editProfileChangeBanner.
  ///
  /// In es, this message translates to:
  /// **'Cambiar banner'**
  String get editProfileChangeBanner;

  /// No description provided for @editProfileRemoveBanner.
  ///
  /// In es, this message translates to:
  /// **'Quitar banner'**
  String get editProfileRemoveBanner;

  /// No description provided for @editProfileBannerHelper.
  ///
  /// In es, this message translates to:
  /// **'Se mostrará como fondo de tu tarjeta de perfil. JPG, PNG o WebP de hasta 5 MB.'**
  String get editProfileBannerHelper;

  /// No description provided for @editProfileBannerUpdatedMessage.
  ///
  /// In es, this message translates to:
  /// **'Banner de perfil actualizado.'**
  String get editProfileBannerUpdatedMessage;

  /// No description provided for @editProfileBannerRemovedMessage.
  ///
  /// In es, this message translates to:
  /// **'Banner de perfil eliminado.'**
  String get editProfileBannerRemovedMessage;

  /// No description provided for @imageCropAvatarTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustar foto de perfil'**
  String get imageCropAvatarTitle;

  /// No description provided for @imageCropBannerTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustar banner de perfil'**
  String get imageCropBannerTitle;

  /// No description provided for @imageCropInstructions.
  ///
  /// In es, this message translates to:
  /// **'Arrastra y pellizca (o usa los botones) para encuadrar y redimensionar la imagen.'**
  String get imageCropInstructions;

  /// No description provided for @imageCropZoomInTooltip.
  ///
  /// In es, this message translates to:
  /// **'Acercar imagen'**
  String get imageCropZoomInTooltip;

  /// No description provided for @imageCropZoomOutTooltip.
  ///
  /// In es, this message translates to:
  /// **'Alejar imagen'**
  String get imageCropZoomOutTooltip;

  /// No description provided for @imageCropResetTooltip.
  ///
  /// In es, this message translates to:
  /// **'Restablecer encuadre'**
  String get imageCropResetTooltip;

  /// No description provided for @imageCropRotateTooltip.
  ///
  /// In es, this message translates to:
  /// **'Rotar 90°'**
  String get imageCropRotateTooltip;

  /// No description provided for @imageCropApplyButton.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get imageCropApplyButton;

  /// No description provided for @imageCropErrorLoad.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la imagen seleccionada.'**
  String get imageCropErrorLoad;

  /// No description provided for @editProfileChangePhoto.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto'**
  String get editProfileChangePhoto;

  /// No description provided for @editProfileRemovePhoto.
  ///
  /// In es, this message translates to:
  /// **'Quitar foto'**
  String get editProfileRemovePhoto;

  /// No description provided for @editProfilePhotoHelper.
  ///
  /// In es, this message translates to:
  /// **'JPG, PNG o WebP de hasta 5 MB.'**
  String get editProfilePhotoHelper;

  /// No description provided for @editProfileChooseGallery.
  ///
  /// In es, this message translates to:
  /// **'Elegir de la galería'**
  String get editProfileChooseGallery;

  /// No description provided for @editProfileTakePhoto.
  ///
  /// In es, this message translates to:
  /// **'Hacer una foto'**
  String get editProfileTakePhoto;

  /// No description provided for @editProfileSaveButton.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get editProfileSaveButton;

  /// No description provided for @editProfileSavedMessage.
  ///
  /// In es, this message translates to:
  /// **'Perfil actualizado correctamente.'**
  String get editProfileSavedMessage;

  /// No description provided for @editProfileDiscardDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar cambios?'**
  String get editProfileDiscardDialogTitle;

  /// No description provided for @editProfileDiscardDialogMessage.
  ///
  /// In es, this message translates to:
  /// **'Tienes cambios sin guardar en tu perfil. Si sales ahora se perderán.'**
  String get editProfileDiscardDialogMessage;

  /// No description provided for @editProfileKeepEditing.
  ///
  /// In es, this message translates to:
  /// **'Seguir editando'**
  String get editProfileKeepEditing;

  /// No description provided for @editProfileDiscardConfirm.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get editProfileDiscardConfirm;

  /// No description provided for @usernameStatusChecking.
  ///
  /// In es, this message translates to:
  /// **'Comprobando disponibilidad…'**
  String get usernameStatusChecking;

  /// No description provided for @usernameStatusAvailable.
  ///
  /// In es, this message translates to:
  /// **'@nombre disponible'**
  String get usernameStatusAvailable;

  /// No description provided for @usernameStatusTaken.
  ///
  /// In es, this message translates to:
  /// **'Ese @nombre ya está en uso'**
  String get usernameStatusTaken;

  /// No description provided for @editProfilePhotoUpdatedMessage.
  ///
  /// In es, this message translates to:
  /// **'Foto de perfil actualizada.'**
  String get editProfilePhotoUpdatedMessage;

  /// No description provided for @editProfilePhotoRemovedMessage.
  ///
  /// In es, this message translates to:
  /// **'Foto de perfil eliminada.'**
  String get editProfilePhotoRemovedMessage;

  /// No description provided for @authLoginTitle.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get authLoginTitle;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Accede a tus listas, reseñas y preferencias.'**
  String get authLoginSubtitle;

  /// No description provided for @authLoginButton.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get authLoginButton;

  /// No description provided for @authRegisterTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get authRegisterTitle;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige tu @nombre único y empieza a organizar tus videojuegos.'**
  String get authRegisterSubtitle;

  /// No description provided for @authRegisterButton.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get authRegisterButton;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In es, this message translates to:
  /// **'Recuperar contraseña'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu correo electrónico y te enviaremos un enlace para restablecer tu contraseña.'**
  String get authForgotPasswordSubtitle;

  /// No description provided for @authForgotPasswordButton.
  ///
  /// In es, this message translates to:
  /// **'Enviar enlace'**
  String get authForgotPasswordButton;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In es, this message translates to:
  /// **'¿Has olvidado tu contraseña?'**
  String get authForgotPasswordLink;

  /// No description provided for @authForgotPasswordSuccess.
  ///
  /// In es, this message translates to:
  /// **'Si existe una cuenta con ese correo, recibirás un enlace para restablecer tu contraseña.'**
  String get authForgotPasswordSuccess;

  /// No description provided for @authNoAccountPrompt.
  ///
  /// In es, this message translates to:
  /// **'¿No tienes cuenta?'**
  String get authNoAccountPrompt;

  /// No description provided for @authHasAccountPrompt.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta?'**
  String get authHasAccountPrompt;

  /// No description provided for @authEmailLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get authPasswordLabel;

  /// No description provided for @authPasswordHelper.
  ///
  /// In es, this message translates to:
  /// **'Mínimo 8 caracteres.'**
  String get authPasswordHelper;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authUsernameLabel.
  ///
  /// In es, this message translates to:
  /// **'@nombre'**
  String get authUsernameLabel;

  /// No description provided for @authShowPasswordTooltip.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get authShowPasswordTooltip;

  /// No description provided for @authHidePasswordTooltip.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get authHidePasswordTooltip;

  /// No description provided for @passwordStrengthWeak.
  ///
  /// In es, this message translates to:
  /// **'Seguridad: débil'**
  String get passwordStrengthWeak;

  /// No description provided for @passwordStrengthFair.
  ///
  /// In es, this message translates to:
  /// **'Seguridad: aceptable'**
  String get passwordStrengthFair;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In es, this message translates to:
  /// **'Seguridad: fuerte'**
  String get passwordStrengthStrong;

  /// No description provided for @validationEmailRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu correo electrónico.'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Introduce un correo electrónico válido.'**
  String get validationEmailInvalid;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu contraseña.'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordTooShort.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener al menos 8 caracteres.'**
  String get validationPasswordTooShort;

  /// No description provided for @validationPasswordMismatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden.'**
  String get validationPasswordMismatch;

  /// No description provided for @validationUsernameRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce un @nombre.'**
  String get validationUsernameRequired;

  /// No description provided for @validationUsernameInvalid.
  ///
  /// In es, this message translates to:
  /// **'Debe tener entre 3 y 20 caracteres (solo letras, números y guion bajo).'**
  String get validationUsernameInvalid;

  /// No description provided for @validationDisplayNameTooLong.
  ///
  /// In es, this message translates to:
  /// **'El nombre de perfil no puede superar los 50 caracteres.'**
  String get validationDisplayNameTooLong;

  /// No description provided for @validationBioTooLong.
  ///
  /// In es, this message translates to:
  /// **'La descripción no puede superar los 250 caracteres.'**
  String get validationBioTooLong;

  /// No description provided for @validationAvatarInvalidFormat.
  ///
  /// In es, this message translates to:
  /// **'Formato de imagen no válido. Usa JPG, PNG o WebP.'**
  String get validationAvatarInvalidFormat;

  /// No description provided for @validationAvatarTooLarge.
  ///
  /// In es, this message translates to:
  /// **'La imagen supera el tamaño máximo permitido de 5 MB.'**
  String get validationAvatarTooLarge;

  /// No description provided for @authErrorUsernameTaken.
  ///
  /// In es, this message translates to:
  /// **'Ese @nombre ya está en uso. Prueba con otro.'**
  String get authErrorUsernameTaken;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una cuenta registrada con ese correo electrónico.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico o contraseña incorrectos.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorInvalidPassword.
  ///
  /// In es, this message translates to:
  /// **'La contraseña introducida no es correcta.'**
  String get authErrorInvalidPassword;

  /// No description provided for @authErrorRateLimited.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos seguidos. Espera un momento e inténtalo de nuevo.'**
  String get authErrorRateLimited;

  /// No description provided for @authErrorUnauthenticated.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión ha caducado. Vuelve a iniciar sesión.'**
  String get authErrorUnauthenticated;

  /// No description provided for @authErrorSupabaseNotConfigured.
  ///
  /// In es, this message translates to:
  /// **'Supabase no está configurado. Añade .env.json para usar cuentas.'**
  String get authErrorSupabaseNotConfigured;

  /// No description provided for @authErrorGeneric.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la operación. Inténtalo de nuevo.'**
  String get authErrorGeneric;

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settingsTitle;

  /// No description provided for @settingsOpenTooltip.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get settingsOpenTooltip;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsThemeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get settingsThemeTitle;

  /// No description provided for @settingsThemeDescription.
  ///
  /// In es, this message translates to:
  /// **'La aplicación usa por defecto el tema del dispositivo hasta que elijas uno.'**
  String get settingsThemeDescription;

  /// No description provided for @themeOptionSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeOptionSystem;

  /// No description provided for @themeOptionSystemSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Sigue el ajuste del dispositivo'**
  String get themeOptionSystemSubtitle;

  /// No description provided for @themeOptionLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeOptionLight;

  /// No description provided for @themeOptionLightSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Fondo claro con texto oscuro'**
  String get themeOptionLightSubtitle;

  /// No description provided for @themeOptionDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeOptionDark;

  /// No description provided for @themeOptionDarkSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Fondo oscuro con texto claro'**
  String get themeOptionDarkSubtitle;

  /// No description provided for @settingsAccountSection.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get settingsAccountSection;

  /// No description provided for @settingsActiveAccountLabel.
  ///
  /// In es, this message translates to:
  /// **'Sesión iniciada'**
  String get settingsActiveAccountLabel;

  /// No description provided for @settingsChangePasswordTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar contraseña'**
  String get settingsChangePasswordTitle;

  /// No description provided for @settingsChangePasswordSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Actualiza tu contraseña actual'**
  String get settingsChangePasswordSubtitle;

  /// No description provided for @settingsChangePasswordDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar contraseña'**
  String get settingsChangePasswordDialogTitle;

  /// No description provided for @settingsCurrentPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña actual'**
  String get settingsCurrentPasswordLabel;

  /// No description provided for @settingsNewPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Nueva contraseña'**
  String get settingsNewPasswordLabel;

  /// No description provided for @settingsConfirmNewPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Confirmar nueva contraseña'**
  String get settingsConfirmNewPasswordLabel;

  /// No description provided for @settingsChangePasswordConfirm.
  ///
  /// In es, this message translates to:
  /// **'Guardar contraseña'**
  String get settingsChangePasswordConfirm;

  /// No description provided for @settingsPasswordChangedMessage.
  ///
  /// In es, this message translates to:
  /// **'Contraseña actualizada correctamente.'**
  String get settingsPasswordChangedMessage;

  /// No description provided for @settingsSignOutTitle.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get settingsSignOutTitle;

  /// No description provided for @settingsSignOutSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cierra tu sesión en este dispositivo'**
  String get settingsSignOutSubtitle;

  /// No description provided for @settingsSignOutDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get settingsSignOutDialogTitle;

  /// No description provided for @settingsSignOutDialogMessage.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que quieres cerrar sesión en este dispositivo?'**
  String get settingsSignOutDialogMessage;

  /// No description provided for @settingsSignOutConfirm.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get settingsSignOutConfirm;

  /// No description provided for @settingsSignedOutMessage.
  ///
  /// In es, this message translates to:
  /// **'Has cerrado sesión.'**
  String get settingsSignedOutMessage;

  /// No description provided for @settingsDeleteAccountTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get settingsDeleteAccountTitle;

  /// No description provided for @settingsDeleteAccountSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Borra permanentemente tu cuenta, tu perfil, tu foto y tu banner'**
  String get settingsDeleteAccountSubtitle;

  /// No description provided for @settingsDeleteAccountDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta permanentemente'**
  String get settingsDeleteAccountDialogTitle;

  /// No description provided for @settingsDeleteAccountDialogMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta acción no se puede deshacer y eliminará tu cuenta, tu perfil, tu foto y tu banner. Introduce tu @nombre ({username}), tu contraseña y escribe \"{phrase}\" para confirmar.'**
  String settingsDeleteAccountDialogMessage(String username, String phrase);

  /// No description provided for @settingsDeleteAccountFieldLabel.
  ///
  /// In es, this message translates to:
  /// **'Tu @nombre (@{username})'**
  String settingsDeleteAccountFieldLabel(String username);

  /// No description provided for @settingsDeleteAccountPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Tu contraseña'**
  String get settingsDeleteAccountPasswordLabel;

  /// No description provided for @settingsDeleteAccountPhraseLabel.
  ///
  /// In es, this message translates to:
  /// **'Escribe {phrase}'**
  String settingsDeleteAccountPhraseLabel(String phrase);

  /// No description provided for @settingsDeleteAccountPhraseValue.
  ///
  /// In es, this message translates to:
  /// **'ELIMINAR MI CUENTA'**
  String get settingsDeleteAccountPhraseValue;

  /// No description provided for @settingsDeleteAccountConfirm.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get settingsDeleteAccountConfirm;

  /// No description provided for @settingsAccountDeletedMessage.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta y tus datos han sido eliminados.'**
  String get settingsAccountDeletedMessage;

  /// No description provided for @actionCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get actionCancel;

  /// No description provided for @stateLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando…'**
  String get stateLoading;

  /// No description provided for @stateEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'No hay nada por aquí todavía'**
  String get stateEmptyTitle;

  /// No description provided for @stateEmptySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cuando haya contenido disponible aparecerá en esta pantalla.'**
  String get stateEmptySubtitle;

  /// No description provided for @stateErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'Ha ocurrido un error'**
  String get stateErrorTitle;

  /// No description provided for @stateErrorSubtitle.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido completar la operación. Inténtalo de nuevo.'**
  String get stateErrorSubtitle;

  /// No description provided for @stateOfflineTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión a internet'**
  String get stateOfflineTitle;

  /// No description provided for @stateOfflineSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Comprueba tu conexión e inténtalo de nuevo.'**
  String get stateOfflineSubtitle;

  /// No description provided for @actionRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get actionRetry;

  /// No description provided for @supabaseMissingConfigTitle.
  ///
  /// In es, this message translates to:
  /// **'Supabase no está configurado'**
  String get supabaseMissingConfigTitle;

  /// No description provided for @supabaseMissingConfigMessage.
  ///
  /// In es, this message translates to:
  /// **'Faltan las variables de entorno: {missingKeys}. Arranca la app con --dart-define-from-file=.env.json usando env.example.json como plantilla.'**
  String supabaseMissingConfigMessage(String missingKeys);

  /// No description provided for @supabaseInvalidConfigTitle.
  ///
  /// In es, this message translates to:
  /// **'Configuración de Supabase no válida'**
  String get supabaseInvalidConfigTitle;

  /// No description provided for @supabaseInvalidConfigMessage.
  ///
  /// In es, this message translates to:
  /// **'Revisa el valor de SUPABASE_URL en .env.json: debe ser una URL válida con https://.'**
  String get supabaseInvalidConfigMessage;

  /// No description provided for @supabaseInitErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No se pudo inicializar Supabase'**
  String get supabaseInitErrorTitle;

  /// No description provided for @supabaseInitErrorMessage.
  ///
  /// In es, this message translates to:
  /// **'Comprueba las credenciales en .env.json y tu conexión a internet.'**
  String get supabaseInitErrorMessage;

  /// No description provided for @supabaseStatusSection.
  ///
  /// In es, this message translates to:
  /// **'Conexión'**
  String get supabaseStatusSection;

  /// No description provided for @supabaseStatusConnected.
  ///
  /// In es, this message translates to:
  /// **'Supabase configurado correctamente'**
  String get supabaseStatusConnected;

  /// No description provided for @searchFiltersButton.
  ///
  /// In es, this message translates to:
  /// **'Filtros'**
  String get searchFiltersButton;

  /// No description provided for @searchFiltersSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Filtros de contenido'**
  String get searchFiltersSheetTitle;

  /// No description provided for @searchFiltersReset.
  ///
  /// In es, this message translates to:
  /// **'Restablecer'**
  String get searchFiltersReset;

  /// No description provided for @searchFilterIncludeDlcsTitle.
  ///
  /// In es, this message translates to:
  /// **'Incluir DLCs y expansiones'**
  String get searchFilterIncludeDlcsTitle;

  /// No description provided for @searchFilterIncludeDlcsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Muestra contenido descargable y expansiones oficiales.'**
  String get searchFilterIncludeDlcsSubtitle;

  /// No description provided for @searchFilterIncludeModsTitle.
  ///
  /// In es, this message translates to:
  /// **'Incluir Mods'**
  String get searchFilterIncludeModsTitle;

  /// No description provided for @searchFilterIncludeModsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Muestra modificaciones creadas por la comunidad.'**
  String get searchFilterIncludeModsSubtitle;

  /// No description provided for @searchFilterIncludeFangamesTitle.
  ///
  /// In es, this message translates to:
  /// **'Incluir Fan games'**
  String get searchFilterIncludeFangamesTitle;

  /// No description provided for @searchFilterIncludeFangamesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Muestra juegos hechos por fans y versiones no oficiales etiquetadas en IGDB.'**
  String get searchFilterIncludeFangamesSubtitle;

  /// No description provided for @listsErrorDuplicateName.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes una lista con ese nombre.'**
  String get listsErrorDuplicateName;

  /// No description provided for @listsErrorFixedProtected.
  ///
  /// In es, this message translates to:
  /// **'Las listas fijas no se pueden renombrar ni eliminar.'**
  String get listsErrorFixedProtected;

  /// No description provided for @listsErrorExclusiveConflict.
  ///
  /// In es, this message translates to:
  /// **'Un juego solo puede estar a la vez en Backlog, Jugando o Terminados.'**
  String get listsErrorExclusiveConflict;

  /// No description provided for @listsErrorNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se ha encontrado la lista solicitada.'**
  String get listsErrorNotFound;

  /// No description provided for @listsErrorOfflineWrite.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión a internet. No se han guardado los cambios.'**
  String get listsErrorOfflineWrite;

  /// No description provided for @listsGuestTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu biblioteca de videojuegos'**
  String get listsGuestTitle;

  /// No description provided for @listsGuestSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para organizar tus juegos en Backlog, Jugando, Terminados, Favoritos y tus listas personalizadas.'**
  String get listsGuestSubtitle;

  /// No description provided for @listsOfflineBanner.
  ///
  /// In es, this message translates to:
  /// **'Mostrando tu biblioteca guardada sin conexión. Para hacer cambios necesitas internet.'**
  String get listsOfflineBanner;

  /// No description provided for @listsCreateButton.
  ///
  /// In es, this message translates to:
  /// **'Nueva lista'**
  String get listsCreateButton;

  /// No description provided for @listsCreateDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear lista'**
  String get listsCreateDialogTitle;

  /// No description provided for @listsRenameDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Renombrar lista'**
  String get listsRenameDialogTitle;

  /// No description provided for @listsNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la lista'**
  String get listsNameLabel;

  /// No description provided for @listsNameHint.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo: Must-play'**
  String get listsNameHint;

  /// No description provided for @listsNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre para la lista.'**
  String get listsNameRequired;

  /// No description provided for @listsNameTooLong.
  ///
  /// In es, this message translates to:
  /// **'Máximo 60 caracteres.'**
  String get listsNameTooLong;

  /// No description provided for @listsVisibilityPublicLabel.
  ///
  /// In es, this message translates to:
  /// **'Lista pública'**
  String get listsVisibilityPublicLabel;

  /// No description provided for @listsVisibilityPublicSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Visible en tu perfil en el orden que elijas.'**
  String get listsVisibilityPublicSubtitle;

  /// No description provided for @listsVisibilityPublicBadge.
  ///
  /// In es, this message translates to:
  /// **'Pública'**
  String get listsVisibilityPublicBadge;

  /// No description provided for @listsVisibilityPrivateBadge.
  ///
  /// In es, this message translates to:
  /// **'Privada'**
  String get listsVisibilityPrivateBadge;

  /// No description provided for @listsMakePublicAction.
  ///
  /// In es, this message translates to:
  /// **'Hacer pública'**
  String get listsMakePublicAction;

  /// No description provided for @listsMakePrivateAction.
  ///
  /// In es, this message translates to:
  /// **'Hacer privada'**
  String get listsMakePrivateAction;

  /// No description provided for @listsRenameAction.
  ///
  /// In es, this message translates to:
  /// **'Renombrar'**
  String get listsRenameAction;

  /// No description provided for @listsDeleteAction.
  ///
  /// In es, this message translates to:
  /// **'Eliminar lista'**
  String get listsDeleteAction;

  /// No description provided for @listsDeleteDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar lista'**
  String get listsDeleteDialogTitle;

  /// No description provided for @listsDeleteDialogMessage.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que quieres eliminar «{name}»? Los juegos se quitarán de esta lista, pero no de tus demás listas.'**
  String listsDeleteDialogMessage(String name);

  /// No description provided for @listsDeletedMessage.
  ///
  /// In es, this message translates to:
  /// **'Lista eliminada.'**
  String get listsDeletedMessage;

  /// No description provided for @listsCreatedMessage.
  ///
  /// In es, this message translates to:
  /// **'Lista creada.'**
  String get listsCreatedMessage;

  /// No description provided for @listsRenamedMessage.
  ///
  /// In es, this message translates to:
  /// **'Lista renombrada.'**
  String get listsRenamedMessage;

  /// No description provided for @listsVisibilityUpdatedMessage.
  ///
  /// In es, this message translates to:
  /// **'Privacidad de la lista actualizada.'**
  String get listsVisibilityUpdatedMessage;

  /// No description provided for @listsReorderHint.
  ///
  /// In es, this message translates to:
  /// **'Mantén pulsado y arrastra para cambiar el orden (también en tu perfil).'**
  String get listsReorderHint;

  /// No description provided for @listsReorderToggleTooltip.
  ///
  /// In es, this message translates to:
  /// **'Reordenar listas'**
  String get listsReorderToggleTooltip;

  /// No description provided for @listsReorderDoneButton.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get listsReorderDoneButton;

  /// No description provided for @listsGamesCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin juegos} =1{1 juego} other{{count} juegos}}'**
  String listsGamesCount(int count);

  /// No description provided for @listsFixedKindBacklog.
  ///
  /// In es, this message translates to:
  /// **'Backlog'**
  String get listsFixedKindBacklog;

  /// No description provided for @listsFixedKindPlaying.
  ///
  /// In es, this message translates to:
  /// **'Jugando'**
  String get listsFixedKindPlaying;

  /// No description provided for @listsFixedKindFinished.
  ///
  /// In es, this message translates to:
  /// **'Terminados'**
  String get listsFixedKindFinished;

  /// No description provided for @listsFixedKindFavorites.
  ///
  /// In es, this message translates to:
  /// **'Favoritos'**
  String get listsFixedKindFavorites;

  /// No description provided for @listsDetailEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Esta lista está vacía'**
  String get listsDetailEmptyTitle;

  /// No description provided for @listsDetailEmptySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Busca videojuegos en el catálogo y añádelos a esta lista desde su ficha.'**
  String get listsDetailEmptySubtitle;

  /// No description provided for @listsDetailGoToSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar juegos'**
  String get listsDetailGoToSearch;

  /// No description provided for @listsEntryRemoveAction.
  ///
  /// In es, this message translates to:
  /// **'Quitar de esta lista'**
  String get listsEntryRemoveAction;

  /// No description provided for @listsEntryMoveAction.
  ///
  /// In es, this message translates to:
  /// **'Mover a otra lista'**
  String get listsEntryMoveAction;

  /// No description provided for @listsEntryRemovedMessage.
  ///
  /// In es, this message translates to:
  /// **'Juego quitado de «{listName}».'**
  String listsEntryRemovedMessage(String listName);

  /// No description provided for @listsEntryAddedMessage.
  ///
  /// In es, this message translates to:
  /// **'Añadido a «{listName}».'**
  String listsEntryAddedMessage(String listName);

  /// No description provided for @listsEntryMovedMessage.
  ///
  /// In es, this message translates to:
  /// **'Movido de «{fromList}» a «{toList}».'**
  String listsEntryMovedMessage(String fromList, String toList);

  /// No description provided for @gameDetailAddToListsButton.
  ///
  /// In es, this message translates to:
  /// **'Añadir a listas'**
  String get gameDetailAddToListsButton;

  /// No description provided for @gameDetailManageListsButton.
  ///
  /// In es, this message translates to:
  /// **'En tus listas ({count})'**
  String gameDetailManageListsButton(int count);

  /// No description provided for @gameDetailListsSignInTitle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para guardar juegos'**
  String get gameDetailListsSignInTitle;

  /// No description provided for @gameDetailListsSignInSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Necesitas una cuenta para añadir videojuegos a tus listas.'**
  String get gameDetailListsSignInSubtitle;

  /// No description provided for @gameDetailListsSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Guardar en listas'**
  String get gameDetailListsSheetTitle;

  /// No description provided for @gameDetailListsExclusiveSection.
  ///
  /// In es, this message translates to:
  /// **'Estado (solo una a la vez)'**
  String get gameDetailListsExclusiveSection;

  /// No description provided for @gameDetailListsExclusiveHelper.
  ///
  /// In es, this message translates to:
  /// **'Un juego solo puede estar en Backlog, Jugando o Terminados. Al elegir otra se moverá automáticamente.'**
  String get gameDetailListsExclusiveHelper;

  /// No description provided for @gameDetailListsOtherSection.
  ///
  /// In es, this message translates to:
  /// **'Favoritos y personalizadas'**
  String get gameDetailListsOtherSection;

  /// No description provided for @gameDetailListsNoExclusive.
  ///
  /// In es, this message translates to:
  /// **'Sin estado'**
  String get gameDetailListsNoExclusive;

  /// No description provided for @profilePublicListsManageButton.
  ///
  /// In es, this message translates to:
  /// **'Gestionar en Mi biblioteca'**
  String get profilePublicListsManageButton;

  /// No description provided for @commonCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get commonSave;

  /// No description provided for @commonRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get commonRetry;

  /// No description provided for @reviewsErrorGameNotFinished.
  ///
  /// In es, this message translates to:
  /// **'Solo puedes publicar una reseña si el juego está en tu lista Terminados.'**
  String get reviewsErrorGameNotFinished;

  /// No description provided for @reviewsErrorInvalidRating.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una puntuación entre 1 y 5 estrellas (con medias).'**
  String get reviewsErrorInvalidRating;

  /// No description provided for @reviewsErrorBodyTooLong.
  ///
  /// In es, this message translates to:
  /// **'La reseña no puede superar los 5000 caracteres.'**
  String get reviewsErrorBodyTooLong;

  /// No description provided for @reviewsErrorDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes una reseña para este videojuego. Puedes editarla.'**
  String get reviewsErrorDuplicate;

  /// No description provided for @reviewsErrorNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se ha encontrado la reseña.'**
  String get reviewsErrorNotFound;

  /// No description provided for @moderationErrorAlreadyReported.
  ///
  /// In es, this message translates to:
  /// **'Ya has denunciado este contenido anteriormente.'**
  String get moderationErrorAlreadyReported;

  /// No description provided for @moderationErrorCannotReportOwn.
  ///
  /// In es, this message translates to:
  /// **'No puedes denunciar tu propio contenido.'**
  String get moderationErrorCannotReportOwn;

  /// No description provided for @moderationErrorCannotBlockSelf.
  ///
  /// In es, this message translates to:
  /// **'No puedes bloquearte a ti mismo.'**
  String get moderationErrorCannotBlockSelf;

  /// No description provided for @moderationErrorInvalidReason.
  ///
  /// In es, this message translates to:
  /// **'Indica un motivo válido para la denuncia.'**
  String get moderationErrorInvalidReason;

  /// No description provided for @reviewsCountLabel.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin reseñas} =1{1 reseña} other{{count} reseñas}}'**
  String reviewsCountLabel(int count);

  /// No description provided for @reviewsWriteButton.
  ///
  /// In es, this message translates to:
  /// **'Escribir reseña'**
  String get reviewsWriteButton;

  /// No description provided for @reviewsEditMyReviewButton.
  ///
  /// In es, this message translates to:
  /// **'Editar mi reseña'**
  String get reviewsEditMyReviewButton;

  /// No description provided for @reviewsSignInToReview.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para escribir una reseña.'**
  String get reviewsSignInToReview;

  /// No description provided for @reviewsRequiresFinishedHint.
  ///
  /// In es, this message translates to:
  /// **'Añade este juego a «Terminados» para poder reseñarlo.'**
  String get reviewsRequiresFinishedHint;

  /// No description provided for @reviewsEditorCreateTitle.
  ///
  /// In es, this message translates to:
  /// **'Escribir reseña'**
  String get reviewsEditorCreateTitle;

  /// No description provided for @reviewsEditorEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar reseña'**
  String get reviewsEditorEditTitle;

  /// No description provided for @reviewsRatingLabel.
  ///
  /// In es, this message translates to:
  /// **'Tu puntuación (obligatoria)'**
  String get reviewsRatingLabel;

  /// No description provided for @reviewsRatingValue.
  ///
  /// In es, this message translates to:
  /// **'{rating} / 5'**
  String reviewsRatingValue(String rating);

  /// No description provided for @reviewsBodyLabel.
  ///
  /// In es, this message translates to:
  /// **'Reseña (opcional)'**
  String get reviewsBodyLabel;

  /// No description provided for @reviewsBodyHint.
  ///
  /// In es, this message translates to:
  /// **'Comparte tu opinión sobre este videojuego…'**
  String get reviewsBodyHint;

  /// No description provided for @reviewsSpoilersSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Aviso de spoilers (obligatorio)'**
  String get reviewsSpoilersSectionTitle;

  /// No description provided for @reviewsSpoilersContainsOption.
  ///
  /// In es, this message translates to:
  /// **'Contiene spoilers'**
  String get reviewsSpoilersContainsOption;

  /// No description provided for @reviewsSpoilersFreeOption.
  ///
  /// In es, this message translates to:
  /// **'Spoiler-free'**
  String get reviewsSpoilersFreeOption;

  /// No description provided for @reviewsSpoilersRequiredError.
  ///
  /// In es, this message translates to:
  /// **'Debes indicar si la reseña contiene spoilers o es spoiler-free.'**
  String get reviewsSpoilersRequiredError;

  /// No description provided for @reviewsPublishButton.
  ///
  /// In es, this message translates to:
  /// **'Publicar reseña'**
  String get reviewsPublishButton;

  /// No description provided for @reviewsUpdateButton.
  ///
  /// In es, this message translates to:
  /// **'Guardar reseña'**
  String get reviewsUpdateButton;

  /// No description provided for @reviewsDeleteButton.
  ///
  /// In es, this message translates to:
  /// **'Eliminar reseña'**
  String get reviewsDeleteButton;

  /// No description provided for @reviewsDeleteDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar reseña'**
  String get reviewsDeleteDialogTitle;

  /// No description provided for @reviewsDeleteDialogMessage.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que quieres eliminar tu reseña? Esta acción no se puede deshacer.'**
  String get reviewsDeleteDialogMessage;

  /// No description provided for @reviewsPublishedMessage.
  ///
  /// In es, this message translates to:
  /// **'Reseña publicada.'**
  String get reviewsPublishedMessage;

  /// No description provided for @reviewsUpdatedMessage.
  ///
  /// In es, this message translates to:
  /// **'Reseña actualizada.'**
  String get reviewsUpdatedMessage;

  /// No description provided for @reviewsDeletedMessage.
  ///
  /// In es, this message translates to:
  /// **'Reseña eliminada.'**
  String get reviewsDeletedMessage;

  /// No description provided for @reviewsSpoilerBadge.
  ///
  /// In es, this message translates to:
  /// **'Contiene spoilers'**
  String get reviewsSpoilerBadge;

  /// No description provided for @reviewsSpoilerFreeBadge.
  ///
  /// In es, this message translates to:
  /// **'Spoiler-free'**
  String get reviewsSpoilerFreeBadge;

  /// No description provided for @reviewsSpoilerHiddenTitle.
  ///
  /// In es, this message translates to:
  /// **'Esta reseña contiene spoilers'**
  String get reviewsSpoilerHiddenTitle;

  /// No description provided for @reviewsSpoilerRevealButton.
  ///
  /// In es, this message translates to:
  /// **'Mostrar reseña'**
  String get reviewsSpoilerRevealButton;

  /// No description provided for @reviewsSpoilerHideButton.
  ///
  /// In es, this message translates to:
  /// **'Ocultar spoilers'**
  String get reviewsSpoilerHideButton;

  /// No description provided for @reviewsEditedBadge.
  ///
  /// In es, this message translates to:
  /// **'Editada'**
  String get reviewsEditedBadge;

  /// No description provided for @reviewsYourReviewBadge.
  ///
  /// In es, this message translates to:
  /// **'Tu reseña'**
  String get reviewsYourReviewBadge;

  /// No description provided for @moderationReportReviewAction.
  ///
  /// In es, this message translates to:
  /// **'Denunciar reseña'**
  String get moderationReportReviewAction;

  /// No description provided for @moderationReportProfileAction.
  ///
  /// In es, this message translates to:
  /// **'Denunciar perfil'**
  String get moderationReportProfileAction;

  /// No description provided for @moderationBlockUserAction.
  ///
  /// In es, this message translates to:
  /// **'Bloquear usuario'**
  String get moderationBlockUserAction;

  /// No description provided for @moderationUnblockUserAction.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear'**
  String get moderationUnblockUserAction;

  /// No description provided for @moderationReportDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Denunciar contenido'**
  String get moderationReportDialogTitle;

  /// No description provided for @moderationReportDialogSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Indica el motivo por el que denuncias {target}. Nuestro equipo lo revisará.'**
  String moderationReportDialogSubtitle(String target);

  /// No description provided for @moderationReasonSpam.
  ///
  /// In es, this message translates to:
  /// **'Spam o publicidad'**
  String get moderationReasonSpam;

  /// No description provided for @moderationReasonHarassment.
  ///
  /// In es, this message translates to:
  /// **'Acoso o discurso de odio'**
  String get moderationReasonHarassment;

  /// No description provided for @moderationReasonUnmarkedSpoilers.
  ///
  /// In es, this message translates to:
  /// **'Spoilers sin marcar'**
  String get moderationReasonUnmarkedSpoilers;

  /// No description provided for @moderationReasonInappropriate.
  ///
  /// In es, this message translates to:
  /// **'Contenido inapropiado'**
  String get moderationReasonInappropriate;

  /// No description provided for @moderationReasonOther.
  ///
  /// In es, this message translates to:
  /// **'Otro motivo'**
  String get moderationReasonOther;

  /// No description provided for @moderationReasonDetailsLabel.
  ///
  /// In es, this message translates to:
  /// **'Detalles adicionales (opcional)'**
  String get moderationReasonDetailsLabel;

  /// No description provided for @moderationReasonDetailsHint.
  ///
  /// In es, this message translates to:
  /// **'Añade contexto si lo consideras útil…'**
  String get moderationReasonDetailsHint;

  /// No description provided for @moderationReportSubmitButton.
  ///
  /// In es, this message translates to:
  /// **'Enviar denuncia'**
  String get moderationReportSubmitButton;

  /// No description provided for @moderationReportSentMessage.
  ///
  /// In es, this message translates to:
  /// **'Denuncia enviada. Gracias por ayudarnos a cuidar la comunidad.'**
  String get moderationReportSentMessage;

  /// No description provided for @moderationBlockDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Bloquear a @{username}'**
  String moderationBlockDialogTitle(String username);

  /// No description provided for @moderationBlockDialogMessage.
  ///
  /// In es, this message translates to:
  /// **'Dejaréis de veros los perfiles, las listas públicas y las reseñas mutuamente. Podrás desbloquear a este usuario desde Ajustes.'**
  String get moderationBlockDialogMessage;

  /// No description provided for @moderationBlockConfirmButton.
  ///
  /// In es, this message translates to:
  /// **'Bloquear'**
  String get moderationBlockConfirmButton;

  /// No description provided for @moderationBlockedMessage.
  ///
  /// In es, this message translates to:
  /// **'Has bloqueado a @{username}.'**
  String moderationBlockedMessage(String username);

  /// No description provided for @moderationUnblockedMessage.
  ///
  /// In es, this message translates to:
  /// **'Has desbloqueado a @{username}.'**
  String moderationUnblockedMessage(String username);

  /// No description provided for @settingsBlockedUsersTitle.
  ///
  /// In es, this message translates to:
  /// **'Usuarios bloqueados'**
  String get settingsBlockedUsersTitle;

  /// No description provided for @settingsBlockedUsersSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Consulta y desbloquea cuentas bloqueadas'**
  String get settingsBlockedUsersSubtitle;

  /// No description provided for @blockedUsersTitle.
  ///
  /// In es, this message translates to:
  /// **'Usuarios bloqueados'**
  String get blockedUsersTitle;

  /// No description provided for @blockedUsersEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'No tienes usuarios bloqueados'**
  String get blockedUsersEmptyTitle;

  /// No description provided for @blockedUsersEmptySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cuando bloquees a alguien desde una reseña o perfil, aparecerá aquí para poder desbloquearlo si cambias de opinión.'**
  String get blockedUsersEmptySubtitle;

  /// No description provided for @publicProfileTitle.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get publicProfileTitle;

  /// No description provided for @publicProfileNotFoundTitle.
  ///
  /// In es, this message translates to:
  /// **'Perfil no disponible'**
  String get publicProfileNotFoundTitle;

  /// No description provided for @publicProfileNotFoundSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Este perfil no existe o ya no es visible para tu cuenta.'**
  String get publicProfileNotFoundSubtitle;

  /// No description provided for @settingsFeedbackSection.
  ///
  /// In es, this message translates to:
  /// **'Feedback'**
  String get settingsFeedbackSection;

  /// No description provided for @settingsSendFeedbackTitle.
  ///
  /// In es, this message translates to:
  /// **'Enviar feedback'**
  String get settingsSendFeedbackTitle;

  /// No description provided for @settingsSendFeedbackSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Reporta un error o propón una mejora'**
  String get settingsSendFeedbackSubtitle;

  /// No description provided for @feedbackTitle.
  ///
  /// In es, this message translates to:
  /// **'Enviar feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackGuestTitle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para enviar feedback'**
  String get feedbackGuestTitle;

  /// No description provided for @feedbackGuestSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Necesitas iniciar sesión para reportar un error o enviar una sugerencia.'**
  String get feedbackGuestSubtitle;

  /// No description provided for @feedbackTypeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tipo de mensaje'**
  String get feedbackTypeLabel;

  /// No description provided for @feedbackTypeBug.
  ///
  /// In es, this message translates to:
  /// **'Bug / Error'**
  String get feedbackTypeBug;

  /// No description provided for @feedbackTypeSuggestion.
  ///
  /// In es, this message translates to:
  /// **'Sugerencia'**
  String get feedbackTypeSuggestion;

  /// No description provided for @feedbackDescriptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get feedbackDescriptionLabel;

  /// No description provided for @feedbackDescriptionHint.
  ///
  /// In es, this message translates to:
  /// **'Cuéntanos qué ha ocurrido o qué mejora te gustaría ver…'**
  String get feedbackDescriptionHint;

  /// No description provided for @feedbackDescriptionRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe una descripción antes de enviar.'**
  String get feedbackDescriptionRequired;

  /// No description provided for @feedbackDescriptionTooLong.
  ///
  /// In es, this message translates to:
  /// **'Máximo 2000 caracteres.'**
  String get feedbackDescriptionTooLong;

  /// No description provided for @feedbackMetadataNoticeTitle.
  ///
  /// In es, this message translates to:
  /// **'Datos técnicos que se adjuntarán'**
  String get feedbackMetadataNoticeTitle;

  /// No description provided for @feedbackMetadataNoticeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Para ayudarnos a diagnosticar problemas, al enviar este formulario se adjuntarán automáticamente los siguientes datos:'**
  String get feedbackMetadataNoticeSubtitle;

  /// No description provided for @feedbackMetadataAppVersionLabel.
  ///
  /// In es, this message translates to:
  /// **'Versión de la app'**
  String get feedbackMetadataAppVersionLabel;

  /// No description provided for @feedbackMetadataOsLabel.
  ///
  /// In es, this message translates to:
  /// **'Sistema operativo'**
  String get feedbackMetadataOsLabel;

  /// No description provided for @feedbackMetadataDeviceLabel.
  ///
  /// In es, this message translates to:
  /// **'Modelo del dispositivo'**
  String get feedbackMetadataDeviceLabel;

  /// No description provided for @feedbackMetadataLoading.
  ///
  /// In es, this message translates to:
  /// **'Obteniendo datos del dispositivo…'**
  String get feedbackMetadataLoading;

  /// No description provided for @feedbackSubmitButton.
  ///
  /// In es, this message translates to:
  /// **'Enviar feedback'**
  String get feedbackSubmitButton;

  /// No description provided for @feedbackSentTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Feedback enviado!'**
  String get feedbackSentTitle;

  /// No description provided for @feedbackSentMessage.
  ///
  /// In es, this message translates to:
  /// **'Hemos recibido tu mensaje correctamente. ¡Gracias por ayudarnos a mejorar Backlog Project!'**
  String get feedbackSentMessage;

  /// No description provided for @feedbackSendAnotherButton.
  ///
  /// In es, this message translates to:
  /// **'Enviar otro mensaje'**
  String get feedbackSendAnotherButton;

  /// No description provided for @feedbackErrorDailyLimit.
  ///
  /// In es, this message translates to:
  /// **'Has alcanzado el límite de 5 envíos de feedback en las últimas 24 horas. Inténtalo más tarde.'**
  String get feedbackErrorDailyLimit;

  /// No description provided for @feedbackErrorNotConfigured.
  ///
  /// In es, this message translates to:
  /// **'El envío de feedback por correo todavía no está configurado en el servidor.'**
  String get feedbackErrorNotConfigured;

  /// No description provided for @feedbackErrorDeliveryFailed.
  ///
  /// In es, this message translates to:
  /// **'No hemos podido enviar tu feedback en este momento. Inténtalo de nuevo más tarde.'**
  String get feedbackErrorDeliveryFailed;

  /// No description provided for @registerConsentLabel.
  ///
  /// In es, this message translates to:
  /// **'He leído y acepto la Política de privacidad y las normas de la comunidad.'**
  String get registerConsentLabel;

  /// No description provided for @registerConsentViewPolicy.
  ///
  /// In es, this message translates to:
  /// **'Leer política de privacidad y normas'**
  String get registerConsentViewPolicy;

  /// No description provided for @registerConsentRequiredError.
  ///
  /// In es, this message translates to:
  /// **'Debes aceptar la política de privacidad para crear una cuenta.'**
  String get registerConsentRequiredError;

  /// No description provided for @settingsLegalSection.
  ///
  /// In es, this message translates to:
  /// **'Privacidad y legal'**
  String get settingsLegalSection;

  /// No description provided for @settingsPrivacyPolicyTitle.
  ///
  /// In es, this message translates to:
  /// **'Privacidad y normas de uso'**
  String get settingsPrivacyPolicyTitle;

  /// No description provided for @settingsPrivacyPolicySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo tratamos tus datos y tus derechos RGPD'**
  String get settingsPrivacyPolicySubtitle;

  /// No description provided for @settingsExportDataTitle.
  ///
  /// In es, this message translates to:
  /// **'Exportar mis datos (RGPD)'**
  String get settingsExportDataTitle;

  /// No description provided for @settingsExportDataSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Descarga o comparte una copia en JSON de tu cuenta'**
  String get settingsExportDataSubtitle;

  /// No description provided for @exportDataDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Tus datos exportados'**
  String get exportDataDialogTitle;

  /// No description provided for @exportDataDialogSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Incluye tu perfil, listas, juegos guardados, reseñas, usuarios bloqueados y feedback enviado.'**
  String get exportDataDialogSubtitle;

  /// No description provided for @exportDataShareButton.
  ///
  /// In es, this message translates to:
  /// **'Guardar / Compartir JSON'**
  String get exportDataShareButton;

  /// No description provided for @exportDataCopyButton.
  ///
  /// In es, this message translates to:
  /// **'Copiar JSON'**
  String get exportDataCopyButton;

  /// No description provided for @exportDataCopiedMessage.
  ///
  /// In es, this message translates to:
  /// **'Datos JSON copiados al portapapeles.'**
  String get exportDataCopiedMessage;

  /// No description provided for @exportDataErrorMessage.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron exportar tus datos en este momento.'**
  String get exportDataErrorMessage;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In es, this message translates to:
  /// **'Privacidad y normas'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyPolicyDataTitle.
  ///
  /// In es, this message translates to:
  /// **'1. Datos que guardamos'**
  String get privacyPolicyDataTitle;

  /// No description provided for @privacyPolicyDataBody.
  ///
  /// In es, this message translates to:
  /// **'Solo almacenamos los datos necesarios para ofrecerte el servicio: correo electrónico, @nombre, nombre visible, descripción, avatar y banner opcionales, tus listas y videojuegos guardados, tus reseñas, bloqueos y el feedback que envíes.'**
  String get privacyPolicyDataBody;

  /// No description provided for @privacyPolicySecurityTitle.
  ///
  /// In es, this message translates to:
  /// **'2. Uso y seguridad'**
  String get privacyPolicySecurityTitle;

  /// No description provided for @privacyPolicySecurityBody.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas se almacenan con hash seguro, toda comunicación usa HTTPS y las tablas están protegidas con Row Level Security. No vendemos tus datos ni mostramos publicidad personalizada.'**
  String get privacyPolicySecurityBody;

  /// No description provided for @privacyPolicyRightsTitle.
  ///
  /// In es, this message translates to:
  /// **'3. Tus derechos (RGPD)'**
  String get privacyPolicyRightsTitle;

  /// No description provided for @privacyPolicyRightsBody.
  ///
  /// In es, this message translates to:
  /// **'Puedes consultar tu información, exportar una copia completa en formato JSON desde Ajustes → Exportar mis datos y eliminar permanentemente tu cuenta y todos tus datos desde Ajustes → Eliminar cuenta.'**
  String get privacyPolicyRightsBody;

  /// No description provided for @privacyPolicyCommunityTitle.
  ///
  /// In es, this message translates to:
  /// **'4. Normas de la comunidad'**
  String get privacyPolicyCommunityTitle;

  /// No description provided for @privacyPolicyCommunityBody.
  ///
  /// In es, this message translates to:
  /// **'Las reseñas son públicas y deben ser respetuosas. Es obligatorio indicar si contienen spoilers. Puedes denunciar reseñas o perfiles inapropiados y bloquear usuarios para ocultar mutuamente vuestro contenido.'**
  String get privacyPolicyCommunityBody;

  /// No description provided for @librarySummaryUniqueGames.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{0 juegos} =1{1 juego} other{{count} juegos}}'**
  String librarySummaryUniqueGames(int count);

  /// No description provided for @librarySummaryPlaying.
  ///
  /// In es, this message translates to:
  /// **'Jugando: {count}'**
  String librarySummaryPlaying(int count);

  /// No description provided for @librarySummaryFinished.
  ///
  /// In es, this message translates to:
  /// **'Terminados: {count}'**
  String librarySummaryFinished(int count);

  /// No description provided for @listsOfflineBannerWithDate.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión: mostrando copia local ({date}).'**
  String listsOfflineBannerWithDate(String date);

  /// No description provided for @listsDetailSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Filtrar juegos en esta lista…'**
  String get listsDetailSearchHint;

  /// No description provided for @listsDetailClearSearchTooltip.
  ///
  /// In es, this message translates to:
  /// **'Limpiar filtro'**
  String get listsDetailClearSearchTooltip;

  /// No description provided for @listsDetailNoFilterMatchesTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin coincidencias'**
  String get listsDetailNoFilterMatchesTitle;

  /// No description provided for @listsDetailNoFilterMatchesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ningún juego de esta lista coincide con «{query}».'**
  String listsDetailNoFilterMatchesSubtitle(String query);

  /// No description provided for @listsDetailSortTooltip.
  ///
  /// In es, this message translates to:
  /// **'Ordenar juegos'**
  String get listsDetailSortTooltip;

  /// No description provided for @listsDetailSortAddedNewest.
  ///
  /// In es, this message translates to:
  /// **'Recién añadidos'**
  String get listsDetailSortAddedNewest;

  /// No description provided for @listsDetailSortTitleAsc.
  ///
  /// In es, this message translates to:
  /// **'Título (A–Z)'**
  String get listsDetailSortTitleAsc;

  /// No description provided for @listsDetailSortTitleDesc.
  ///
  /// In es, this message translates to:
  /// **'Título (Z–A)'**
  String get listsDetailSortTitleDesc;

  /// No description provided for @listsDetailSortReleaseDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha de lanzamiento'**
  String get listsDetailSortReleaseDate;

  /// No description provided for @listsDetailViewGridTooltip.
  ///
  /// In es, this message translates to:
  /// **'Ver en cuadrícula'**
  String get listsDetailViewGridTooltip;

  /// No description provided for @listsDetailViewListTooltip.
  ///
  /// In es, this message translates to:
  /// **'Ver en lista'**
  String get listsDetailViewListTooltip;

  /// No description provided for @listsQuickMoveToPlayingTooltip.
  ///
  /// In es, this message translates to:
  /// **'Mover a Jugando'**
  String get listsQuickMoveToPlayingTooltip;

  /// No description provided for @listsQuickMoveToFinishedTooltip.
  ///
  /// In es, this message translates to:
  /// **'Marcar como terminado'**
  String get listsQuickMoveToFinishedTooltip;

  /// No description provided for @listsQuickMoveToPlayingShort.
  ///
  /// In es, this message translates to:
  /// **'A Jugando'**
  String get listsQuickMoveToPlayingShort;

  /// No description provided for @listsQuickMoveToFinishedShort.
  ///
  /// In es, this message translates to:
  /// **'Terminar'**
  String get listsQuickMoveToFinishedShort;

  /// No description provided for @commonUndo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get commonUndo;

  /// No description provided for @listsEntryRestoredMessage.
  ///
  /// In es, this message translates to:
  /// **'Juego devuelto a {listName}.'**
  String listsEntryRestoredMessage(String listName);

  /// No description provided for @searchQuickAddTooltip.
  ///
  /// In es, this message translates to:
  /// **'Añadir a listas'**
  String get searchQuickAddTooltip;

  /// No description provided for @searchInLibraryListsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{En 1 lista} other{En {count} listas}}'**
  String searchInLibraryListsCount(int count);

  /// No description provided for @searchScrollToTopTooltip.
  ///
  /// In es, this message translates to:
  /// **'Volver arriba'**
  String get searchScrollToTopTooltip;

  /// No description provided for @gameDetailShareTooltip.
  ///
  /// In es, this message translates to:
  /// **'Compartir ficha'**
  String get gameDetailShareTooltip;

  /// No description provided for @gameDetailShareSummary.
  ///
  /// In es, this message translates to:
  /// **'{title} ({year}) — {platforms}'**
  String gameDetailShareSummary(String title, String year, String platforms);

  /// No description provided for @gameDetailShareNoYear.
  ///
  /// In es, this message translates to:
  /// **'{title} — {platforms}'**
  String gameDetailShareNoYear(String title, String platforms);

  /// No description provided for @gameDetailSummaryReadMore.
  ///
  /// In es, this message translates to:
  /// **'Ver más'**
  String get gameDetailSummaryReadMore;

  /// No description provided for @gameDetailSummaryReadLess.
  ///
  /// In es, this message translates to:
  /// **'Ver menos'**
  String get gameDetailSummaryReadLess;

  /// No description provided for @gameDetailRateNowButton.
  ///
  /// In es, this message translates to:
  /// **'Valorar ahora'**
  String get gameDetailRateNowButton;

  /// No description provided for @gameDetailCoverViewerTooltip.
  ///
  /// In es, this message translates to:
  /// **'Ampliar portada'**
  String get gameDetailCoverViewerTooltip;

  /// No description provided for @gameDetailCloseCoverTooltip.
  ///
  /// In es, this message translates to:
  /// **'Cerrar portada'**
  String get gameDetailCloseCoverTooltip;

  /// No description provided for @reviewsSortTooltip.
  ///
  /// In es, this message translates to:
  /// **'Ordenar reseñas'**
  String get reviewsSortTooltip;

  /// No description provided for @reviewsSortNewest.
  ///
  /// In es, this message translates to:
  /// **'Más recientes'**
  String get reviewsSortNewest;

  /// No description provided for @reviewsSortHighest.
  ///
  /// In es, this message translates to:
  /// **'Mejor valoradas'**
  String get reviewsSortHighest;

  /// No description provided for @reviewsSortLowest.
  ///
  /// In es, this message translates to:
  /// **'Peor valoradas'**
  String get reviewsSortLowest;

  /// No description provided for @reviewsFilterSpoilerFree.
  ///
  /// In es, this message translates to:
  /// **'Solo spoiler-free'**
  String get reviewsFilterSpoilerFree;

  /// No description provided for @reviewsFilterWithText.
  ///
  /// In es, this message translates to:
  /// **'Con texto'**
  String get reviewsFilterWithText;

  /// No description provided for @reviewsFilteredEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'Ninguna reseña coincide con los filtros actuales.'**
  String get reviewsFilteredEmptyMessage;

  /// No description provided for @reviewsClearFiltersButton.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtros'**
  String get reviewsClearFiltersButton;

  /// No description provided for @reviewsDiscardTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar reseña?'**
  String get reviewsDiscardTitle;

  /// No description provided for @reviewsDiscardMessage.
  ///
  /// In es, this message translates to:
  /// **'Tienes cambios sin publicar en esta reseña. Si sales ahora se perderán.'**
  String get reviewsDiscardMessage;

  /// No description provided for @reviewsDiscardConfirm.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get reviewsDiscardConfirm;

  /// No description provided for @profileReviewsSection.
  ///
  /// In es, this message translates to:
  /// **'Reseñas'**
  String get profileReviewsSection;

  /// No description provided for @profileReviewsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay reseñas publicadas'**
  String get profileReviewsEmptyTitle;

  /// No description provided for @profileReviewsEmptySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cuando termines un juego y lo valores, tus reseñas aparecerán aquí.'**
  String get profileReviewsEmptySubtitle;

  /// No description provided for @publicProfileReviewsEmptySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Este usuario todavía no ha publicado reseñas.'**
  String get publicProfileReviewsEmptySubtitle;

  /// No description provided for @profileStatsListsLabel.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{0 listas públicas} =1{1 lista pública} other{{count} listas públicas}}'**
  String profileStatsListsLabel(int count);

  /// No description provided for @profileStatsGamesLabel.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{0 juegos} =1{1 juego} other{{count} juegos}}'**
  String profileStatsGamesLabel(int count);

  /// No description provided for @profileStatsReviewsLabel.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{0 reseñas} =1{1 reseña} other{{count} reseñas}}'**
  String profileStatsReviewsLabel(int count);

  /// No description provided for @profileReorderListsAction.
  ///
  /// In es, this message translates to:
  /// **'Ordenar listas'**
  String get profileReorderListsAction;

  /// No description provided for @profileAvatarViewerTooltip.
  ///
  /// In es, this message translates to:
  /// **'Ver foto de perfil'**
  String get profileAvatarViewerTooltip;

  /// No description provided for @profileCloseImageTooltip.
  ///
  /// In es, this message translates to:
  /// **'Cerrar imagen'**
  String get profileCloseImageTooltip;

  /// No description provided for @settingsAppVersionLabel.
  ///
  /// In es, this message translates to:
  /// **'Versión {version}'**
  String settingsAppVersionLabel(String version);

  /// No description provided for @settingsAppVersionCopied.
  ///
  /// In es, this message translates to:
  /// **'Versión {version} copiada al portapapeles.'**
  String settingsAppVersionCopied(String version);

  /// No description provided for @feedbackDiscardTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar mensaje?'**
  String get feedbackDiscardTitle;

  /// No description provided for @feedbackDiscardMessage.
  ///
  /// In es, this message translates to:
  /// **'Tienes un borrador escrito. Si sales ahora se perderá.'**
  String get feedbackDiscardMessage;

  /// No description provided for @feedbackDiscardConfirm.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get feedbackDiscardConfirm;

  /// No description provided for @globalOfflineBannerMessage.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión a internet. Algunas funciones pueden no estar disponibles.'**
  String get globalOfflineBannerMessage;

  /// No description provided for @globalOfflineRetryTooltip.
  ///
  /// In es, this message translates to:
  /// **'Comprobar conexión'**
  String get globalOfflineRetryTooltip;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
