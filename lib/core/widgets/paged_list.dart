import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_colors.dart';
import '../api/api_config.dart';
import '../api/page.dart';
import 'async_body.dart';
import 'failure_text.dart';

/// Sahifali ro'yxat holati.
class PagedState<T> {
  const PagedState({
    required this.items,
    required this.total,
    required this.page,
    this.loadingMore = false,
  });

  final List<T> items;
  final int total;
  final int page;
  final bool loadingMore;

  bool get hasMore => items.length < total;

  PagedState<T> copyWith({
    List<T>? items,
    int? total,
    int? page,
    bool? loadingMore,
  }) => PagedState(
    items: items ?? this.items,
    total: total ?? this.total,
    page: page ?? this.page,
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

/// `page` / `limit` bilan yuklanadigan ro'yxat. [A] — filtrlar (family
/// argumenti): filtr o'zgarsa ro'yxat birinchi sahifadan qayta yuklanadi.
abstract class PagedNotifier<T, A> extends AsyncNotifier<PagedState<T>> {
  PagedNotifier(this.arg);

  final A arg;

  Future<PageOut<T>> fetchPage(int page, int limit);

  @override
  Future<PagedState<T>> build() async {
    final p = await fetchPage(1, kPageLimit);
    return PagedState(items: p.items, total: p.total, page: 1);
  }

  /// Pastga aylantirilganda keyingi sahifa.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.loadingMore || !current.hasMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final p = await fetchPage(current.page + 1, kPageLimit);
      if (!ref.mounted) return;
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...p.items],
          total: p.total,
          page: current.page + 1,
          loadingMore: false,
        ),
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = AsyncData(current.copyWith(loadingMore: false));
    }
  }

  /// Pastga tortib yangilash va saqlashdan keyin.
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {}
  }
}

/// [PagedNotifier] uchun ro'yxat: pull-to-refresh, keyingi sahifa,
/// to'rt holat.
class PagedListView<T> extends StatelessWidget {
  const PagedListView({
    super.key,
    required this.value,
    required this.itemBuilder,
    required this.onRefresh,
    required this.onLoadMore,
    required this.empty,
    this.separated = true,
    this.padding = const EdgeInsets.only(bottom: 96),
    this.header,
    this.isSectionHeader,
    this.gridItemBuilder,
  });

  /// iOS "inset grouped" ro'yxatda guruhni ajratuvchi sarlavha qatori
  /// (masalan, oy nomi). Sarlavha oq kartadan tashqarida chiziladi.
  final bool Function(T item)? isSectionHeader;

  final AsyncValue<PagedState<T>> value;

  /// Berilsa, kenglik >= 600 da ro'yxat o'rniga katak (grid) ko'rinadi.
  final Widget Function(BuildContext context, T item)? gridItemBuilder;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final Widget empty;
  final bool separated;
  final EdgeInsets padding;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return AsyncBody<PagedState<T>>(
      value: value,
      onRetry: onRefresh,
      isEmpty: (s) => s.items.isEmpty && header == null,
      empty: RefreshIndicator(
        onRefresh: onRefresh,
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(height: c.maxHeight, child: empty),
          ),
        ),
      ),
      data: (s) {
        final extra = (header != null ? 1 : 0);
        final showEmpty = s.items.isEmpty;
        final grid = gridItemBuilder;
        if (grid != null &&
            !showEmpty &&
            MediaQuery.sizeOf(context).width >= 600) {
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n.metrics.extentAfter < 400) onLoadMore();
                return false;
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  if (header != null) SliverToBoxAdapter(child: header),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    sliver: SliverGrid.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 220,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.78,
                          ),
                      itemCount: s.items.length,
                      itemBuilder: (context, i) => grid(context, s.items[i]),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: s.hasMore
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : SizedBox(height: padding.bottom),
                  ),
                ],
              ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.metrics.extentAfter < 400) onLoadMore();
              return false;
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: padding.add(const EdgeInsets.only(top: 12)),
              itemCount:
                  extra +
                  (showEmpty ? 1 : s.items.length) +
                  (s.hasMore ? 1 : 0),
              itemBuilder: (context, i) {
                if (header != null && i == 0) return header!;
                final idx = i - extra;
                if (showEmpty && idx == 0) {
                  return SizedBox(height: 320, child: empty);
                }
                if (idx >= s.items.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CupertinoActivityIndicator()),
                  );
                }
                final item = s.items[idx];
                final child = itemBuilder(context, item);
                if (!separated) return child;
                bool isHead(int j) =>
                    isSectionHeader != null && isSectionHeader!(s.items[j]);
                if (isHead(idx)) return child;
                final first = idx == 0 || isHead(idx - 1);
                final last = idx == s.items.length - 1 || isHead(idx + 1);
                return _GroupedCell(first: first, last: last, child: child);
              },
            ),
          ),
        );
      },
    );
  }
}

/// Saqlash/o'chirishdan keyin xatoni ko'rsatib, ro'yxatni yangilash uchun.
Future<bool> runAction(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
}) async {
  try {
    await action();
    if (context.mounted && success != null) showSnack(context, success);
    return true;
  } catch (e) {
    if (context.mounted) showFailure(context, e);
    return false;
  }
}

/// iOS "inset grouped" katak: oq fon, chetlardan 16, guruh boshi va oxiri
/// yumaloq, qatorlar orasida ingichka chiziq.
class _GroupedCell extends StatelessWidget {
  const _GroupedCell({
    required this.first,
    required this.last,
    required this.child,
  });

  final bool first;
  final bool last;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    const r = Radius.circular(12);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, last ? 16 : 0),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(
          top: first ? r : Radius.zero,
          bottom: last ? r : Radius.zero,
        ),
        child: Material(
          color: palette.surface,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!first)
                Divider(
                  height: 0.5,
                  thickness: 0.5,
                  indent: 16,
                  color: palette.outline,
                ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
