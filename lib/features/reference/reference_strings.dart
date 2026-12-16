/// "Xarajat kategoriyalari" ekrani matnlari (o'zbekcha, lotin).
abstract final class ReferenceStrings {
  static const title = 'Xarajat kategoriyalari';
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
