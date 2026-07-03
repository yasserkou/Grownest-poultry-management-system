/// ─────────────────────────────────────────────────────────────
/// UserModel — يطابق CustomUserSerializer من الـ backend
/// ─────────────────────────────────────────────────────────────
/// Backend يُرجع:
/// {
///   "id": 1, "email": "...", "phone": "...",
///   "first_name": "...", "last_name": "...", "name": "Ahmed Benali",
///   "role": "eleveur|client|admin",
///   "is_active": true, "is_approved": false, "created_at": "..."
/// }
class UserModel {
  final int     id;
  final String  email;
  final String? phone;
  final String  firstName;
  final String  lastName;
  final String  name;        // computed: "${first_name} ${last_name}"
  final String  role;        // "eleveur" | "client" | "admin"
  final bool    isActive;
  final bool    isApproved;
  final String? createdAt;

  const UserModel({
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

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id:         (json['id'] as num).toInt(),
    email:      json['email']?.toString()      ?? '',
    phone:      json['phone']?.toString(),
    firstName:  json['first_name']?.toString() ?? '',
    lastName:   json['last_name']?.toString()  ?? '',
    name:       json['name']?.toString()        ?? '',
    role:       json['role']?.toString()        ?? 'client',
    isActive:   json['is_active']   == true,
    isApproved: json['is_approved'] == true,
    createdAt:  json['created_at']?.toString(),
  );

  Map<String, dynamic> toJson() => {
    'id':         id,
    'email':      email,
    'phone':      phone,
    'first_name': firstName,
    'last_name':  lastName,
    'name':       name,
    'role':       role,
    'is_active':  isActive,
    'is_approved':isApproved,
    'created_at': createdAt,
  };
}
