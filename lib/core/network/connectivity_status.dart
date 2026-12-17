import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Estado global de conectividad detectado por la app (`true` = online, `false` = offline).
/// Empieza en `true` para evitar llamadas DNS inesperadas en tests y se actualiza
/// cuando falla o tiene éxito una petición de red o al pulsar "Comprobar conexión".
class ConnectivityStatusController extends Notifier<bool> {
  @override
  bool build() => true;

  void markOffline() {
    if (state) {
      state = false;
    }
  }

  void markOnline() {
    if (!state) {
      state = true;
    }
  }

  Future<bool> checkNow() async {
    if (kIsWeb) {
      state = true;
      return true;
    }
    try {
      final result = await InternetAddress.lookup(
        'supabase.co',
      ).timeout(const Duration(seconds: 3));
      final online = result.isNotEmpty && result.first.rawAddress.isNotEmpty;
      state = online;
      return online;
    } catch (_) {
      state = false;
      return false;
    }
  }
}

final connectivityStatusProvider =
    NotifierProvider<ConnectivityStatusController, bool>(
      ConnectivityStatusController.new,
    );
