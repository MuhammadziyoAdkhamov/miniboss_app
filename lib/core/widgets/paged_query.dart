import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/dio_client.dart';
import '../api/page.dart';
import 'paged_list.dart';

/// Sahifali ro'yxat so'rovi: yo'l + filtrlar. Teng filtrlar — bitta
/// provider nusxasi (kesh); filtr o'zgarsa yangi ro'yxat yuklanadi.
class PagedQuery {
  PagedQuery(this.path, Map<String, dynamic> params, this.fromJson)
    : params = {
        for (final e in params.entries)
          if (e.value != null && e.value != '') e.key: e.value,
      };

  final String path;
  final Map<String, dynamic> params;
  final Object Function(Map<String, dynamic>) fromJson;

  String get _key {
    final keys = params.keys.toList()..sort();
    return '$path?${keys.map((k) => '$k=${params[k]}').join('&')}';
  }

  @override
  bool operator ==(Object other) => other is PagedQuery && other._key == _key;

  @override
  int get hashCode => _key.hashCode;
}

class PagedQueryNotifier extends PagedNotifier<Object, PagedQuery> {
  PagedQueryNotifier(super.arg);

  @override
  Future<PageOut<Object>> fetchPage(int page, int limit) async {
    final json = await ref
        .read(apiClientProvider)
        .get<Map<String, dynamic>>(
          arg.path,
          query: {...arg.params, 'page': page, 'limit': limit},
        );
    return PageOut.fromJson(json, arg.fromJson);
  }
}

/// Har qanday `PageOut` endpoint uchun ro'yxat.
///
/// autoDispose: ekran yopilsa ro'yxat xotiradan o'chadi. Har ochilganda
/// serverdan yangisi keladi va oldingi foydalanuvchi ro'yxati (masalan,
/// tannarxli sotuvlar) keyingisiga ko'rinmaydi.
final pagedProvider = AsyncNotifierProvider.autoDispose
    .family<PagedQueryNotifier, PagedState<Object>, PagedQuery>(
      PagedQueryNotifier.new,
    );

/// Saqlashdan keyin barcha sahifali ro'yxatlarni yangilash.
void invalidateLists(WidgetRef ref) => ref.invalidate(pagedProvider);

/// [PagedQuery] bo'yicha ro'yxat: pull-to-refresh, keyingi sahifa, 4 holat.
class QueryList<T> extends ConsumerWidget {
  const QueryList({
    super.key,
    required this.query,
    required this.itemBuilder,
    required this.empty,
    this.header,
    this.separated = true,
    this.gridItemBuilder,
  });

  final PagedQuery query;
  final Widget Function(BuildContext context, T item)? gridItemBuilder;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Widget empty;
  final Widget? header;
  final bool separated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(pagedProvider(query));
    final notifier = ref.read(pagedProvider(query).notifier);
    return PagedListView<Object>(
      value: value,
      header: header,
      separated: separated,
      empty: empty,
      onRefresh: notifier.refresh,
      onLoadMore: notifier.loadMore,
      itemBuilder: (context, item) => itemBuilder(context, item as T),
      gridItemBuilder: gridItemBuilder == null
          ? null
          : (context, item) => gridItemBuilder!(context, item as T),
    );
  }
}
