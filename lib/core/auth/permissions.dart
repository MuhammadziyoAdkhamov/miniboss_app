import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_repository.dart';
import 'role.dart';
import 'session.dart';
import 'user.dart';

/// Managerlarga Ombor yozish va Statistika huquqi (mijoz so'rovi 16.12).
///
/// Hozirgi server buni rad etadi: Bosh manager xomashyo, xarajat qo'sha
/// olmaydi va statistika ochilmaydi ("Bu amalga ruxsatingiz yo'q"). Shuning
/// uchun o'chiq (TZ: Bosh managerda Ombor faqat ko'rish, Statistika yo'q).
/// Backendchi ruxsat bergach `true` qilinadi, boshqa o'zgarish kerak emas.
/// Hujjat: `docs/BACKEND_V2_TALAB.md`.
const kManagersWideAccess = false;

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
  profile('/profile');

  const AppSection(this.path);

  final String path;

  /// Ombor ichidagi bo'limlar.
  static const warehouseChildren = [rawMaterials, expenses, stock];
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
      AppSection.sales,
      AppSection.stats,
    ],
    more: [
      AppSection.warehouse,
      AppSection.workers,
      AppSection.models,
      AppSection.payroll,
      AppSection.cash,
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

/// Rol shu bo'limga kira oladimi.
bool canAccess(Role role, AppSection section) {
  if (section == AppSection.profile) return true;
  final menu = menuFor(role).all;
  if (menu.contains(section)) return true;
  if (AppSection.warehouseChildren.contains(section)) {
    return menu.contains(AppSection.warehouse);
  }
  return false;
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
