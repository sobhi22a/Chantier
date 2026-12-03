// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'dart:convert';
import 'dart:io';

import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/cash_photo_response.dart';
import '../models/create_photo_request.dart';

part 'cash_photos_client.g.dart';

@RestApi()
abstract class CashPhotosClient {
  factory CashPhotosClient(Dio dio, {String? baseUrl}) = _CashPhotosClient;

  /// Créer les métadonnées d'un justificatif (5 au plus par dépense : 422 `PHOTOS_TROP_NOMBREUSES`), sur une dépense Saisie, À compléter ou.
  /// Approuvée. Un même `clientId` renvoyé donne 200 et les mêmes métadonnées.
  @POST('/api/v1/cash-boxes/{boxId}/expenses/{expenseId}/photos')
  Future<CashPhotoResponse> cashPhotosCreate({
    @Path('boxId') required String boxId,
    @Path('expenseId') required String expenseId,
    @Body() required CreatePhotoRequest body,
  });

  /// Retirer un justificatif d'une dépense Saisie ou À compléter. La dernière photo d'une dépense sans motif ne se retire pas (422.
  /// `JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE`). Déjà retiré : 204.
  @DELETE('/api/v1/cash-boxes/{boxId}/expenses/{expenseId}/photos/{photoId}')
  Future<void> cashPhotosDelete({
    @Path('boxId') required String boxId,
    @Path('expenseId') required String expenseId,
    @Path('photoId') required String photoId,
  });

  /// Lire le fichier (`image/jpeg`, `nosniff`, `Cache-Control: private, no-cache` avec un `ETag`). Introuvable pour qui ne voit pas la.
  /// caisse, ou si le fichier n'est pas arrivé.
  @GET('/api/v1/cash-photos/{photoId}/content')
  @DioResponseType(ResponseType.stream)
  Stream<String> cashPhotosDownload({@Path('photoId') required String photoId});

  /// Envoyer le fichier : le corps est l'image JPEG elle-même (`Content-Type: image/jpeg`, 5 Mo au plus). Mêmes contrôles que les photos de bon :.
  /// octets magiques, empreinte SHA-256, EXIF retiré. Même contenu renvoyé : 200 ; autre contenu : 409 `PHOTO_DEJA_ENVOYEE` ; 413.
  /// `FICHIER_TROP_GROS` ; 415 `TYPE_FICHIER_REFUSE`. Accepté même si la caisse a été clôturée après la déclaration.
  @PUT('/api/v1/cash-photos/{photoId}/content')
  Future<CashPhotoResponse> cashPhotosUpload({
    @Path('photoId') required String photoId,
    @Body() required File body,
  });
}
