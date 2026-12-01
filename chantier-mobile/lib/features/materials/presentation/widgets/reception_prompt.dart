import 'dart:async';

import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/features/materials/data/materials_repository.dart';
import 'package:chantier_mobile/features/materials/domain/material_enums.dart';
import 'package:chantier_mobile/features/materials/domain/material_row_extensions.dart';
import 'package:chantier_mobile/features/materials/presentation/widgets/request_labels.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// « DEM-014 est livree. Receptionner maintenant ? » (CA-MAT-006.13). La demande est relue avec la
/// livraison qui vient d'etre saisie : l'offre n'est faite que si elle est « Livree » (a confirmer).
/// La reception n'est jamais automatique (ADR 0021) : « Plus tard » la laisse « a receptionner ».
Future<void> offerReception({
  required BuildContext context,
  required MaterialsRepository materials,
  required String userId,
  required String requestId,
}) async {
  final l10n = AppLocalizations.of(context);
  final fresh = await materials.watchRequest(requestId, userId).first;
  if (!context.mounted ||
      fresh == null ||
      fresh.row.statusValue != RequestStatus.delivered) {
    return;
  }
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      content: Text(
        l10n.receiveNowPrompt(
          Formatters.isolateLtr(fresh.row.number ?? l10n.materialNumberPending),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.receiveNowLater),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.receiveNowYes),
        ),
      ],
    ),
  );
  if (yes != true) return;
  await materials.receive(
    view: fresh,
    userId: userId,
    clientId: generateClientId(),
    label: requestOperationLabel(l10n, fresh.row),
  );
  unawaited(HapticFeedback.mediumImpact());
}
