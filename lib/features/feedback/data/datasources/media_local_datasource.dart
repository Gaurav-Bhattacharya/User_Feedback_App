import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:user_feedback_app/core/error/exception.dart';
import 'package:uuid/uuid.dart';


import '../../../../core/storage/scoped_storage_service.dart';
import '../../domain/entities/media_attachment_entity.dart';
import '../models/media_attachment_model.dart';

typedef PickedSavedMedia = ({
  MediaAttachmentModel attachment,
  String localPreviewPath,
});

abstract interface class MediaLocalDataSource {
  Future<PickedSavedMedia?> pickAndSaveImage({required ImageSource source});
  Future<PickedSavedMedia?> pickAndSaveVideo({required ImageSource source});
}

class MediaLocalDataSourceImpl implements MediaLocalDataSource {
  MediaLocalDataSourceImpl({
    required ImagePicker imagePicker,
    required ScopedStorageService scopedStorageService,
    required Uuid uuid,
  })  : _imagePicker = imagePicker,
        _scopedStorageService = scopedStorageService,
        _uuid = uuid;

  final ImagePicker _imagePicker;
  final ScopedStorageService _scopedStorageService;
  final Uuid _uuid;

  @override
  Future<PickedSavedMedia?> pickAndSaveImage({
    required ImageSource source,
  }) async {
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file == null) return null;

      return await _persistFile(file: file, type: MediaType.image);
    } on PlatformException catch (e) {
      throw StorageException(
        e.message ?? 'Permission denied or unable to pick image.',
      );
    }
  }

  @override
  Future<PickedSavedMedia?> pickAndSaveVideo({
    required ImageSource source,
  }) async {
    try {
      final XFile? file = await _imagePicker.pickVideo(
        source: source,
        maxDuration: const Duration(minutes: 2),
      );
      if (file == null) return null;

      return await _persistFile(file: file, type: MediaType.video);
    } on PlatformException catch (e) {
      throw StorageException(
        e.message ?? 'Permission denied or unable to pick video.',
      );
    }
  }

  Future<PickedSavedMedia> _persistFile({
    required XFile file,
    required MediaType type,
  }) async {
    final String id = _uuid.v4();
    final String ext = _resolveExtension(file.path, type);
    final String mimeType = _resolveMimeType(ext, type);
    final int timestamp = DateTime.now().millisecondsSinceEpoch;
    final String shortId = id.substring(0, 6);
    final String prefix = type == MediaType.video ? 'vid' : 'img';
    final String fileName = 'feedback_${prefix}_${timestamp}_$shortId$ext';

    final SavedMediaResult saved =
        await _scopedStorageService.saveFileToDownloads(
      sourcePath: file.path,
      fileName: fileName,
      mimeType: mimeType,
      subFolder: 'UserFeedbackApp/media',
    );

    final MediaAttachmentModel attachment = MediaAttachmentModel(
      id: id,
      type: type,
      fileName: fileName,
      mediaStoreUri: saved.uri,
      displayPath: saved.displayPath,
    );

    return (attachment: attachment, localPreviewPath: file.path);
  }

  String _resolveExtension(String filePath, MediaType type) {
    final String ext = p.extension(filePath).toLowerCase();
    if (ext.isNotEmpty) return ext;
    return type == MediaType.video ? '.mp4' : '.jpg';
  }

  String _resolveMimeType(String ext, MediaType type) {
    if (type == MediaType.video) {
      if (ext == '.mov') return 'video/quicktime';
      if (ext == '.mkv') return 'video/x-matroska';
      return 'video/mp4';
    }
    if (ext == '.png') return 'image/png';
    if (ext == '.webp') return 'image/webp';
    return 'image/jpeg';
  }
}