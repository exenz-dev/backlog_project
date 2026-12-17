import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Contadores de repulsación por pestaña principal (0: Biblioteca, 1: Buscar, 2: Perfil)
/// para hacer scroll suave al inicio o enfocar el buscador al tocar la pestaña activa.
@immutable
class TabReselectState {
  const TabReselectState({
    this.libraryTick = 0,
    this.searchTick = 0,
    this.profileTick = 0,
  });

  final int libraryTick;
  final int searchTick;
  final int profileTick;

  TabReselectState copyWith({
    int? libraryTick,
    int? searchTick,
    int? profileTick,
  }) {
    return TabReselectState(
      libraryTick: libraryTick ?? this.libraryTick,
      searchTick: searchTick ?? this.searchTick,
      profileTick: profileTick ?? this.profileTick,
    );
  }
}

class TabReselectController extends Notifier<TabReselectState> {
  @override
  TabReselectState build() => const TabReselectState();

  void notifyReselect(int branchIndex) {
    switch (branchIndex) {
      case 0:
        state = state.copyWith(libraryTick: state.libraryTick + 1);
      case 1:
        state = state.copyWith(searchTick: state.searchTick + 1);
      case 2:
        state = state.copyWith(profileTick: state.profileTick + 1);
    }
  }
}

final tabReselectProvider =
    NotifierProvider<TabReselectController, TabReselectState>(
      TabReselectController.new,
    );
