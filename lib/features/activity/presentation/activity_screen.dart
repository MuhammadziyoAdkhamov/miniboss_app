import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/auth/role.dart';
import '../../../core/auth/session.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/date_range.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../core/widgets/ios_kit.dart' show unbroken;
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../../routing/menu.dart';
import '../../../theme/tokens.dart';
import '../../stats/presentation/stats_view.dart';
import '../../stats/stats_strings.dart';
import '../domain/activity.dart';

/// Faoliyat lentasi: kim, qachon, nima qildi (sana va filial filtri).
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  DateTimeRange? _range;
  ({int id, String name})? _user;

  Future<void> _pickUser(PagedQuery query) async {
    final users = <int, String>{};
    try {
      final page = await ref.read(usersRepositoryProvider).list({'limit': 200});
      for (final u in page.items) {
        users[u.id] = u.fullName;
      }
    } catch (_) {
      // Ruxsat bo'lmasa, lentadagi foydalanuvchilardan olinadi.
      final loaded = ref.read(pagedProvider(query)).value?.items ?? const [];
      for (final e in loaded.whereType<ActivityEntry>()) {
        if (e.userId != null) users[e.userId!] = e.userName ?? '#${e.userId}';
      }
    }
    if (!mounted) return;
    final entries = users.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final picked = await showModalBottomSheet<MapEntry<int, String>>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final e in entries)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(e.value),
                onTap: () => Navigator.of(context).pop(e),
              ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) {
      setState(() => _user = (id: picked.key, name: picked.value));
    }
  }

  Future<void> _pickRange() async {
    final picked = await pickDayOrRange(context, _range);
    if (picked == null || !mounted) return;
    setState(() => _range = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final filialId = ref.watch(selectedFilialProvider);
    final range = _range;
    final query = PagedQuery('/activity', {
      'filial_id': filialId,
      'user_id': _user?.id,
      'from': range == null ? null : apiDate(range.start),
      'to': range == null ? null : apiDate(range.end),
    }, ActivityEntry.fromJson);
    return SectionScaffold(
      section: AppSection.activity,
      title: l.sectionActivity,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.sm,
              AppSpace.lg,
              AppSpace.xs,
            ),
            child: Row(
              children: [
                InputChip(
                  avatar: const Icon(Icons.date_range, size: 18),
                  label: Text(
                    range == null ? StatsStrings.anyDate : rangeText(range),
                  ),
                  selected: range != null,
                  onPressed: _pickRange,
                  onDeleted: range == null
                      ? null
                      : () => setState(() => _range = null),
                  deleteButtonTooltipMessage: StatsStrings.clear,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: InputChip(
                    avatar: const Icon(Icons.person_outline, size: 18),
                    label: Text(
                      _user?.name ?? 'Foydalanuvchi',
                      overflow: TextOverflow.ellipsis,
                    ),
                    selected: _user != null,
                    onPressed: () => _pickUser(query),
                    onDeleted: _user == null
                        ? null
                        : () => setState(() => _user = null),
                    deleteButtonTooltipMessage: StatsStrings.clear,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: QueryList<ActivityEntry>(
              query: query,
              empty: const EmptyState(
                text: StatsStrings.activityEmpty,
                icon: Icons.history,
              ),
              itemBuilder: (context, e) => _ActivityTile(entry: e),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityTile extends ConsumerWidget {
  const _ActivityTile({required this.entry});

  final ActivityEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final theme = Theme.of(context);
    final hidePrice = isManagerRole(ref.watch(currentUserProvider)?.role);
    final filials = ref.watch(filialsProvider).value ?? const [];

    String? roleText;
    final r = entry.role;
    if (r != null && r.isNotEmpty) {
      roleText = r;
      for (final v in Role.values) {
        if (v.apiValue == r) roleText = roleLabel(l, v);
      }
    }
    String? filialText;
    final fid = entry.filialId;
    if (fid != null) {
      filialText = '${StatsStrings.filial} $fid';
      for (final f in filials) {
        if (f.id == fid) filialText = f.name;
      }
    }
    final at = DateTime.tryParse(entry.at);
    // Kim (1-qator) va qachon (2-qator) alohida.
    final who = [
      entry.userName,
      roleText,
      filialText,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
    final when = at == null ? entry.at : formatDateTime(at);
    final meta = [who, when].where((s) => s.isNotEmpty).join('\n');

    final hasDiff =
        (entry.before?.isNotEmpty ?? false) ||
        (entry.after?.isNotEmpty ?? false);
    return ListTile(
      title: Text(unbroken(_moneyText(entry.text))),
      subtitle: Text(
        unbroken(meta),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      onTap: hasDiff
          ? () => _showChanges(context, entry, hidePrice: hidePrice)
          : null,
    );
  }
}

/// Server matnidagi "100000 UZS" / "12.5 USD" → "100 000 so'm" / "$12,50".
String _moneyText(String text) => text.replaceAllMapped(
  RegExp(r'(-?\d+(?:\.\d+)?) (UZS|USD)\b'),
  (m) => formatMoney(m[1]!, m[2]!),
);

String _fmt(String key, Object? v) {
  if (v == null) return '—';
  if (v is Map || v is List) {
    try {
      return jsonEncode(v);
    } catch (_) {
      return v.toString();
    }
  }
  return formatStatValue(key, v);
}

/// Xomashyo narxi: managerlarga ko'rsatilmaydi.
const _priceKeys = {'price_per_kg', 'total_uzs', 'rate', 'rate_is_fallback'};

void _showChanges(
  BuildContext context,
  ActivityEntry e, {
  required bool hidePrice,
}) {
  final before = e.before ?? const <String, dynamic>{};
  final after = e.after ?? const <String, dynamic>{};
  final keys = <String>{...before.keys, ...after.keys}.where((k) {
    if (hidePrice && e.entity == 'raw_material' && _priceKeys.contains(k)) {
      return false;
    }
    final a = before[k];
    final b = after[k];
    try {
      return jsonEncode(a) != jsonEncode(b);
    } catch (_) {
      return a.toString() != b.toString();
    }
  }).toList();

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      final theme = Theme.of(context);
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            0,
            AppSpace.lg,
            AppSpace.xl,
          ),
          children: [
            Text(StatsStrings.changes, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpace.xs),
            Text(e.text, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpace.md),
            if (keys.isEmpty) const Text(StatsStrings.noChanges),
            for (final k in keys)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      humanizeKey(k),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpace.xxs),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: _fmt(k, before[k]),
                            style: TextStyle(
                              color: theme.colorScheme.error,
                              decoration: before.containsKey(k)
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          const TextSpan(text: '  →  '),
                          TextSpan(
                            text: _fmt(k, after[k]),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    },
  );
}
