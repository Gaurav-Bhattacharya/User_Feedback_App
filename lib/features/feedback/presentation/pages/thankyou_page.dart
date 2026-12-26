import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../bloc/feedback_form_bloc.dart';

class ThankYouPage extends StatefulWidget {
  const ThankYouPage({super.key});

  @override
  State<ThankYouPage> createState() => _ThankYouPageState();
}

class _ThankYouPageState extends State<ThankYouPage> {
  static const int _initialSeconds = 4;

  Timer? _countdownTimer;
  int _secondsLeft = _initialSeconds;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (Timer timer) {
        if (!mounted || _isPaused) return;
        if (_secondsLeft <= 1) {
          timer.cancel();
          _goToNewEntry();
        } else {
          setState(() => _secondsLeft -= 1);
        }
      },
    );
  }

  void _togglePause() {
    setState(() => _isPaused = !_isPaused);
  }

  void _goToNewEntry() {
    _countdownTimer?.cancel();
    context.read<FeedbackFormBloc>().add(const FeedbackFormReset());
    context.go('/user-details');
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: SizedBox(
                  width: 170,
                  height: 170,
                  child: Lottie.asset(
                    'assets/animations/success.json',
                    repeat: false,
                    errorBuilder: (
                      BuildContext context,
                      Object error,
                      StackTrace? stackTrace,
                    ) =>
                        const _FallbackSuccessBadge(),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Thank you for your feedback!',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Your report and attachments have been saved securely on this device.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF475569),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    _isPaused
                        ? 'Auto-redirect paused'
                        : 'Redirecting to a new entry in ${_secondsLeft}s...',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: const Color(0xFF1D4ED8),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: _goToNewEntry,
                child: const Text('Submit Another Entry Now'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _togglePause,
                child: Text(
                  _isPaused ? 'Resume Auto-Redirect' : 'Pause Auto-Redirect',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FallbackSuccessBadge extends StatelessWidget {
  const _FallbackSuccessBadge();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.4, end: 1),
      duration: const Duration(milliseconds: 550),
      curve: Curves.elasticOut,
      builder: (BuildContext context, double scale, Widget? child) =>
          Transform.scale(scale: scale, child: child),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFDCFCE7),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 84,
          color: Color(0xFF16A34A),
        ),
      ),
    );
  }
}