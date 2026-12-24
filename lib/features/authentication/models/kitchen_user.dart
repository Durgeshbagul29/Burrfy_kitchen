/// Authenticated kitchen owner or employee model from `/me` or `/login`.
class KitchenUser {
  const KitchenUser({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.phone,
    this.role,
    this.restaurantId,
    this.restaurantName,
    this.permissions = const <String>[],
  });

  final String id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? role;
  final String? restaurantId;
  final String? restaurantName;
  final List<String> permissions;

  String get fullName =>
      [firstName, lastName].whereType<String>().where((s) => s.isNotEmpty).join(' ');

  factory KitchenUser.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final userMap = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'] as Map)
        : data;
    final restaurantMap = data['restaurant'] is Map
        ? Map<String, dynamic>.from(data['restaurant'] as Map)
        : null;

    final rawPerms = userMap['permissions'] ?? data['permissions'];
    final permissions = rawPerms is List
        ? rawPerms.map((e) => e.toString()).toList()
        : const <String>[];

    return KitchenUser(
      id: (userMap['id'] ?? '').toString(),
      email: (userMap['email'] ?? '').toString(),
      firstName: userMap['f_name']?.toString() ?? userMap['first_name']?.toString(),
      lastName: userMap['l_name']?.toString() ?? userMap['last_name']?.toString(),
      phone: userMap['phone']?.toString(),
      role: userMap['role']?.toString(),
      restaurantId:
          (userMap['restaurant_id'] ?? restaurantMap?['id'])?.toString(),
      restaurantName: restaurantMap?['name']?.toString(),
      permissions: permissions,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'email': email,
        if (firstName != null) 'f_name': firstName,
        if (lastName != null) 'l_name': lastName,
        if (phone != null) 'phone': phone,
        if (role != null) 'role': role,
        if (restaurantId != null) 'restaurant_id': restaurantId,
        if (restaurantName != null) 'restaurant_name': restaurantName,
        'permissions': permissions,
      };
}
