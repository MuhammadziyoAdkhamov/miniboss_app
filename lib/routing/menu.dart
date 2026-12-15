import 'package:flutter/material.dart';

import '../core/auth/permissions.dart';
import '../core/auth/role.dart';
import '../l10n/app_localizations.dart';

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
  AppSection.profile => l.sectionProfile,
};

IconData sectionIcon(AppSection s) => switch (s) {
  AppSection.home => Icons.home_outlined,
  AppSection.stats => Icons.bar_chart_rounded,
  AppSection.production => Icons.precision_manufacturing_outlined,
  AppSection.warehouse => Icons.warehouse_outlined,
  AppSection.rawMaterials => Icons.layers_outlined,
  AppSection.expenses => Icons.receipt_long_outlined,
  AppSection.stock => Icons.inventory_2_outlined,
  AppSection.workers => Icons.groups_outlined,
  AppSection.models => Icons.checkroom_outlined,
  AppSection.payroll => Icons.payments_outlined,
  AppSection.sales => Icons.point_of_sale_outlined,
  AppSection.sellerStock => Icons.inventory_outlined,
  AppSection.clients => Icons.person_search_outlined,
  AppSection.users => Icons.manage_accounts_outlined,
  AppSection.activity => Icons.history_outlined,
  AppSection.profile => Icons.account_circle_outlined,
};

String roleLabel(AppL10n l, Role r) => switch (r) {
  Role.boss => l.roleBoss,
  Role.headManager => l.roleHeadManager,
  Role.assistantManager => l.roleAssistantManager,
  Role.storekeeper => l.roleStorekeeper,
  Role.seller => l.roleSeller,
};
