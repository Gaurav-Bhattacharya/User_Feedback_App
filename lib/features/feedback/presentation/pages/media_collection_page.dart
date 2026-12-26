import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:user_feedback_app/core/di/injection_dependency_container.dart';
import 'package:user_feedback_app/core/error/exception.dart';


import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../data/datasources/media_local_datasource.dart';
import '../../domain/entities/media_attachment_entity.dart';
import '../bloc/feedback_form_bloc.dart';
import '../widgets/media_preview_tile.dart';
import '../widgets/step_progress_bar.dart';

class MediaCollectionPage extends StatefulWidget {
  const MediaCollectionPage({super.key});

  @override
  State<MediaCollectionPage> createState() => _MediaCollectionPageState();
}

class _MediaCollectionPageState extends State<MediaCollectionPage> {
  final Map<String, String> _localPreviewPaths = <String, String>{};
  bool _isSavingMedia = false;

  Future<void> _pickMedia({
    required bool isVideo,
    required ImageSource source,
  }) async {
    if (_isSavingMedia) return;
    setState(() => _isSavingMedia = true);

    try {
      final MediaLocalDataSource mediaSource = sl<MediaLocalDataSource>();
      final PickedSavedMedia? result = isVideo
          ? await mediaSource.pickAndSaveVideo(source: source)
          : await mediaSource.pickAndSaveImage(source: source);

      if (!mounted || result == null) return;

      _localPreviewPaths[result.attachment.id] = result.localPreviewPath;
      context
          .read<FeedbackFormBloc>()
          .add(FeedbackMediaAdded(result.attachment));

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Saved to ${result.attachment.displayPath}'),
          ),
        );
    } on StorageException catch (e) {
      if (!mounted) return;
      _showError(e.message);
    } catch (e) {
      if (!mounted) return;
      _showError('Could not attach media: $e');
    } finally {
      if (mounted) {
        setState(() => _isSavingMedia = false);
      }
    }
  }

  void _showError(String message) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: colors.error,
        ),
      );
  }

  void _submitFeedback() {
    final AuthState authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      _showError('Owner session expired. Please sign in again.');
      context.go('/login');
      return;
    }

    context
        .read<FeedbackFormBloc>()
        .add(FeedbackSubmitted(ownerUid: authState.owner.uid));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Attach Media')),
      body: SafeArea(
        child: BlocConsumer<FeedbackFormBloc, FeedbackFormState>(
          listenWhen: (FeedbackFormState prev, FeedbackFormState curr) =>
              prev.status != curr.status,
          listener: (BuildContext context, FeedbackFormState state) {
            if (state.status == FeedbackFormStatus.success) {
              context.go('/thank-you');
            } else if (state.status == FeedbackFormStatus.failure &&
                state.errorMessage != null) {
              _showError(state.errorMessage!);
            }
          },
          builder: (BuildContext context, FeedbackFormState state) {
            final bool isSubmitting =
                state.status == FeedbackFormStatus.submitting;
            final bool isBusy = _isSavingMedia || isSubmitting;

            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const StepProgressBar(
                    currentStep: 3,
                    label: 'Attachments',
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Add screenshots or videos',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Files are stored in Downloads/UserFeedbackApp/media via Android MediaStore.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _ActionButton(
                        icon: Icons.camera_alt_outlined,
                        label: 'Take Photo',
                        onTap: isBusy
                            ? null
                            : () => _pickMedia(
                                  isVideo: false,
                                  source: ImageSource.camera,
                                ),
                      ),
                      _ActionButton(
                        icon: Icons.photo_library_outlined,
                        label: 'Pick Image',
                        onTap: isBusy
                            ? null
                            : () => _pickMedia(
                                  isVideo: false,
                                  source: ImageSource.gallery,
                                ),
                      ),
                      _ActionButton(
                        icon: Icons.videocam_outlined,
                        label: 'Record Video',
                        onTap: isBusy
                            ? null
                            : () => _pickMedia(
                                  isVideo: true,
                                  source: ImageSource.camera,
                                ),
                      ),
                      _ActionButton(
                        icon: Icons.video_library_outlined,
                        label: 'Pick Video',
                        onTap: isBusy
                            ? null
                            : () => _pickMedia(
                                  isVideo: true,
                                  source: ImageSource.gallery,
                                ),
                      ),
                    ],
                  ),
                  if (_isSavingMedia) ...[
                    const SizedBox(height: 16),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 6),
                    Text(
                      'Saving media to Scoped Storage...',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Expanded(
                    child: state.attachments.isEmpty
                        ? Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.perm_media_outlined,
                                  size: 40,
                                  color: colors.outline,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'No attachments added yet',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: const Color(0xFF334155),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Attachments are optional — you can submit right away.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : GridView.builder(
                            itemCount: state.attachments.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1,
                            ),
                            itemBuilder: (BuildContext context, int index) {
                              final MediaAttachmentEntity item =
                                  state.attachments[index];
                              return MediaPreviewTile(
                                attachment: item,
                                localPreviewPath: _localPreviewPaths[item.id],
                                onRemove: () {
                                  _localPreviewPaths.remove(item.id);
                                  context
                                      .read<FeedbackFormBloc>()
                                      .add(FeedbackMediaRemoved(item.id));
                                },
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: isBusy ? null : _submitFeedback,
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline_rounded),
                    label: Text(
                      isSubmitting
                          ? 'Saving Feedback...'
                          : state.attachments.isEmpty
                              ? 'Submit Feedback'
                              : 'Submit Feedback (${state.attachments.length})',
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return ActionChip(
      avatar: Icon(icon, size: 18, color: colors.primary),
      label: Text(label),
      onPressed: onTap,
      backgroundColor: Colors.white,
      side: const BorderSide(color: Color(0xFFE2E8F0)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}