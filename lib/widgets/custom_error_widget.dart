import 'package:flutter/material.dart';

class CustomErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const CustomErrorWidget({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final cleanMessage = message
        .replaceFirst('Exception: ', '')
        .replaceAll('Exception', '');

    IconData errorIcon = Icons.error_outline;
    Color iconColor = Colors.grey[400]!;
    String title = 'Oops! Terjadi kesalahan';

    if (cleanMessage.contains('koneksi internet') ||
        cleanMessage.contains('Failed to connect')) {
      errorIcon = Icons.wifi_off;
      iconColor = Colors.red[300]!;
      title = 'Tidak ada koneksi internet';
    } else if (cleanMessage.contains('Server') ||
        cleanMessage.contains('server')) {
      errorIcon = Icons.cloud_off;
      iconColor = Colors.orange[300]!;
      title = 'Server bermasalah';
    } else if (cleanMessage.contains('tidak ditemukan') ||
        cleanMessage.contains('404')) {
      errorIcon = Icons.search_off;
      iconColor = Colors.blue[300]!;
      title = 'Data tidak ditemukan';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(errorIcon, size: 64, color: iconColor),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text(
                cleanMessage.isNotEmpty
                    ? cleanMessage
                    : 'Terjadi kesalahan tak terduga. Silakan coba lagi.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pastikan koneksi internet Anda stabil'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text(
                'Tips Troubleshooting',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
