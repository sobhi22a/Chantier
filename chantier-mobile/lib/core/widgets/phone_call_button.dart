import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/materials/data/supplier_contact.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Bouton « Appeler » : ouvre l'application Telephone sur [phone] (`tel:` par `url_launcher`).
/// L'utilisateur confirme l'appel lui-meme, d'ou aucune permission `CALL_PHONE`. Le numero n'est
/// ni garde ni journalise ; a n'afficher que si l'utilisateur a le droit de le voir.
class PhoneCallButton extends StatelessWidget {
  const PhoneCallButton({
    required this.phone,
    required this.name,
    required this.dialer,
    super.key,
  });

  final String phone;

  /// Personne appelee (pour l'info-bulle et les lecteurs d'ecran).
  final String name;
  final PhoneDialer dialer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    return IconButton.filledTonal(
      tooltip: l10n.phoneCallTooltip(Formatters.isolateName(name)),
      constraints: const BoxConstraints.tightFor(
        width: AppSizes.minTapTarget,
        height: AppSizes.minTapTarget,
      ),
      icon: const Icon(Icons.call),
      onPressed: () async {
        final opened = await dialer.dial(phone);
        if (!opened) {
          messenger.showSnackBar(SnackBar(content: Text(l10n.phoneCallNoApp)));
        }
      },
    );
  }
}
