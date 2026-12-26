import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/feedback_form_bloc.dart';
import '../widgets/step_progress_bar.dart';

class BugDescriptionPage extends StatefulWidget {
  const BugDescriptionPage({super.key});

  @override
  State<BugDescriptionPage> createState() => _BugDescriptionPageState();
}

class _BugDescriptionPageState extends State<BugDescriptionPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _deviceController;
  bool _isEditingDevice = false;

  @override
  void initState() {
    super.initState();
    final FeedbackFormState formState = context.read<FeedbackFormBloc>().state;
    _titleController = TextEditingController(text: formState.issueTitle);
    _descriptionController =
        TextEditingController(text: formState.issueDescription);
    _deviceController = TextEditingController(text: formState.userDevice);

    if (formState.userDevice.isEmpty) {
      context.read<FeedbackFormBloc>().add(const FeedbackDeviceInfoRequested());
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _deviceController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<FeedbackFormBloc>().add(
          FeedbackBugDetailsUpdated(
            title: _titleController.text,
            description: _descriptionController.text,
            device: _deviceController.text,
          ),
        );
    context.push('/media-collection');
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Describe the Issue')),
      body: SafeArea(
        child: BlocListener<FeedbackFormBloc, FeedbackFormState>(
          listenWhen: (FeedbackFormState prev, FeedbackFormState curr) =>
              prev.userDevice != curr.userDevice && !_isEditingDevice,
          listener: (BuildContext context, FeedbackFormState state) {
            _deviceController.text = state.userDevice;
          },
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                const StepProgressBar(
                  currentStep: 2,
                  label: 'Bug description',
                ),
                const SizedBox(height: 28),
                Text(
                  'What went wrong?',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Add a short issue title and clear steps to reproduce the bug.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 20),
                BlocBuilder<FeedbackFormBloc, FeedbackFormState>(
                  buildWhen: (FeedbackFormState prev, FeedbackFormState curr) =>
                      prev.userDevice != curr.userDevice,
                  builder: (BuildContext context, FeedbackFormState state) {
                    if (_isEditingDevice) {
                      return TextFormField(
                        controller: _deviceController,
                        decoration: InputDecoration(
                          labelText: 'User device',
                          prefixIcon: const Icon(Icons.smartphone_rounded),
                          suffixIcon: IconButton(
                            tooltip: 'Done editing',
                            icon: const Icon(Icons.check_rounded),
                            onPressed: () =>
                                setState(() => _isEditingDevice = false),
                          ),
                        ),
                      );
                    }
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.smartphone_rounded,
                            size: 18,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              state.userDevice.isNotEmpty
                                  ? state.userDevice
                                  : 'Detecting device info...',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: const Color(0xFF1E293B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              if (_deviceController.text.isEmpty) {
                                _deviceController.text = state.userDevice;
                              }
                              setState(() => _isEditingDevice = true);
                            },
                            child: const Text('Edit'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Bug / issue title',
                    hintText: 'e.g. Crash on checkout screen',
                    prefixIcon: Icon(Icons.bug_report_outlined),
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().length < 3) {
                      return 'Please enter a short title for the issue.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 5,
                  maxLines: 9,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Detailed description',
                    alignLabelWithHint: true,
                    hintText:
                        'Explain what you tried, what happened, and what you expected instead.',
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().length < 10) {
                      return 'Please provide at least 10 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: _onNext,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  iconAlignment: IconAlignment.end,
                  label: const Text('Continue to Attachments'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}