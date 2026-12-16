/// "Bo'limlar va ma'lumotnomalar" ekrani matnlari (o'zbekcha, lotin).
abstract final class ReferenceStrings {
  static const title = "Bo'limlar va ma'lumotnomalar";
  static const tabDepartments = "Bo'limlar";
  static const tabCategories = 'Xarajat kategoriyalari';
  static const demoBanner =
      "Demo: o'zgarishlar shu qurilmada saqlanadi. "
      "Server qo'shgach hamma uchun ishlaydi.";

  // Bo'limlar.
  static const departmentsTitle = 'Ishlab chiqarish tartibi';
  static const alwaysFirst = 'Doim birinchi';
  static const alwaysLast = 'Doim oxirgi';
  static const active = 'Faol';
  static const inactive = 'Nofaol';
  static String originalName(String name) => 'asl nomi: $name';
  static const rename = "Nomini o'zgartirish";
  static const departmentName = "Bo'lim nomi";
  static const deactivate = 'Nofaol qilish';
  static const activate = 'Faol qilish';
  static const moveUp = 'Yuqoriga surish';
  static const moveDown = 'Pastga surish';
  static const locked = "Joyi o'zgarmaydi";
  static const addDepartment = "+ Bo'lim qo'shish";
  static const addDepartmentTitle = "Bo'lim qo'shish";
  static const addDepartmentInfo =
      "Yangi bo'lim qo'shish server qo'shgach ishlaydi. Hozircha 8 ta "
      "bo'limni nomlash, tartiblash va nofaol qilish mumkin.";
  static const understood = 'Tushunarli';
  static const departmentsHint =
      "Bo'limni bosing yoki bosib turing: nomini o'zgartirish, "
      'nofaol qilish.';
  static const positionNote =
      "Hodim lavozimi shu bo'limlar ro'yxatidan tanlanadi.";

  // Xarajat kategoriyalari.
  static const addCategory = "Kategoriya qo'shish";
  static String newCategory(String kind) => 'Yangi kategoriya: $kind';
  static const editCategory = 'Kategoriyani tahrirlash';
  static const categoryName = 'Kategoriya nomi';
  static const edit = 'Tahrirlash';
  static const delete = "O'chirish";
  static const deleteCategoryTitle = "Kategoriyani o'chirish?";
  static String deleteCategoryBody(String name) =>
      "«$name» ro'yxatdan o'chiriladi.";
  static const categoryExists = 'Bunday kategoriya bor';
  static const noCategories = "Kategoriya yo'q";
  static const categoriesHint =
      'Kategoriyani bosing yoki bosib turing: tahrirlash, '
      "o'chirish.";
  static const categoriesReadOnly =
      "Kategoriyalarni faqat Boshliq o'zgartira oladi.";
}
