import '../../auth/domain/user.dart';

class StaffMember {
  const StaffMember({
    required this.id,
    required this.fio,
    required this.phone,
    required this.role,
    this.departmentId,
    this.monthlySalary,
    this.active = true,
    this.branch,
  });

  /// Filial (ishchi va boshqaruvchi uchun).
  final int? branch;
  final int id;
  final String fio;
  final String phone;
  final Role role;
  final int? departmentId;
  final String? monthlySalary;
  final bool active;

  StaffMember copyWith({
    String? fio,
    String? phone,
    Role? role,
    int? departmentId,
    String? monthlySalary,
    bool? active,
    int? branch,
  }) => StaffMember(
    id: id,
    fio: fio ?? this.fio,
    phone: phone ?? this.phone,
    role: role ?? this.role,
    departmentId: departmentId ?? this.departmentId,
    monthlySalary: monthlySalary ?? this.monthlySalary,
    active: active ?? this.active,
    branch: branch ?? this.branch,
  );
}
