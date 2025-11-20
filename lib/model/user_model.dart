class User {
  final int? id;
  final String username;
  final String password;
  final String name;
  final UserRole role;

  User({
    this.id,
    required this.username,
    required this.password,
    required this.name,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int?,
    username: json['username'] as String,
    password: json['password'] as String,
    name: json['name'] as String,
    role: json['role'] == 'manager' ? UserRole.manager : UserRole.kasir,
  );

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'name': name,
      'role': role == UserRole.manager ? 'manager' : 'kasir',
    };
  }
}

enum UserRole { manager, kasir }
