import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

const String listsCacheBoxName = 'lists_cache_v1';

/// Inicializa Hive CE y abre la caja local para la caché offline de listas (RNF-05).
Future<Box<String>?> initializeListsCacheBox() async {
  try {
    await Hive.initFlutter();
    if (Hive.isBoxOpen(listsCacheBoxName)) {
      return Hive.box<String>(listsCacheBoxName);
    }
    return await Hive.openBox<String>(listsCacheBoxName);
  } catch (_) {
    return null;
  }
}

/// Caja local de Hive CE inyectada desde `main.dart`.
final listsCacheBoxProvider = Provider<Box<String>?>((ref) => null);
