import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/auth/permissions.dart';
import '../core/auth/session.dart';
import '../core/auth/user.dart';
import '../core/widgets/banners.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/stage_style.dart';
import 'menu.dart';

/// Kenglik chegarasi: undan tor — telefon (pastki menyu).
const double kWideBreakpoint = 600;

bool isWide(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kWideBreakpoint;

/// Rolga qarab menyu: telefonda pastki menyu (+ "Yana"), keng ekranda
/// chapda NavigationRail.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return child;
    // Android "orqaga": bo'limdan avval bosh sahifaga, keyin ilovadan chiqish.
    final home = homeFor(user.role).path;
    return PopScope(
      canPop: location == home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack(context, user);
      },
      // iPhone'da orqaga tugmasi yo'q: chap chetdan o'ngga surilsa ham
      // orqaga qaytadi (ichki sahifalarda o'z Cupertino surishi ishlaydi).
      child: EdgeSwipeBack(
        enabled: location != home,
        onBack: () => _goBack(context, user),
        child: _content(context, user),
      ),
    );
  }

  /// Bo'limdan orqaga: "Yana" yoki Pul/Ombor ro'yxatiga, aks holda bosh sahifa.
  void _goBack(BuildContext context, User user) {
    final home = homeFor(user.role).path;
    if (location == home) return;
    // "Yana" ichidagi bo'limdan — avval "Yana" ro'yxatiga.
    final cur = sectionForLocation(location);
    final fromMore =
        !isWide(context) &&
        cur != null &&
        menuFor(user.role).more.contains(cur) &&
        location == cur.path;
    // Pul yoki Ombor ichidan — avval o'sha ro'yxatga.
    final parent = cur == null || location != cur.path
        ? null
        : parentOf(user.role, cur);
    context.go(
      parent != null
          ? parent.path
          : fromMore
          ? '/more'
          : home,
    );
  }

  Widget _content(BuildContext context, User user) {
    final l = AppL10n.of(context);
    final menu = menuFor(user.role);
    final current = sectionForLocation(location);
    final parent = current == null ? null : parentOf(user.role, current);
    final isMore = location.startsWith('/more');

    if (isWide(context)) {
      final items = [...menu.all, AppSection.profile];
      var index = current == null ? -1 : items.indexOf(current);
      if (index < 0 && parent != null) index = items.indexOf(parent);
      return Scaffold(
        body: Row(
          children: [
            LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight),
                  child: IntrinsicHeight(
                    child: NavigationRail(
                      extended: MediaQuery.sizeOf(context).width >= 1100,
                      labelType: MediaQuery.sizeOf(context).width >= 1100
                          ? NavigationRailLabelType.none
                          : NavigationRailLabelType.all,
                      selectedIndex: index < 0 ? null : index,
                      onDestinationSelected: (i) => context.go(items[i].path),
                      destinations: [
                        for (final s in items)
                          NavigationRailDestination(
                            icon: Icon(sectionIcon(s)),
                            selectedIcon: Icon(sectionActiveIcon(s)),
                            label: Text(sectionLabel(l, s)),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    final hasMore = menu.more.isNotEmpty;
    final primary = menu.primary;
    var index = current == null ? -1 : primary.indexOf(current);
    if (index < 0 && parent != null) index = primary.indexOf(parent);
    if (index < 0 && hasMore && (isMore || current != null)) {
      index = primary.length;
    }
    return Scaffold(
      body: child,
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.15,
        child: CupertinoTabBar(
          currentIndex: index < 0 ? 0 : index,
          height: 66,
          iconSize: 30,
          activeColor: context.appPalette.accent,
          inactiveColor: context.appPalette.gray,
          backgroundColor: context.appPalette.surface.withValues(alpha: 0.96),
          onTap: (i) {
            if (i < primary.length) {
              context.go(primary[i].path);
            } else {
              context.go('/more');
            }
          },
          items: [
            for (final s in primary)
              BottomNavigationBarItem(
                icon: Icon(sectionIcon(s)),
                activeIcon: Icon(sectionActiveIcon(s)),
                label: tabLabel(l, s),
              ),
            if (hasMore)
              BottomNavigationBarItem(
                icon: const Icon(CupertinoIcons.ellipsis_circle),
                activeIcon: const Icon(CupertinoIcons.ellipsis_circle_fill),
                label: l.commonMore,
              ),
          ],
        ),
      ),
    );
  }
}

/// Bo'lim ekrani: sarlavha, filial tanlagich, profil tugmasi,
/// "Faqat ko'rish" belgisi. Ko'rish rejimida FAB yashiriladi.
class SectionScaffold extends ConsumerWidget {
  const SectionScaffold({
    super.key,
    required this.section,
    required this.title,
    required this.body,
    this.fab,
    this.actions = const [],
    this.bottom,
    this.showFilialPicker = true,
  });

  final AppSection section;
  final String title;
  final Widget body;
  final Widget? fab;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;
  final bool showFilialPicker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readOnly = ref.watch(readOnlyProvider(section));
    final user = ref.watch(currentUserProvider);
    final pick = showFilialPicker && user != null && canPickFilial(user.role);
    // "Yana" ichidagi bo'limlar va Profilda chapda orqaga strelka: telefonda
    // pastki menyuda bu bo'lim yo'q, qayerdan kelgani ko'rinib tursin.
    final menu = user == null ? null : menuFor(user.role);
    final back =
        menu != null &&
            !isWide(context) &&
            !menu.primary.contains(section) &&
            section != homeFor(user!.role)
        ? (parentOf(user.role, section) != null
              ? parentOf(user.role, section)!.path
              : menu.more.contains(section)
              ? '/more'
              : homeFor(user.role).path)
        : null;
    return Scaffold(
      appBar: AppBar(
        leading: back == null
            ? null
            : IconButton(
                tooltip: 'Orqaga',
                icon: const Icon(CupertinoIcons.back, size: 28),
                onPressed: () => context.go(back),
              ),
        automaticallyImplyLeading: back == null,
        titleSpacing: back == null ? null : 0,
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(title),
        ),
        bottom: bottom,
        actions: [
          ...actions,
          if (pick) const FilialPicker(),
          // Ichki bo'limda joy sarlavhaga: profil "Yana" ro'yxatida bor.
          if (section != AppSection.profile && back == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Semantics(
                button: true,
                label: AppL10n.of(context).sectionProfile,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => context.go(AppSection.profile.path),
                  child: Avatar(name: user?.fullName ?? ''),
                ),
              ),
            ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: readOnly ? null : fab,
      body: Column(
        children: [
          const OfflineBanner(),
          if (readOnly) const ReadOnlyBanner(),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: body,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tepadagi filial tanlovi (Boshliq: Hammasi/1/2/3; Bosh manager: 1/2/3).
class FilialPicker extends ConsumerWidget {
  const FilialPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final user = ref.watch(currentUserProvider);
    final filials = ref.watch(filialsProvider).value ?? const [];
    final selected = ref.watch(selectedFilialProvider);
    if (user == null) return const SizedBox.shrink();
    final allowAll = user.role.name == 'boss';
    String nameOf(int? id) {
      if (id == null) return l.filialAll;
      for (final f in filials) {
        if (f.id == id) return f.name;
      }
      return '$id';
    }

    return PopupMenuButton<int>(
      tooltip: l.filialLabel,
      initialValue: selected ?? 0,
      onSelected: (v) =>
          ref.read(selectedFilialProvider.notifier).select(v == 0 ? null : v),
      itemBuilder: (_) => [
        if (allowAll) PopupMenuItem(value: 0, child: Text(l.filialAll)),
        for (final f in filials)
          PopupMenuItem(value: f.id, child: Text(f.name)),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Chip(
          avatar: const Icon(Icons.store_outlined, size: 18),
          label: Text(nameOf(selected)),
        ),
      ),
    );
  }
}

/// Chap chetdan o'ngga surish: [onBack] chaqiriladi.
///
/// Ichki (push qilingan) sahifalarning o'z surish imo-ishorasi chuqurroqda
/// turgani uchun avval o'sha ishlaydi; bu faqat bo'lim sahifalarida kerak.
class EdgeSwipeBack extends StatefulWidget {
  const EdgeSwipeBack({
    super.key,
    required this.enabled,
    required this.onBack,
    required this.child,
  });

  final bool enabled;
  final VoidCallback onBack;
  final Widget child;

  @override
  State<EdgeSwipeBack> createState() => _EdgeSwipeBackState();
}

class _EdgeSwipeBackState extends State<EdgeSwipeBack> {
  double _dx = 0;

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return Stack(
      children: [
        widget.child,
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: 24,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: (_) => _dx = 0,
            onHorizontalDragUpdate: (d) => _dx += d.delta.dx,
            onHorizontalDragEnd: (d) {
              final v = d.primaryVelocity ?? 0;
              if (_dx > 80 || v > 600) widget.onBack();
              _dx = 0;
            },
          ),
        ),
      ],
    );
  }
}
