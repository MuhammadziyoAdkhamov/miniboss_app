import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/auth/permissions.dart';
import 'package:miniboss/core/auth/role.dart';

void main() {
  group('Rolga qarab menyu (TZ 4-bo\'lim)', () {
    test('telefonda pastki menyu 5 tadan oshmaydi', () {
      for (final r in Role.values) {
        final m = menuFor(r);
        final bottom = m.primary.length + (m.more.isEmpty ? 0 : 1);
        expect(bottom, lessThanOrEqualTo(5), reason: r.name);
      }
    });

    test('Hamma rolning bosh ekrani — Asosiy', () {
      expect(homeFor(Role.boss), AppSection.home);
      for (final r in Role.values.where((r) => r != Role.boss)) {
        expect(homeFor(r), AppSection.home);
      }
    });

    test(
      'Foydalanuvchilar faqat boshliqda, Statistika boshliq va managerlarda',
      () {
        for (final r in Role.values) {
          expect(
            canAccess(r, AppSection.users),
            r == Role.boss,
            reason: r.name,
          );
          expect(
            canAccess(r, AppSection.stats),
            r == Role.boss ||
                r == Role.headManager ||
                r == Role.assistantManager,
            reason: r.name,
          );
        }
      },
    );

    test('Faoliyat lentasi: boshliq va bosh manager', () {
      expect(canAccess(Role.boss, AppSection.activity), isTrue);
      expect(canAccess(Role.headManager, AppSection.activity), isTrue);
      expect(canAccess(Role.assistantManager, AppSection.activity), isFalse);
      expect(canAccess(Role.storekeeper, AppSection.activity), isFalse);
      expect(canAccess(Role.seller, AppSection.activity), isFalse);
    });

    test('Sotuvchi ishlab chiqarish, oylik va omborni ko\'rmaydi', () {
      for (final s in [
        AppSection.production,
        AppSection.payroll,
        AppSection.workers,
        AppSection.rawMaterials,
        AppSection.models,
      ]) {
        expect(canAccess(Role.seller, s), isFalse, reason: s.name);
      }
      expect(canAccess(Role.seller, AppSection.sales), isTrue);
      expect(canAccess(Role.seller, AppSection.sellerStock), isTrue);
      expect(canAccess(Role.seller, AppSection.clients), isTrue);
    });

    test('Omborchi ishlab chiqarish va oylikni ko\'rmaydi', () {
      expect(canAccess(Role.storekeeper, AppSection.production), isFalse);
      expect(canAccess(Role.storekeeper, AppSection.payroll), isFalse);
      expect(canAccess(Role.storekeeper, AppSection.rawMaterials), isTrue);
      expect(canAccess(Role.storekeeper, AppSection.stock), isTrue);
    });

    test('Profil hammaga ochiq', () {
      for (final r in Role.values) {
        expect(canAccess(r, AppSection.profile), isTrue);
      }
    });
  });

  group('Ko\'rish rejimi', () {
    bool ro(Role r, AppSection s, {int? selected, int? own}) => isReadOnly(
      role: r,
      section: s,
      selectedFilialId: selected,
      ownFilialId: own,
    );

    test('Bosh manager 2- va 3-filialda hech narsani o\'zgartirmaydi', () {
      for (final f in [2, 3]) {
        for (final s in [
          AppSection.production,
          AppSection.workers,
          AppSection.models,
          AppSection.payroll,
        ]) {
          expect(
            ro(Role.headManager, s, selected: f, own: 1),
            isTrue,
            reason: '$s / $f',
          );
        }
      }
    });

    test('Bosh manager o\'z filialida yoza oladi', () {
      expect(
        ro(Role.headManager, AppSection.production, selected: 1, own: 1),
        isFalse,
      );
    });

    test(
      'Bosh manager o\'z filial omborida yoza oladi, boshqasida faqat ko\'radi',
      () {
        expect(
          ro(Role.headManager, AppSection.rawMaterials, selected: 1, own: 1),
          !kManagersWideAccess,
        );
        expect(
          ro(Role.headManager, AppSection.rawMaterials, selected: 2, own: 1),
          isTrue,
        );
      },
    );

    test('Omborchida Modellar faqat ko\'rish', () {
      expect(ro(Role.storekeeper, AppSection.models, own: 1), isTrue);
      expect(ro(Role.storekeeper, AppSection.rawMaterials, own: 1), isFalse);
    });

    test('Boshliq hech qayerda faqat ko\'rishda emas', () {
      for (final s in AppSection.values) {
        expect(ro(Role.boss, s, selected: 2), isFalse, reason: s.name);
      }
    });
  });

  test('URL bo\'yicha bo\'lim topiladi', () {
    expect(sectionForLocation('/batches/12'), AppSection.production);
    expect(sectionForLocation('/raw-materials?x=1'), AppSection.rawMaterials);
  });
}
