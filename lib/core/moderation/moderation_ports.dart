import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Puerto de moderación (denuncias y bloqueos) expuesto a otros módulos
/// sin acoplarlos a las implementaciones internas de `moderation` (RNF-01).
abstract interface class ModerationActionPort {
  Future<void> reportReview({required String reviewId, required String reason});

  Future<void> reportProfile({
    required String profileId,
    required String reason,
  });

  Future<void> blockUser({required String userId});

  Future<void> unblockUser({required String userId});
}

/// Puerto de flujos interactivos de moderación (diálogos de denuncia y bloqueo).
abstract interface class ModerationUiPort {
  Future<bool> showReportDialog(
    BuildContext context, {
    String? reviewId,
    String? profileId,
    required String targetLabel,
  });

  Future<bool> showBlockUserDialog(
    BuildContext context, {
    required String userId,
    required String username,
  });
}

final moderationActionPortProvider = Provider<ModerationActionPort?>(
  (Ref ref) => null,
);

final moderationUiPortProvider = Provider<ModerationUiPort?>((Ref ref) => null);

/// IDs de usuarios bloqueados por el usuario actual (actualización reactiva en UI).
final blockedUserIdsProvider = Provider<Set<String>>(
  (Ref ref) => const <String>{},
);
