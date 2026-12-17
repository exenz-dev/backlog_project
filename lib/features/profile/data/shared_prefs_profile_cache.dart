import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/user_profile.dart';

/// Caché local ligera para el perfil del usuario autenticado, permitiendo
/// carga instantánea (cache-first) de la pestaña Perfil y el avatar del menú.
class ProfileLocalCache {
  const ProfileLocalCache(this._prefs);

  final SharedPreferences? _prefs;

  String _keyForUser(String userId) => 'profile.cached.$userId';

  UserProfile? load(String userId) {
    final raw = _prefs?.getString(_keyForUser(userId));
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return UserProfile.fromMap(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> save(UserProfile profile) async {
    try {
      await _prefs?.setString(
        _keyForUser(profile.id),
        jsonEncode(profile.toMap()),
      );
    } catch (_) {
      // Ignorar fallo de caché local; la fuente de verdad sigue siendo Supabase.
    }
  }

  Future<void> clear(String userId) async {
    await _prefs?.remove(_keyForUser(userId));
  }
}
