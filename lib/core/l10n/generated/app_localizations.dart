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
  /// **'Cuando configures tus listas en el próximo hito, las públicas aparecerán aquí en el orden que elijas.'**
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
