import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/models/catalog.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import 'model_photo.dart';
import '../../../core/theme/tokens.dart';

/// Hamma model rasmlari bir joyda: bosilsa katta ko'rinadi.
class PhotosScreen extends ConsumerWidget {
  const PhotosScreen({super.key});

  /// Bitta katakning eng kichik eni: telefonda 2, planshetda 3–4 ustun.
  static const double _minTile = 160;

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
          return RefreshIndicator.adaptive(
            onRefresh: () async => ref.invalidate(catalogProvider),
            child: LayoutBuilder(
              builder: (context, box) {
                final width = box.maxWidth - AppSpace.lg * 2;
                final cols = (width / _minTile).floor().clamp(2, 4);
                return GridView.builder(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    AppSpace.lg,
                    AppSpace.xs,
                    AppSpace.lg,
                    AppSpace.xxl + MediaQuery.paddingOf(context).bottom,
                  ),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: AppSpace.md,
                    crossAxisSpacing: AppSpace.md,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: models.length,
                  itemBuilder: (_, i) => _PhotoTile(model: models[i]),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// Oq katak: rasm (bosilsa butun ekranda) va ostida model nomi.
class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.model});
  final CatalogItem model;

  @override
  Widget build(BuildContext context) => Material(
    color: context.appPalette.surface,
    borderRadius: BorderRadius.circular(AppRadius.md),
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: const EdgeInsets.all(AppSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Balandlik katta: rasm katakni to'ldiradi (Expanded o'zi qisadi).
          Expanded(child: ModelPhoto(modelId: model.id, height: 400)),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.xs,
              AppSpace.sm,
              AppSpace.xs,
              AppSpace.xs,
            ),
            child: Text(
              context.tr(model.name),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFont.bodyLarge,
                fontWeight: FontWeight.w700,
                color: context.appPalette.text,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
