import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../export/presentation/widgets/export_sheet.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/feedback_form_bloc.dart';
import '../widgets/step_progress_bar.dart';

class UserDetailsPage extends StatefulWidget {
  const UserDetailsPage({super.key});

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _contactController;

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');

  @override
  void initState() {
    super.initState();
    final FeedbackFormState formState = context.read<FeedbackFormBloc>().state;
    _nameController = TextEditingController(text: formState.userName);
    _emailController = TextEditingController(text: formState.userEmail);
    _contactController = TextEditingController(text: formState.userContact);
    context.read<FeedbackFormBloc>().add(const FeedbackDeviceInfoRequested());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<FeedbackFormBloc>().add(
          FeedbackUserDetailsUpdated(
            name: _nameController.text,
            email: _emailController.text,
            contact: _contactController.text.replaceAll(RegExp(r'[\s-]'), ''),
          ),
        );
    context.push('/bug-description');
  }

  void _showOwnerMenu() {
    final AuthState authState = context.read<AuthBloc>().state;
    final String ownerName =
        authState is AuthAuthenticated ? authState.owner.displayName : 'Owner';
    final String ownerEmail =
        authState is AuthAuthenticated ? authState.owner.email : '';

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ownerName,
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                ownerEmail,
                style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF64748B),
                    ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  ExportSheet.show(context);
                },
                icon: const Icon(Icons.file_download_outlined),
                label: const Text('Export Feedback CSV'),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  context.read<FeedbackFormBloc>().add(const FeedbackFormReset());
                  context.read<AuthBloc>().add(const AuthSignOutRequested());
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign Out'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Feedback'),
        actions: [
          IconButton(
            tooltip: 'Owner options',
            onPressed: _showOwnerMenu,
            icon: const Icon(Icons.admin_panel_settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              const StepProgressBar(
                currentStep: 1,
                label: 'User details',
              ),
              const SizedBox(height: 28),
              Text(
                'Who is submitting this feedback?',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter the contact details so our team can follow up on this issue.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  hintText: 'e.g. Aarav Sharma',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (String? value) {
                  if (value == null || value.trim().length < 2) {
                    return 'Please enter a valid name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  hintText: 'name@example.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (String? value) {
                  if (value == null || !_emailRegex.hasMatch(value.trim())) {
                    return 'Please enter a valid email address.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contactController,
                textInputAction: TextInputAction.done,
                keyboardType: TextInputType.phone,
                onFieldSubmitted: (_) => _onNext(),
                decoration: const InputDecoration(
                  labelText: 'Contact number',
                  hintText: '+91 9876543210',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (String? value) {
                  final String cleaned =
                      (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
                  if (!_phoneRegex.hasMatch(cleaned)) {
                    return 'Enter a valid 7–15 digit phone number.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: _onNext,
                icon: const Icon(Icons.arrow_forward_rounded),
                iconAlignment: IconAlignment.end,
                label: const Text('Continue to Bug Details'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}