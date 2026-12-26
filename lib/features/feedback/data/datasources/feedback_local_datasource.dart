import '../../../../core/database/app_database_service.dart';
import '../models/feedback_model.dart';
import '../models/media_attachment_model.dart';

abstract interface class FeedbackLocalDataSource {
  Future<void> saveFeedback(FeedbackModel feedback);
  Future<List<FeedbackModel>> getAllFeedback();
  Future<int> getFeedbackCount();
}

class FeedbackLocalDataSourceImpl implements FeedbackLocalDataSource {
  FeedbackLocalDataSourceImpl(this._databaseService);
  final AppDatabaseService _databaseService;

  @override
  Future<void> saveFeedback(FeedbackModel feedback) async {
    final DbRows mediaMaps = feedback.media
        .map(
          (item) => MediaAttachmentModel.fromEntity(item).toDbMap(feedback.id),
        )
        .toList();

    await _databaseService.insertFeedbackWithMedia(
      entry: feedback.toDbMap(),
      mediaItems: mediaMaps,
    );
  }

  @override
  Future<List<FeedbackModel>> getAllFeedback() async {
    final DbRows rows = await _databaseService.getAllFeedbackJoined();

    final List<FeedbackModel> entries = [];
    for (final DbRow row in rows) {
      final DbRows mediaRows =
          await _databaseService.getMediaForFeedback(row['id'] as String);
      final List<MediaAttachmentModel> mediaItems =
          mediaRows.map(MediaAttachmentModel.fromDbMap).toList();
      entries.add(FeedbackModel.fromDbMap(row, mediaItems));
    }
    return entries;
  }

  @override
  Future<int> getFeedbackCount() => _databaseService.getFeedbackCount();
}