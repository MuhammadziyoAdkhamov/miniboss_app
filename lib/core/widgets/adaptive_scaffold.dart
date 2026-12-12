import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/user.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/buyurtma/data/order_seen.dart';
import '../../features/home/presentation/boss/boss_drawer.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import 'kit.dart';
import 'logout.dart';
import 'ui.dart';
import '../theme/tokens.dart';

class AppDestination {
  const AppDestination({
    required this.path,
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.badge = 0,
  });
  final String path;
  final String label;
  final IconData icon;
  final IconData activeIcon;

  /// Yorliqdagi qizil raqam (0 bo'lsa ko'rinmaydi).
  final int badge;
}

List<AppDestination> destinationsFor(BuildContext context, Role role) {
  final l = context.l10n;
  AppDestination d(String p, String label, IconData i, IconData a) =>
      AppDestination(path: p, label: label, icon: i, activeIcon: a);
  final home = d(
    Routes.home,
    l.dashboard,
    CupertinoIcons.house,
    CupertinoIcons.house_fill,
  );
  final mySalary = d(
    Routes.mySalary,
    l.mySalary,
    CupertinoIcons.creditcard,
    CupertinoIcons.creditcard_fill,
  );
  final sale = d(
    Routes.sale,
    l.toSales,
    CupertinoIcons.bag,
    CupertinoIcons.bag_fill,
  );
  final warehouse = d(
    Routes.fabric,
    l.warehouse,
    CupertinoIcons.cube_box,
    CupertinoIcons.cube_box_fill,
  );
  final purchases = d(
    Routes.expenses,
    l.purchases,
    CupertinoIcons.cart,
    CupertinoIcons.cart_fill,
  );
  return switch (role) {
    Role.bos => [home],
    // Asosiy boshqaruvchi omborni ham boshqaradi (mato + bozorlik).
    Role.admin => [home, warehouse, purchases],
    Role.boshqaruvchi => [
      home,
      d(
        Routes.photos,
        l.photos,
        CupertinoIcons.photo,
        CupertinoIcons.photo_fill,
      ),
      d(
        Routes.orders,
        l.orders,
        CupertinoIcons.doc_text,
        CupertinoIcons.doc_text_fill,
      ),
    ],
    Role.sotuvchi => [
      home,
      sale,
      d(
        Routes.sales,
        l.mySalesShort,
        CupertinoIcons.list_bullet,
        CupertinoIcons.list_bullet,
      ),
      mySalary,
    ],
    Role.omborchi => [home, warehouse, purchases],
    Role.tikuvchi => [
      home,
      d(
        Routes.myWork,
        l.myWork,
        CupertinoIcons.scissors,
        CupertinoIcons.scissors,
      ),
      mySalary,
    ],
  };
}

Widget _badged(AppDestination e, IconData icon) => e.badge > 0
    ? Badge(label: Text('${e.badge}'), child: Icon(icon))
    : Icon(icon);

class AppShell extends ConsumerWidget {
  const AppShell({
    super.key,
    required this.title,
    required this.activePath,
    required this.child,
    this.actions = const [],
    this.fab,
    this.onBack,
  });

  /// Orqaga bosilganda sahifaning o'z qadami (masalan, ishchini tanlashga qaytish).
  final VoidCallback? onBack;

  final String title;
  final String activePath;
  final Widget child;
  final List<Widget> actions;
  final Widget? fab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authProvider);
    if (state is! AuthLoggedIn) return const SizedBox.shrink();
    final role = state.user.role;
    final unseen = ref.watch(unseenOrdersCountProvider);
    final all = [
      for (final e in destinationsFor(context, role))
        e.path == Routes.orders && unseen > 0
            ? AppDestination(
                path: e.path,
                label: e.label,
                icon: e.icon,
                activeIcon: e.activeIcon,
                badge: unseen,
              )
            : e,
    ];
    final wide = isWide(context) && all.length > 1;
    final selectedPath =
        {
          Routes.cutting,
          Routes.sewing,
          Routes.packaging,
          Routes.todayEntries,
        }.contains(activePath)
        ? Routes.home
        : activePath;
    final selected = all.indexWhere((e) => e.path == selectedPath);
    final index = selected < 0 ? 0 : selected;

    final isRoot = all.any((e) => e.path == activePath);
    final canPop = Navigator.of(context).canPop();
    final showBack = onBack != null || !isRoot || canPop;
    void back() {
      if (onBack != null) {
        onBack!();
      } else if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        GoRouter.maybeOf(context)?.go(Routes.home);
      }
    }

    final appBar = AppBar(
      automaticallyImplyLeading: false,
      leading: showBack
          ? IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              iconSize: 30,
              onPressed: back,
              icon: const Icon(CupertinoIcons.back),
            )
          // Boshliq: asosiy sahifalarda ≡ menyu.
          : role == Role.bos
          ? Builder(
              builder: (ctx) => IconButton(
                iconSize: 30,
                tooltip: MaterialLocalizations.of(ctx).openAppDrawerTooltip,
                onPressed: () => Scaffold.of(ctx).openDrawer(),
                icon: const Icon(CupertinoIcons.line_horizontal_3),
              ),
            )
          : null,
      title: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(title, maxLines: 1),
      ),
      actions: [
        ...actions,
        if (!wide)
          Padding(
            padding: const EdgeInsets.only(right: AppSpace.md),
            child: GestureDetector(
              onTap: () => context.push(Routes.profile),
              child: Semantics(
                button: true,
                label: context.l10n.profile,
                child: Avatar(name: state.user.fio, radius: 18),
              ),
            ),
          ),
      ],
    );

    final body = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: child,
      ),
    );

    Widget guard(Widget page) => PopScope(
      canPop: onBack == null && (isRoot || canPop),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back();
      },
      child: page,
    );

    if (wide) {
      final extended = MediaQuery.sizeOf(context).width >= 1100;
      return guard(
        Scaffold(
          appBar: appBar,
          floatingActionButton: fab,
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: index,
                extended: extended,
                labelType: extended
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                trailing: Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.lg),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: context.l10n.profile,
                            onPressed: () => context.push(Routes.profile),
                            icon: Avatar(name: state.user.fio, radius: 18),
                          ),
                          IconButton(
                            tooltip: context.l10n.logout,
                            onPressed: () => confirmLogout(context, ref),
                            icon: const Icon(CupertinoIcons.square_arrow_right),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                destinations: [
                  for (final e in all)
                    NavigationRailDestination(
                      icon: _badged(e, e.icon),
                      selectedIcon: _badged(e, e.activeIcon),
                      label: Text(e.label),
                    ),
                ],
                onDestinationSelected: (i) => context.go(all[i].path),
              ),
              const VerticalDivider(width: 0.5, thickness: 0.5),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }

    return guard(
      Scaffold(
        appBar: appBar,
        drawer: role == Role.bos ? const BossDrawer() : null,
        floatingActionButton: fab,
        body: body,
        bottomNavigationBar: all.length < 2
            ? null
            : CupertinoTabBar(
                currentIndex: index,
                height: 66,
                iconSize: 30,
                activeColor: context.appPalette.accent,
                inactiveColor: context.appPalette.gray,
                items: [
                  for (final e in all)
                    BottomNavigationBarItem(
                      icon: _badged(e, e.icon),
                      activeIcon: _badged(e, e.activeIcon),
                      label: e.label,
                    ),
                ],
                onTap: (i) => context.go(all[i].path),
              ),
      ),
    );
  }
}
