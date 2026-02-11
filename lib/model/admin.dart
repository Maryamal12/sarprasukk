class AdminModel {
  final int? id;
  final String username;
  final String password;

  AdminModel({
    this.id,
    required this.username,
    required this.password,
  });

  // dari Map (database → object)
  factory AdminModel.fromMap(Map<String, dynamic> map) {
    return AdminModel(
      id: map['id'],
      username: map['username'] ?? '', // default empty string if null
      password: map['password'] ?? '', // default empty string if null
    );
  }

  // ke Map (object → database)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
    };
  }
}