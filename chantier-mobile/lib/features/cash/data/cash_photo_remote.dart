import 'dart:io';
import 'dart:typed_data';

import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/network/dio_client.dart';
import 'package:dio/dio.dart';

/// Ce dont l'envoi et l'affichage des justificatifs de depense ont besoin du serveur (ADR 0025),
/// sur le modele de `PhotoRemote`. Sans `siteId` dans la route : le controle d'acces se fait par
/// la photo elle-meme (contrat §7).
abstract interface class CashPhotoRemote {
  /// `PUT /cash-photos/{photoId}/content` : le fichier JPEG complet (reprise = renvoi complet,
  /// idempotent par empreinte).
  Future<CashPhotoResponse> upload({
    required String photoId,
    required File file,
  });

  /// `GET /cash-photos/{photoId}/content` : les octets du JPEG.
  Future<Uint8List> download(String photoId);
}

class CashPhotoRemoteSource implements CashPhotoRemote {
  CashPhotoRemoteSource(this._client);

  final DioClient _client;

  static const Duration uploadTimeout = Duration(minutes: 2);

  @override
  Future<CashPhotoResponse> upload({
    required String photoId,
    required File file,
  }) async {
    final length = await file.length();
    final response = await _client.put<Map<String, dynamic>>(
      '/cash-photos/$photoId/content',
      data: file.openRead(),
      options: Options(
        contentType: 'image/jpeg',
        headers: {Headers.contentLengthHeader: length},
        sendTimeout: uploadTimeout,
        receiveTimeout: uploadTimeout,
      ),
    );
    return DioClient.guard(
      () async => CashPhotoResponse.fromJson(response.data!),
    );
  }

  @override
  Future<Uint8List> download(String photoId) async {
    final response = await _client.get<List<int>>(
      '/cash-photos/$photoId/content',
      options: Options(responseType: ResponseType.bytes),
    );
    return DioClient.guard(
      () async => Uint8List.fromList(response.data ?? const []),
    );
  }
}
