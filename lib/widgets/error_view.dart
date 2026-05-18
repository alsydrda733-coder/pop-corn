import 'package:flutter/material.dart';

/// Centered error state widget with icon, message, and optional retry button.
class AppErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final IconData icon;

  const AppErrorView({
    super.key,
    required this.message,
    this.onRetry,
    this.icon = Icons.wifi_off_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF1E1E2E),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: Colors.white30),
            ),
            const SizedBox(height: 20),
            Text(
              _friendlyMessage(message),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white60,
                    height: 1.5,
                  ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try Again'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _friendlyMessage(String raw) {
    if (raw.contains('SocketException') ||
        raw.contains('NetworkException') ||
        raw.contains('connection')) {
      return 'No internet connection.\nPlease check your network and try again.';
    }
    if (raw.contains('401') || raw.contains('unauth')) {
      return 'Invalid API key. Please check your TMDB API key in app_constants.dart.';
    }
    if (raw.contains('404')) {
      return 'Content not found. Please try again later.';
    }
    if (raw.contains('timeout')) {
      return 'Request timed out. Please try again.';
    }
    return 'Something went wrong.\nPlease try again later.';
  }
}

/// Empty state widget with illustration and message.
class EmptyStateView extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const EmptyStateView({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.inbox_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 72, color: const Color(0x26FFFFFF)),
            const SizedBox(height: 20),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white70,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white38,
                    height: 1.5,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
