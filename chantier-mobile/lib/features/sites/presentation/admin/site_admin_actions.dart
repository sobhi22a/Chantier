import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/sites/data/sites_admin_remote.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Archive (avec confirmation) ou restaure un chantier, en ligne. [onChanged] relance la
/// synchronisation pour mettre la base locale a jour.
Future<void> archiveOrRestoreSite(
  BuildContext context, {
  required SitesAdminRemote remote,
  required SiteRow site,
  required bool restore,
  required VoidCallback onChanged,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  if (!restore) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.siteActionArchive),
        content: Text(
          l10n.siteArchiveMessage(Formatters.isolateName(site.name)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.siteActionArchive),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
  }
  String message;
  try {
    if (restore) {
      await remote.restoreSite(site.id);
      message = l10n.siteRestoreDone;
    } else {
      await remote.archiveSite(site.id);
      message = l10n.siteArchiveDone;
    }
    onChanged();
  } on ApiException catch (error) {
    message = error is NetworkApiException || error is TimeoutApiException
        ? l10n.siteFormOnline
        : apiErrorMessage(l10n, error);
  }
  messenger.showSnackBar(SnackBar(content: Text(message)));
}
