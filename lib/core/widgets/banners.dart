import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../api/dio_client.dart';
import '../api/network_status.dart';

/// Ekran tepasidagi qizil "Internet yo'q" chizig'i + "Qayta urinish".
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(networkStatusProvider);
    if (online) return const SizedBox.shrink();
    final l = AppL10n.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.error,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 44,
          child: Row(
            children: [
              const SizedBox(width: 16),
              Icon(Icons.wifi_off, color: scheme.onError, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.offlineBanner,
                  style: TextStyle(
                    color: scheme.onError,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: () async {
                  try {
                    await ref.read(apiClientProvider).get<dynamic>('/health');
                  } catch (_) {}
                },
                style: TextButton.styleFrom(foregroundColor: scheme.onError),
                child: Text(l.commonRetry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Faqat ko'rish" belgisi.
class ReadOnlyBanner extends StatelessWidget {
  const ReadOnlyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: scheme.secondaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(
            Icons.visibility_outlined,
            size: 20,
            color: scheme.onSecondaryContainer,
          ),
          const SizedBox(width: 8),
          Text(
            AppL10n.of(context).readOnlyBanner,
            style: TextStyle(
              color: scheme.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
