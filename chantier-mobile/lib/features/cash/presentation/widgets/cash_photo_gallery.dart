import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_photo_viewer.dart';
import 'package:chantier_mobile/features/materials/data/photo_files.dart';
import 'package:chantier_mobile/features/materials/presentation/widgets/photo_widgets.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Justificatifs d'une depense (envoyes ou en attente), sur le modele de `DeliveryPhotoGallery`.
/// **Jamais les octets en base** : chargement a la demande, avec reseau (ADR 0025).
class CashPhotoGallery extends StatelessWidget {
  const CashPhotoGallery({
    required this.photos,
    required this.viewer,
    required this.files,
    required this.ownerUserId,
    required this.pendingPaths,
    super.key,
  });

  final List<CashPhotoRow> photos;
  final CashPhotoViewer viewer;
  final PhotoFiles files;
  final String ownerUserId;

  /// Fichiers en attente d'envoi : `clientId` de la photo -> chemin relatif.
  final Map<String, String> pendingPaths;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final photo in photos)
        _GalleryItem(
          key: ValueKey(photo.id),
          photo: photo,
          viewer: viewer,
          files: files,
          ownerUserId: ownerUserId,
          pendingPath: pendingPaths[photo.clientId ?? photo.id],
        ),
    ],
  );
}

class _GalleryItem extends StatefulWidget {
  const _GalleryItem({
    required this.photo,
    required this.viewer,
    required this.files,
    required this.ownerUserId,
    required this.pendingPath,
    super.key,
  });

  final CashPhotoRow photo;
  final CashPhotoViewer viewer;
  final PhotoFiles files;
  final String ownerUserId;
  final String? pendingPath;

  @override
  State<_GalleryItem> createState() => _GalleryItemState();
}

class _GalleryItemState extends State<_GalleryItem> {
  Uint8List? _bytes;
  String? _error;
  bool _loading = false;
  File? _local;

  @override
  void initState() {
    super.initState();
    unawaited(_resolveLocal());
  }

  Future<void> _resolveLocal() async {
    final path = widget.pendingPath;
    if (path == null) return;
    final file = await widget.files.fileFor(widget.ownerUserId, path);
    if (mounted && file.existsSync()) setState(() => _local = file);
  }

  Future<void> _show() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final bytes = await widget.viewer.load(widget.photo.id);
      if (mounted) setState(() => _bytes = bytes);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(
        () => _error = switch (error) {
          NetworkApiException() ||
          TimeoutApiException() => l10n.photoNeedsNetwork,
          NotFoundApiException() => l10n.photoNotFound,
          _ => apiErrorMessage(l10n, error),
        },
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final local = _local;
    if (local != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhotoThumbnail(file: local),
          const SizedBox(height: 4),
          _Badge(icon: Icons.cloud_upload, text: l10n.photoPendingSend),
        ],
      );
    }
    final bytes = _bytes;
    if (bytes != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radius),
            child: Image.memory(
              bytes,
              width: 240,
              fit: BoxFit.contain,
              cacheWidth: 720,
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _bytes = null),
            child: Text(l10n.photoHide),
          ),
        ],
      );
    }
    return SizedBox(
      width: 160,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            onPressed: _loading ? null : _show,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
            ),
            icon: _loading
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  )
                : const Icon(Icons.image),
            label: Text(l10n.photoShow),
          ),
          if (widget.photo.contentStatus == 'Pending')
            _Badge(icon: Icons.cloud_upload, text: l10n.photoPendingSend),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _error!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: AppColors.primary),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: AppColors.primary),
        ),
      ),
    ],
  );
}
