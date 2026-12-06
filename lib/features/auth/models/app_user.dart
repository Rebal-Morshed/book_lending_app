//شكل بيانات المستخدم.

enum UserRole { borrower, owner }

class AppUser {
  final String id;
  final String name;
  final String phone;
  final UserRole role;
  final String token;

  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    required this.token,
  });

  bool get isOwner => role == UserRole.owner;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'].toString(),
        name: json['name'] as String,
        phone: json['phone'] as String,
        role: json['role'] == 'owner' ? UserRole.owner : UserRole.borrower,
        token: json['token'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'role': role.name,
        'token': token,
      };
}