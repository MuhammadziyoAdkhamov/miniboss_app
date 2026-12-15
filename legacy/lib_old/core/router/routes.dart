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
  static const stagePattern = '/bosqich/:id';
  static String stage(int departmentId) => '/bosqich/$departmentId';
  static const workerHistoryPattern = '/ishchi/:id/tarix';
  static String workerHistory(int id, String fio) =>
      '/ishchi/$id/tarix?fio=${Uri.encodeQueryComponent(fio)}';
  static const myWork = '/men/ish';
  static const sale = '/sotuv';
  static const sales = '/sotuvlar';
  static const customers = '/mijozlar';
  static const fabric = '/ombor';
  static const expenses = '/xarajatlar';
  static const salary = '/oylik';
  static const history = '/tarix';
  static const mySalary = '/men/oylik';
  static const orders = '/buyurtmalar';
  static const orderPattern = '/buyurtmalar/:id';
  static String order(int id) => '/buyurtmalar/$id';
  static const staff = '/xodimlar';
  static const reports = '/hisobotlar';
  static const analytics = '/tahlil';
  static const finance = '/moliya';
  static const photos = '/rasmlar';
  static const permissions = '/ruxsatlar';
  static const passwords = '/parollar';
  static const audit = '/ozgarishlar-tarixi';
  static const defects = '/braklar';
  static const profile = '/profil';
  static const outbox = '/yuborilmaganlar';
  static const cutting = '/bichuv';
  static const sewing = '/tikuv';
  static const packaging = '/upakovka';
  static const models = '/modellar';

  /// Bos: modelning alohida narxlar sahifasi.
  static const modelPricesPattern = '/modellar/:id/narxlar';
  static String modelPrices(int id) => '/modellar/$id/narxlar';

  /// Bos: filiallar ro'yxati va bitta filial tahlili.
  static const branches = '/filiallar';
  static const branchPattern = '/filiallar/:id';
  static String branch(int id) => '/filiallar/$id';
}
