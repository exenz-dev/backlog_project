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
  String get searchPlaceholderTitle => 'Explora el catálogo de videojuegos';

  @override
  String get searchPlaceholderSubtitle =>
      'Aquí podrás buscar títulos multiplataforma y abrir la ficha completa de cada juego.';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profilePlaceholderTitle => 'Tu perfil y tus ajustes';

  @override
  String get profilePlaceholderSubtitle =>
      'Desde aquí gestionarás tu cuenta, tus listas públicas y las preferencias de la aplicación.';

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
}
