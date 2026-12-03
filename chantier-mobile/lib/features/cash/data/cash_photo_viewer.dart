import 'dart:collection';
import 'dart:typed_data';

import 'package:chantier_mobile/features/cash/data/cash_photo_remote.dart';

/// Affichage d'un justificatif deja envoye : charge **a la demande, avec reseau**, garde **en
/// memoire seulement** et vide a la deconnexion, sur le modele de `PhotoViewer`.
class CashPhotoViewer {
  CashPhotoViewer(this._remote, {this.capacity = 6});

  final CashPhotoRemote _remote;
  final int capacity;
  final LinkedHashMap<String, Uint8List> _cache = LinkedHashMap();

  Future<Uint8List> load(String photoId) async {
    final cached = _cache.remove(photoId);
    if (cached != null) {
      _cache[photoId] = cached;
      return cached;
    }
    final bytes = await _remote.download(photoId);
    _cache[photoId] = bytes;
    while (_cache.length > capacity) {
      _cache.remove(_cache.keys.first);
    }
    return bytes;
  }

  void clear() => _cache.clear();
}
