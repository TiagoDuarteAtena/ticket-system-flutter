class User {
  final int id;
  final String name;
  final String role;
  final String email;

  User({required this.id, required this.name, required this.role, required this.email});

  // Construtor para criar User a partir de um Map (ex: JSON)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
    );
  }

    factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      role: map['role'],
    );
  }
}
