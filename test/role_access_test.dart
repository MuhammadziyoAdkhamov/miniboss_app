import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/auth/permissions.dart';
import 'package:miniboss/core/auth/role.dart';
import 'package:miniboss/core/auth/user.dart';
import 'package:miniboss/routing/app_router.dart';

User user(Role role, {int? filial}) =>
    User(id: 1, fullName: 'Test', role: role, filialId: filial, isActive: true);

void main() {
  group('Rol menyusi (TZ 4)', () {
    test(
      'Foydalanuvchilar faqat Boshliqda, statistika Boshliq va managerlarda',
      () {
        for (final r in Role.values) {
          expect(canAccess(r, AppSection.users), r == Role.boss, reason: '$r');
          expect(
            canAccess(r, AppSection.stats),
            r == Role.boss ||
                r == Role.headManager ||
                r == Role.assistantManager,
            reason: '$r',
          );
        }
      },
    );

    test('Faoliyat lentasi: Boshliq va Bosh manager', () {
      expect(canAccess(Role.boss, AppSection.activity), isTrue);
      expect(canAccess(Role.headManager, AppSection.activity), isTrue);
      expect(canAccess(Role.assistantManager, AppSection.activity), isFalse);
      expect(canAccess(Role.storekeeper, AppSection.activity), isFalse);
      expect(canAccess(Role.seller, AppSection.activity), isFalse);
    });

    test('Sotuvchi ishlab chiqarish va oylikka kira olmaydi', () {
      expect(canAccess(Role.seller, AppSection.production), isFalse);
      expect(canAccess(Role.seller, AppSection.payroll), isFalse);
      expect(canAccess(Role.seller, AppSection.sales), isTrue);
      expect(canAccess(Role.seller, AppSection.sellerStock), isTrue);
    });

    test('Omborchi oylik va ishlab chiqarishni ko\'rmaydi', () {
      expect(canAccess(Role.storekeeper, AppSection.payroll), isFalse);
      expect(canAccess(Role.storekeeper, AppSection.production), isFalse);
      expect(canAccess(Role.storekeeper, AppSection.rawMaterials), isTrue);
    });

    test('Ombor bo\'limi ichidagilar ombor huquqidan keladi', () {
      expect(canAccess(Role.boss, AppSection.rawMaterials), isTrue);
      expect(canAccess(Role.headManager, AppSection.stock), isTrue);
    });

    test('Profil hammaga ochiq; bosh sahifa', () {
      for (final r in Role.values) {
        expect(canAccess(r, AppSection.profile), isTrue);
      }
      expect(homeFor(Role.boss), AppSection.home);
      expect(homeFor(Role.seller), AppSection.home);
    });

    test('Pastki menyu 5 tadan oshmaydi', () {
      for (final r in Role.values) {
        expect(menuFor(r).primary.length, lessThanOrEqualTo(5), reason: '$r');
      }
    });
  });

  group('Ko\'rish rejimi', () {
    test('Bosh manager 2-3 filialda faqat ko\'radi', () {
      bool ro(int? sel) => isReadOnly(
        role: Role.headManager,
        section: AppSection.production,
        selectedFilialId: sel,
        ownFilialId: 1,
      );
      expect(ro(1), isFalse);
      expect(ro(2), isTrue);
      expect(ro(3), isTrue);
    });

    test('Bosh manager ombori (kManagersWideAccess ga qarab) va omborchi modellari', () {
      expect(
        isReadOnly(
          role: Role.headManager,
          section: AppSection.rawMaterials,
          selectedFilialId: 1,
          ownFilialId: 1,
        ),
        !kManagersWideAccess,
      );
      expect(
        isReadOnly(
          role: Role.storekeeper,
          section: AppSection.models,
          selectedFilialId: 1,
          ownFilialId: 1,
        ),
        isTrue,
      );
      expect(
        isReadOnly(
          role: Role.storekeeper,
          section: AppSection.rawMaterials,
          selectedFilialId: 1,
          ownFilialId: 1,
        ),
        isFalse,
      );
    });

    test('Boshliq hamma joyda yozadi', () {
      for (final s in AppSection.values) {
        expect(
          isReadOnly(
            role: Role.boss,
            section: s,
            selectedFilialId: 2,
            ownFilialId: null,
          ),
          isFalse,
        );
      }
    });
  });

  group('Yo\'naltirish', () {
    test('Kirmagan foydalanuvchi /login ga', () {
      expect(
        redirectFor(session: const AsyncData(null), location: '/batches'),
        '/login',
      );
    });

    test('Sessiya yuklanmoqda — /splash', () {
      expect(
        redirectFor(session: const AsyncLoading(), location: '/home'),
        '/splash',
      );
    });

    test('Ruxsatsiz bo\'limdan bosh sahifaga', () {
      expect(
        redirectFor(session: AsyncData(user(Role.seller)), location: '/users'),
        '/home',
      );
      expect(
        redirectFor(session: AsyncData(user(Role.boss)), location: '/login'),
        '/home',
      );
      expect(
        redirectFor(session: AsyncData(user(Role.boss)), location: '/users/5'),
        isNull,
      );
    });

    test('Manzildan bo\'lim', () {
      expect(sectionForLocation('/batches/12'), AppSection.production);
      expect(sectionForLocation('/seller-stock'), AppSection.sellerStock);
      expect(sectionForLocation('/nowhere'), isNull);
    });
  });
}
