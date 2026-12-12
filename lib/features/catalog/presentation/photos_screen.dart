import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import 'model_photo.dart';
import '../../../core/theme/tokens.dart';

/// Hamma model rasmlari bir joyda: bosilsa katta ko'rinadi.
class PhotosScreen extends ConsumerWidget {
  const PhotosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return AppShell(
      title: l.photos,
      activePath: Routes.photos,
      child: AsyncValueView(
        value: ref.watch(catalogProvider),
        onRetry: () => ref.invalidate(catalogProvider),
        builder: (c) {
          final models = [
            for (final m in c.models)
              if (m.photo != null) m,
          ];
          if (models.isEmpty) {
            return const EmptyState(icon: CupertinoIcons.photo);
          }
          final wide = MediaQuery.sizeOf(context).width >= 720;
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(catalogProvider),
            child: GridView.count(
              padding: const EdgeInsets.all(AppSpace.lg),
              crossAxisCount: wide ? 3 : 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.8,
              children: [
                for (final m in models)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: ModelPhoto(modelId: m.id, height: 400)),
                      const SizedBox(height: AppSpace.sm),
                      Text(
                        context.tr(m.name),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: AppFont.bodyLarge,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
