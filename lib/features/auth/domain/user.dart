enum Role {
  bos,
  admin,
  boshqaruvchi,
  sotuvchi,
  omborchi,
  tikuvchi;

  /// Ish yozadigan rollar (bo'limlar, ishchilar).
  bool get writesWork => this == bos || this == admin || this == boshqaruvchi;

  /// Ishbay narx va summa ko'rinadi.
  bool get seesMoney => this == bos || this == admin;

  /// Yangi zakaz yaratadi, holatini o'zgartiradi va o'chiradi.
  bool get managesOrders => this == bos || this == admin;

  /// Ilovada sahifasi bor rolmi (serverda bo'lib, ilovada yo'q rol bilan kirilmaydi).
  static bool isSupported(String s) => Role.values.any((r) => r.name == s);

  static Role parse(String s) =>
      Role.values.firstWhere((r) => r.name == s, orElse: () => Role.tikuvchi);
}

int? _readInt(Object? value) => switch (value) {
  int n => n,
  num n => n.toInt(),
  String s => int.tryParse(s),
  _ => null,
};

class AuthUser {
  const AuthUser({
    required this.id,
    required this.fio,
    required this.role,
    required this.phone,
    this.departmentId,
    this.photoUrl,
    this.photoSmallUrl,
    this.monthlySalary,
    this.firstName,
    this.lastName,
    this.birthDate,
    this.address,
    this.extraPhone,
    this.branch,
  });

  /// Filial raqami (oddiy boshqaruvchi faqat o'z filialini ko'radi).
  final int? branch;
  final int id;
  final String fio;
  final Role role;
  final String phone;
  final int? departmentId;
  final String? photoUrl;
  final String? photoSmallUrl;
  final String? monthlySalary;
  final String? firstName;
  final String? lastName;
  final String? birthDate;
  final String? address;
  final String? extraPhone;

  /// Mato amallarida filialni o'zi tanlaydi: bos, admin va filialga
  /// biriktirilmagan omborchi (u hamma filialga xizmat qiladi).
  bool get picksBranch =>
      role == Role.bos ||
      role == Role.admin ||
      (role == Role.omborchi && (branch == null || branch == 0));

  String get shortName =>
      firstName?.isNotEmpty == true ? firstName! : fio.split(' ').first;

  factory AuthUser.fromJson(Map<String, dynamic> j) => AuthUser(
    id: _readInt(j['id']) ?? 0,
    fio: j['fio'] as String,
    role: Role.parse(j['rol'] as String),
    phone: j['telefon']?.toString() ?? '',
    departmentId: _readInt(j['bolim_id']),
    photoUrl: j['rasm_url'] as String?,
    photoSmallUrl: j['rasm_kichik_url'] as String?,
    monthlySalary: j['belgilangan_oylik'] as String?,
    firstName: j['ism'] as String?,
    lastName: j['familiya'] as String?,
    birthDate: j['tugilgan_sana'] as String?,
    address: j['manzil'] as String?,
    extraPhone: j['qoshimcha_telefon'] as String?,
    branch: _readInt(j['filial_id']),
  );
}
