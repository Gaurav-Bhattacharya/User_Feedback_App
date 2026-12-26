import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';

import '../../../../core/storage/scoped_storage_service.dart';
import '../../../feedback/domain/entities/feedback_entity.dart';
import '../../../feedback/domain/entities/media_attachment_entity.dart';

class ExportFileResult {
  const ExportFileResult({
    required this.fileName,
    required this.displayPath,
    required this.uri,
    required this.exportedCount,
  });

  final String fileName;
  final String displayPath;
  final String uri;
  final int exportedCount;
}

abstract interface class CsvExportDataSource {
  Future<ExportFileResult> exportToCsv(List<FeedbackEntity> entries);
}

class CsvExportDataSourceImpl implements CsvExportDataSource {
  CsvExportDataSourceImpl(this._scopedStorageService);
  final ScopedStorageService _scopedStorageService;

  @override
  Future<ExportFileResult> exportToCsv(List<FeedbackEntity> entries) async {
    final List<List<dynamic>> rows = <List<dynamic>>[
      <String>[
        'Device Owner',
        'User Details',
        'Bug/Issue',
        'User Device',
        'Description and Media Links',
      ],
    ];

    for (final FeedbackEntity entry in entries) {
      final String ownerLabel =
          '${entry.ownerDisplayName ?? 'Device Owner'} (${entry.ownerEmail ?? ''})';
      final String userDetails =
          'Name: ${entry.userName} | Email: ${entry.userEmail} | Contact: ${entry.userContact}';

      final String mediaSummary = entry.media.isEmpty
          ? 'Media: None'
          : 'Media: ${entry.media.map((MediaAttachmentEntity m) => '${m.displayPath} (${m.mediaStoreUri})').join('; ')}';

      final String descriptionAndMedia =
          '${entry.issueDescription}\n$mediaSummary';

      rows.add(<String>[
        ownerLabel,
        userDetails,
        entry.issueTitle,
        entry.userDevice,
        descriptionAndMedia,
      ]);
    }

    final String csvContent = csv.encode(rows);
    final List<int> bomBytes = <int>[0xEF, 0xBB, 0xBF];
    final Uint8List fileBytes = Uint8List.fromList(
      <int>[...bomBytes, ...utf8.encode(csvContent)],
    );

    final String fileName = _buildFileName(DateTime.now());
    final SavedMediaResult saved =
        await _scopedStorageService.saveBytesToDownloads(
      bytes: fileBytes,
      fileName: fileName,
      mimeType: 'text/csv',
      subFolder: 'UserFeedbackApp/exports',
    );

    return ExportFileResult(
      fileName: fileName,
      displayPath: saved.displayPath,
      uri: saved.uri,
      exportedCount: entries.length,
    );
  }

  String _buildFileName(DateTime now) {
    String two(int value) => value.toString().padLeft(2, '0');
    return 'feedback_export_${now.year}${two(now.month)}${two(now.day)}_${two(now.hour)}${two(now.minute)}${two(now.second)}.csv';
  }
}