abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const pin = '/pin';
  static const pinSetup = '/pin-setup';

  static const home = '/';
  static const work = '/ish-yozish';
  static const todayEntries = '/bugun-yozganlarim';
  static const departmentPattern = '/bolim/:id';
  static String department(int id) => '/bolim/$id';
  static const myWork = '/men/ish';
  static const sale = '/sotuv';
  static const sales = '/sotuvlar';
  static const customers = '/mijozlar';
  static const fabric = '/ombor';
  static const salary = '/oylik';
  static const mySalary = '/men/oylik';
  static const orders = '/buyurtmalar';
  static const orderPattern = '/buyurtmalar/:id';
  static String order(int id) => '/buyurtmalar/$id';
  static const staff = '/xodimlar';
  static const reports = '/hisobotlar';
  static const finance = '/moliya';
  static const photos = '/rasmlar';
  static const permissions = '/ruxsatlar';
  static const passwords = '/parollar';
  static const audit = '/ozgarishlar-tarixi';
  static const profile = '/profil';
  static const outbox = '/yuborilmaganlar';
  static const cutting = '/bichuv';
  static const sewing = '/tikuv';
  static const packaging = '/upakovka';
  static const averlok = '/averlok';
  static const cleaning = '/chistka';
  static const ironing = '/dazmol';
  static const models = '/modellar';
}
