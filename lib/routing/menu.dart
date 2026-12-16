import 'package:flutter/cupertino.dart';

import '../core/auth/permissions.dart';
import '../core/auth/role.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

String sectionLabel(AppL10n l, AppSection s) => switch (s) {
  AppSection.home => l.sectionHome,
  AppSection.stats => l.sectionStats,
  AppSection.production => l.sectionProduction,
  AppSection.warehouse => l.sectionWarehouse,
  AppSection.rawMaterials => l.sectionRawMaterials,
  AppSection.expenses => l.sectionExpenses,
  AppSection.stock => l.sectionStock,
  AppSection.workers => l.sectionWorkers,
  AppSection.models => l.sectionModels,
  AppSection.payroll => l.sectionPayroll,
  AppSection.sales => l.sectionSales,
  AppSection.sellerStock => l.sectionSellerStock,
  AppSection.clients => l.sectionClients,
  AppSection.users => l.sectionUsers,
  AppSection.activity => l.sectionActivity,
  AppSection.cash => 'Kassa',
  AppSection.money => 'Pul',
  AppSection.profile => l.sectionProfile,
};

/// Pastki menyu uchun qisqa nom (telefonda bir qatorga sig'adi).
String tabLabel(AppL10n l, AppSection s) => switch (s) {
  AppSection.home => 'Asosiy',
  AppSection.production => 'Ishlar',
  AppSection.stock => 'Tayyor',
  AppSection.sellerStock => 'Zaxira',
  _ => sectionLabel(l, s),
};

IconData sectionIcon(AppSection s) => switch (s) {
  AppSection.home => CupertinoIcons.house,
  AppSection.stats => CupertinoIcons.chart_bar,
  AppSection.production => CupertinoIcons.scissors,
  AppSection.warehouse => CupertinoIcons.cube_box,
  AppSection.rawMaterials => CupertinoIcons.layers,
  AppSection.expenses => CupertinoIcons.cart,
  AppSection.stock => CupertinoIcons.archivebox,
  AppSection.workers => CupertinoIcons.person_2,
  AppSection.models => CupertinoIcons.tag,
  AppSection.payroll => CupertinoIcons.creditcard,
  AppSection.sales => CupertinoIcons.bag,
  AppSection.sellerStock => CupertinoIcons.cube,
  AppSection.clients => CupertinoIcons.person_crop_circle,
  AppSection.users => CupertinoIcons.person_badge_plus,
  AppSection.activity => CupertinoIcons.clock,
  AppSection.cash => CupertinoIcons.money_dollar_circle,
  AppSection.money => CupertinoIcons.money_dollar_circle,
  AppSection.profile => CupertinoIcons.person_circle,
};

/// Tanlangan (to'ldirilgan) ikonka — iOS tab bar uchun.
IconData sectionActiveIcon(AppSection s) => switch (s) {
  AppSection.home => CupertinoIcons.house_fill,
  AppSection.stats => CupertinoIcons.chart_bar_fill,
  AppSection.production => CupertinoIcons.scissors_alt,
  AppSection.warehouse => CupertinoIcons.cube_box_fill,
  AppSection.rawMaterials => CupertinoIcons.layers_fill,
  AppSection.expenses => CupertinoIcons.cart_fill,
  AppSection.stock => CupertinoIcons.archivebox_fill,
  AppSection.workers => CupertinoIcons.person_2_fill,
  AppSection.models => CupertinoIcons.tag_fill,
  AppSection.payroll => CupertinoIcons.creditcard_fill,
  AppSection.sales => CupertinoIcons.bag_fill,
  AppSection.sellerStock => CupertinoIcons.cube_fill,
  AppSection.clients => CupertinoIcons.person_crop_circle_fill,
  AppSection.users => CupertinoIcons.person_badge_plus_fill,
  AppSection.activity => CupertinoIcons.clock_fill,
  AppSection.cash => CupertinoIcons.money_dollar_circle_fill,
  AppSection.money => CupertinoIcons.money_dollar_circle_fill,
  AppSection.profile => CupertinoIcons.person_circle_fill,
};

/// "Sozlamalar" uslubidagi ro'yxatda bo'lim ikonkasining rangli kvadrati.
Color sectionColor(AppSection s) => switch (s) {
  AppSection.home => AppColors.blue,
  AppSection.stats => AppColors.indigo,
  AppSection.production => AppColors.orange,
  AppSection.warehouse => AppColors.brown,
  AppSection.rawMaterials => AppColors.teal,
  AppSection.expenses => AppColors.pink,
  AppSection.stock => AppColors.green,
  AppSection.workers => AppColors.blue,
  AppSection.models => AppColors.purple,
  AppSection.payroll => AppColors.green,
  AppSection.sales => AppColors.orange,
  AppSection.sellerStock => AppColors.teal,
  AppSection.clients => AppColors.indigo,
  AppSection.users => AppColors.gray,
  AppSection.activity => AppColors.slate,
  AppSection.cash => AppColors.teal,
  AppSection.money => AppColors.green,
  AppSection.profile => AppColors.gray,
};

String roleLabel(AppL10n l, Role r) => switch (r) {
  Role.boss => l.roleBoss,
  Role.headManager => l.roleHeadManager,
  Role.assistantManager => l.roleAssistantManager,
  Role.storekeeper => l.roleStorekeeper,
  Role.seller => l.roleSeller,
};
