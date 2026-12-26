import 'package:flutter/services.dart';

import '../error/exception.dart';

class SavedMediaResult {
  const SavedMediaResult({
    required this.uri,
    required this.displayPath,
  });

  final String uri;
  final String displayPath;
}

class ScopedStorageService {
  static const MethodChannel _channel =
      MethodChannel('com.gaurav.feedback/media_store');

  Future<SavedMediaResult> saveFileToDownloads({
    required String sourcePath,
    required String fileName,
    required String mimeType,
    String subFolder = 'UserFeedbackApp/media',
  }) async {
    try {
      final Map<Object?, Object?>? result =
          await _channel.invokeMethod(
        'saveFileToDownloads',
        <String, dynamic>{
          'sourcePath': sourcePath,
          'fileName': fileName,
          'mimeType': mimeType,
          'subFolder': subFolder,
        },
      );
      return _parseResult(result);
    } on PlatformException catch (e) {
      throw StorageException(e.message ?? 'Could not save file to Downloads.');
    }
  }

  Future<SavedMediaResult> saveBytesToDownloads({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    String subFolder = 'UserFeedbackApp/exports',
  }) async {
    try {
      final Map<Object?, Object?>? result =
          await _channel.invokeMethod(
        'saveBytesToDownloads',
        <String, dynamic>{
          'bytes': bytes,
          'fileName': fileName,
          'mimeType': mimeType,
          'subFolder': subFolder,
        },
      );
      return _parseResult(result);
    } on PlatformException catch (e) {
      throw StorageException(e.message ?? 'Could not export file to Downloads.');
    }
  }

  SavedMediaResult _parseResult(Map<Object?, Object?>? raw) {
    final String? uri = raw?['uri'] as String?;
    final String? displayPath = raw?['displayPath'] as String?;
    if (uri == null || displayPath == null) {
      throw const StorageException('MediaStore returned an incomplete result.');
    }
    return SavedMediaResult(uri: uri, displayPath: displayPath);
  }
}