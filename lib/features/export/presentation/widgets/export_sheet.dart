import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_feedback_app/core/di/injection_dependency_container.dart';


import '../bloc/export_bloc.dart';

class ExportSheet extends StatelessWidget {
  const ExportSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext _) => BlocProvider<ExportBloc>(
        create: (BuildContext _) =>
            sl<ExportBloc>()..add(const ExportCountRequested()),
        child: const ExportSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: BlocBuilder<ExportBloc, ExportState>(
          builder: (BuildContext context, ExportState state) {
            final bool isBusy = state.status == ExportStatus.loadingCount ||
                state.status == ExportStatus.authenticating ||
                state.status == ExportStatus.exporting;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.fingerprint_rounded,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Secure CSV Export',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            state.status == ExportStatus.loadingCount
                                ? 'Checking local database...'
                                : '${state.entryCount} feedback ${state.entryCount == 1 ? 'entry' : 'entries'} ready',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Your fingerprint or device lock PIN is required before writing the CSV report to Downloads/UserFeedbackApp/exports.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF475569),
                    height: 1.4,
                  ),
                ),
                if (state.status == ExportStatus.success &&
                    state.result != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Exported ${state.result!.exportedCount} entries',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: const Color(0xFF166534),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          state.result!.displayPath,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF14532D),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (state.status == ExportStatus.failure &&
                    state.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      state.errorMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onErrorContainer,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (state.status == ExportStatus.success)
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Done'),
                  )
                else
                  FilledButton.icon(
                    onPressed: isBusy || state.entryCount == 0
                        ? null
                        : () => context
                            .read<ExportBloc>()
                            .add(const ExportCsvRequested()),
                    icon: isBusy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.lock_open_rounded),
                    label: Text(_buttonLabel(state.status)),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _buttonLabel(ExportStatus status) {
    switch (status) {
      case ExportStatus.loadingCount:
        return 'Loading...';
      case ExportStatus.authenticating:
        return 'Verifying Owner...';
      case ExportStatus.exporting:
        return 'Generating CSV...';
      default:
        return 'Authenticate & Export CSV';
    }
  }
}