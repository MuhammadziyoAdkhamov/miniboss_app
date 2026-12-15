import 'package:flutter/cupertino.dart' show CupertinoTabBar;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/auth/permissions.dart';
import 'package:miniboss/core/auth/role.dart';
import 'package:miniboss/core/auth/session.dart';
import 'package:miniboss/core/auth/user.dart';
import 'package:miniboss/core/widgets/fields.dart';
import 'package:miniboss/l10n/app_localizations.dart';
import 'package:miniboss/routing/app_shell.dart';

Widget app(Widget child, {List<Object> overrides = const []}) => ProviderScope(
  overrides: overrides.cast(),
  child: MaterialApp(
    locale: const Locale('uz'),
    localizationsDelegates: AppL10n.localizationsDelegates,
    supportedLocales: AppL10n.supportedLocales,
    home: child,
  ),
);

User user(Role role, int? filial) =>
    User(id: 1, fullName: 'Test', role: role, filialId: filial, isActive: true);

List<Object> asUser(User u, {int? selected}) => [
  currentUserProvider.overrideWithValue(u),
  filialsProvider.overrideWith(
    (ref) async => const [
      Filial(id: 1, name: 'Asosiy', isMain: true),
      Filial(id: 2, name: '2-filial', isMain: false),
    ],
  ),
  if (selected != null)
    selectedFilialProvider.overrideWith(() => _FixedFilial(selected)),
];

class _FixedFilial extends SelectedFilial {
  _FixedFilial(this.value);
  final int value;
  @override
  int? build() => value;
}

void main() {
  testWidgets('Majburiy maydon bo\'sh bo\'lsa saqlanmaydi', (tester) async {
    final key = GlobalKey<FormState>();
    final ctrl = TextEditingController();
    await tester.pumpWidget(
      app(
        Scaffold(
          body: Form(
            key: key,
            child: AppTextField(controller: ctrl, label: 'Nomi', required: true),
          ),
        ),
      ),
    );
    expect(find.text('Nomi*'), findsOneWidget);
    expect(key.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Majburiy maydon'), findsOneWidget);

    ctrl.text = 'Paxta';
    expect(key.currentState!.validate(), isTrue);
  });

  testWidgets('Server xatosi maydon ostida chiqadi', (tester) async {
    await tester.pumpWidget(
      app(
        Scaffold(
          body: AppTextField(
            controller: TextEditingController(),
            label: 'kg',
            serverError: 'Qoldiqdan ko\'p',
          ),
        ),
      ),
    );
    expect(find.text('Qoldiqdan ko\'p'), findsOneWidget);
  });

  Widget section() => SectionScaffold(
    section: AppSection.production,
    title: 'Ishlab chiqarish',
    fab: FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add)),
    body: const SizedBox(),
  );

  testWidgets('Bosh manager 1-filialda: tugma bor', (tester) async {
    await tester.pumpWidget(
      app(section(), overrides: asUser(user(Role.headManager, 1), selected: 1)),
    );
    await tester.pump();
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('Bosh manager 2-filialda: faqat ko\'rish, tugma yo\'q', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(section(), overrides: asUser(user(Role.headManager, 1), selected: 2)),
    );
    await tester.pump();
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('Sotuvchi menyusida Foydalanuvchilar yo\'q', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        const AppShell(location: '/home', child: SizedBox()),
        overrides: asUser(user(Role.seller, null)),
      ),
    );
    await tester.pump();
    expect(find.text('Foydalanuvchilar'), findsNothing);
    expect(find.byType(CupertinoTabBar), findsOneWidget);
  });

  testWidgets('Planshetda yon menyu, Boshliqda Foydalanuvchilar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        const AppShell(location: '/stats', child: SizedBox()),
        overrides: asUser(user(Role.boss, null)),
      ),
    );
    await tester.pump();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Foydalanuvchilar'), findsOneWidget);
  });
}
