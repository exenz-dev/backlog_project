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

  /// No description provided for @searchPlaceholderTitle.
  ///
  /// In es, this message translates to:
  /// **'Explora el catálogo de videojuegos'**
  String get searchPlaceholderTitle;

  /// No description provided for @searchPlaceholderSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Aquí podrás buscar títulos multiplataforma y abrir la ficha completa de cada juego.'**
  String get searchPlaceholderSubtitle;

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
