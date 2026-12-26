import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:user_feedback_app/core/di/injection_dependency_container.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/feedback/presentation/bloc/feedback_form_bloc.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await initDependencies();

  runApp(const UserFeedbackApp());
}

class UserFeedbackApp extends StatefulWidget {
  const UserFeedbackApp({super.key});

  @override
  State<UserFeedbackApp> createState() => _UserFeedbackAppState();
}

class _UserFeedbackAppState extends State<UserFeedbackApp> {
  late final AuthBloc _authBloc;
  late final FeedbackFormBloc _feedbackFormBloc;
  late final GoRouter _router;
  late final ChangeNotifier _refreshListenable;

  @override
  void initState() {
    super.initState();
    _authBloc = sl<AuthBloc>()..add(const AuthCheckRequested());
    _feedbackFormBloc = sl<FeedbackFormBloc>();
    final (GoRouter router, ChangeNotifier refresh) =
        createAppRouter(_authBloc);
    _router = router;
    _refreshListenable = refresh;
  }

  @override
  void dispose() {
    _router.dispose();
    _refreshListenable.dispose();
    _authBloc.close();
    _feedbackFormBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<FeedbackFormBloc>.value(value: _feedbackFormBloc),
      ],
      child: MaterialApp.router(
        title: 'User Feedback',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
      ),
    );
  }
}