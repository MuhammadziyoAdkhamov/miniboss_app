import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_repository.dart';
import 'role.dart';
import 'session.dart';
import 'user.dart';

/// Managerlarga Ombor yozish va Statistika huquqi (mijoz so'rovi 16.12).
///
/// Server 16.12 da ruxsat berdi: Bosh manager o'z filialida yozadi,
/// Yordamchi faqat o'z filiali statistikasini ko'radi. Tannarx va foyda faqat
/// Boshliqda.
const kManagersWideAccess = true;

/// Bosh manager yoki yordamchi: ularga sotuv, tannarx va xomashyo xaridi
/// puli ko'rsatilmaydi (egasining qarori, 16.12). Xarajat va oylik ochiq.
bool isManagerRole(Role? role) =>
    role == Role.headManager || role == Role.assistantManager;

/// Ilova bo'limlari. Har biri bitta marshrut.
enum AppSection {
  home('/home'),
  stats('/stats'),
  production('/batches'),
  warehouse('/warehouse'),
  rawMaterials('/raw-materials'),
  expenses('/expenses'),
  stock('/stock'),
  workers('/workers'),
  models('/models'),
  payroll('/payroll'),
  sales('/sales'),
  sellerStock('/seller-stock'),
  clients('/clients'),
  users('/users'),
  activity('/activity'),
  cash('/cash'),
  money('/money'),
  profile('/profile');

  const AppSection(this.path);

  final String path;

  /// Ombor ichidagi bo'limlar.
  static const warehouseChildren = [rawMaterials, expenses, stock, sellerStock];

  /// Pul ichidagi bo'limlar.
  static const moneyChildren = [cash, sales, payroll, expenses];
}

/// Rol menyusi (TZ 4-bo'lim): telefonda pastki menyu va "Yana".
class RoleMenu {
  const RoleMenu({required this.primary, this.more = const []});

  /// Pastki menyu (ko'pi bilan 4 ta + "Yana", yoki "Yana"siz 5 ta).
  final List<AppSection> primary;

  /// "Yana" ichidagilar.
  final List<AppSection> more;

  List<AppSection> get all => [...primary, ...more];
}

RoleMenu menuFor(Role role) => switch (role) {
  Role.boss => const RoleMenu(
    primary: [
      AppSection.home,
      AppSection.production,
      AppSection.money,
      AppSection.warehouse,
    ],
    more: [
      AppSection.stats,
      AppSection.workers,
      AppSection.models,
      AppSection.users,
      AppSection.activity,
    ],
  ),
  Role.headManager => const RoleMenu(
    primary: [
      AppSection.home,
      AppSection.production,
      AppSection.workers,
      AppSection.payroll,
    ],
    more: [
      AppSection.models,
      AppSection.warehouse,
      if (kManagersWideAccess) AppSection.stats,
      AppSection.activity,
    ],
  ),
  Role.assistantManager => const RoleMenu(
    primary: [
      AppSection.home,
      AppSection.production,
      AppSection.rawMaterials,
      AppSection.payroll,
    ],
    more: [
      AppSection.workers,
      AppSection.models,
      AppSection.expenses,
      AppSection.stock,
      if (kManagersWideAccess) AppSection.stats,
    ],
  ),
  Role.storekeeper => const RoleMenu(
    primary: [
      AppSection.home,
      AppSection.rawMaterials,
      AppSection.expenses,
      AppSection.stock,
      AppSection.models,
    ],
  ),
  Role.seller => const RoleMenu(
    primary: [
      AppSection.home,
      AppSection.sales,
      AppSection.sellerStock,
      AppSection.clients,
    ],
  ),
};

/// Rolning bosh sahifasi: hamma rol uchun "Asosiy" (Boshliqda — umumiy
/// ko'rsatkichlar paneli).
AppSection homeFor(Role role) => AppSection.home;

