/// ─────────────────────────────────────────────────────────────
/// UserEntity — Domain entity
/// يعكس roles الـ backend: eleveur | client | admin
/// ─────────────────────────────────────────────────────────────
class UserEntity {
  final int     id;
  final String  email;
  final String? phone;
  final String  firstName;
  final String  lastName;
  final String  name;
  final String  role;        // "eleveur" | "client" | "admin"
  final bool    isActive;
  final bool    isApproved;
  final String? createdAt;

  const UserEntity({
    required this.id,
    required this.email,
    this.phone,
    required this.firstName,
    required this.lastName,
    required this.name,
    required this.role,
    required this.isActive,
    required this.isApproved,
    this.createdAt,
  });

  // ── Role helpers ──────────────────────────────────────────
  bool get isEleveur => role == 'eleveur';
  bool get isClient  => role == 'client';
  bool get isAdmin   => role == 'admin';

  /// eleveur غير موافق عليه → يجب عرض شاشة "Pending Approval"
  bool get isPendingApproval => isEleveur && !isApproved;

  /// مُتوافق مع الكود القديم الذي يستخدم type بدلاً من role
  String get type => role == 'eleveur' ? 'farmer' : role == 'client' ? 'buyer' : 'admin';

  /// alias للكود القديم
  bool get isFarmer => isEleveur;
  bool get isBuyer  => isClient;
}
