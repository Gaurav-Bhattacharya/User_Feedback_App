import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:user_feedback_app/features/feedback/presentation/pages/bug_discription.dart';
import 'package:user_feedback_app/features/feedback/presentation/pages/thankyou_page.dart';
import 'package:user_feedback_app/features/feedback/presentation/pages/user_detail_page.dart';
import '../../features/feedback/presentation/pages/media_collection_page.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/google_login_page.dart';


class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

CustomTransitionPage<void> _slidePage({
  required GoRouterState state,
  required Widget child,
}) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      transitionDuration: const Duration(milliseconds: 280),
      child: child,
      transitionsBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) {
        final Animation<Offset> offset = Tween<Offset>(
          begin: const Offset(0.18, 0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        );
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: offset, child: child),
        );
      },
    );

(GoRouter, ChangeNotifier) createAppRouter(AuthBloc authBloc) {
  final _GoRouterRefreshStream refreshListenable =
      _GoRouterRefreshStream(authBloc.stream);

  final GoRouter router = GoRouter(
    initialLocation: '/login',
    refreshListenable: refreshListenable,
    redirect: (BuildContext context, GoRouterState state) {
      final bool isAuthenticated = authBloc.state is AuthAuthenticated;
      final bool isOnLogin = state.matchedLocation == '/login';

      if (!isAuthenticated && !isOnLogin) return '/login';
      if (isAuthenticated && isOnLogin) return '/user-details';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (BuildContext context, GoRouterState state) =>
            const GoogleLoginPage(),
      ),
      GoRoute(
        path: '/user-details',
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state: state,
          child: const UserDetailsPage(),
        ),
      ),
      GoRoute(
        path: '/bug-description',
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state: state,
          child: const BugDescriptionPage(),
        ),
      ),
      // Placeholder replaced on Day 4
      GoRoute(
        path: '/media-collection',
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state: state,
          child: const MediaCollectionPage(),
        ),
      ),
      GoRoute(
        path: '/thank-you',
        pageBuilder: (BuildContext context, GoRouterState state) => _slidePage(
          state: state,
          child: const ThankYouPage(),
        ),
      ),
    ],
  );

  return (router, refreshListenable);
}