/// Bo'lim menyuda o'zi bo'lmasa, qaysi umumiy tugma ichida turibdi:
/// Pul yoki Ombor. Menyuda o'zi bo'lsa yoki yopiq bo'lsa — `null`.
AppSection? parentOf(Role role, AppSection section) {
  final menu = menuFor(role).all;
  if (menu.contains(section)) return null;
  if (menu.contains(AppSection.money) &&
      AppSection.moneyChildren.contains(section)) {
    return AppSection.money;
  }
  if (menu.contains(AppSection.warehouse) &&
      AppSection.warehouseChildren.contains(section) &&
      // Sotuv narxlari Omborda faqat Boshliqqa (managerlarda sotuv yo'q).
      (section != AppSection.sellerStock || role == Role.boss)) {
    return AppSection.warehouse;
  }
  return null;
}

/// Pul yoki Ombor tugmasi ichidagi bo'limlar (shu rol uchun).
List<AppSection> childrenOf(Role role, AppSection parent) => [
  for (final s
      in parent == AppSection.money
          ? AppSection.moneyChildren
          : AppSection.warehouseChildren)
    if (parentOf(role, s) == parent) s,
];

/// Rol shu bo'limga kira oladimi.
bool canAccess(Role role, AppSection section) {
  if (section == AppSection.profile) return true;
  return menuFor(role).all.contains(section) || parentOf(role, section) != null;
}

/// Marshrut manzilidan bo'lim: `/users/5` → [AppSection.users].
AppSection? sectionForLocation(String location) {
  final path = Uri.parse(location).path;
  AppSection? best;
  for (final s in AppSection.values) {
    if (path == s.path || path.startsWith('${s.path}/')) {
      if (best == null || s.path.length > best.path.length) best = s;
    }
  }
  return best;
}

/// Bo'lim doim faqat ko'rish uchunmi (filialdan qat'i nazar).
bool _alwaysReadOnly(Role role, AppSection section) => switch (role) {
  Role.headManager =>
    !kManagersWideAccess &&
        (section == AppSection.warehouse ||
            AppSection.warehouseChildren.contains(section)),
  Role.storekeeper => section == AppSection.models,
  _ => false,
};

/// Rol + tanlangan filial bo'yicha ko'rish rejimi (TZ 4-bo'lim).
///
/// Bosh manager 2- yoki 3-filialni tanlasa hamma bo'lim faqat ko'rish.
bool isReadOnly({
  required Role role,
  required AppSection section,
  required int? selectedFilialId,
  required int? ownFilialId,
}) {
  if (section == AppSection.profile) return false;
  if (_alwaysReadOnly(role, section)) return true;
  if (role == Role.headManager &&
      selectedFilialId != null &&
      selectedFilialId != ownFilialId) {
    return true;
  }
  return false;
}

/// Filiallar ro'yxati (`GET /filials`).
final filialsProvider = FutureProvider<List<Filial>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.watch(authRepositoryProvider).filials();
});

/// Tepadagi filial tanlovi. `null` — "Hammasi" (faqat Boshliq).
///
/// Boshliq: standart "Hammasi". Bosh manager: o'z filiali (1).
/// Boshqa rollar filialni tanlamaydi — o'z filiali qaytadi.
class SelectedFilial extends Notifier<int?> {
  @override
  int? build() {
    final user = ref.watch(currentUserProvider);
    if (user == null || user.role == Role.boss) return null;
    return user.filialId;
  }

  void select(int? filialId) {
    final role = ref.read(currentUserProvider)?.role;
    if (role == Role.boss || role == Role.headManager) state = filialId;
  }
}

final selectedFilialProvider = NotifierProvider<SelectedFilial, int?>(
  SelectedFilial.new,
);

/// Rol filial tanlay oladimi (tepada tanlagich chiqadimi).
bool canPickFilial(Role role) => role == Role.boss || role == Role.headManager;

/// Shu bo'lim joriy foydalanuvchi uchun faqat ko'rish rejimidami.
final readOnlyProvider = Provider.family<bool, AppSection>((ref, section) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return true;
  return isReadOnly(
    role: user.role,
    section: section,
    selectedFilialId: ref.watch(selectedFilialProvider),
    ownFilialId: user.filialId,
  );
});

/// Yangi yozuv qaysi filialga yoziladi: tanlangan filial yoki o'z filiali.
/// `null` — Boshliq "Hammasi"ni tanlagan, formada filial so'raladi.
final createFilialProvider = Provider<int?>((ref) {
  final user = ref.watch(currentUserProvider);
  return ref.watch(selectedFilialProvider) ?? user?.filialId;
});
