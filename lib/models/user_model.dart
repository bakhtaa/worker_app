class User {
  final int? id;
  final String username;
  final String password;  // stocké en texte simple (projet universitaire)

  User({
    this.id,
    required this.username,
    required this.password,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id:       map['id'],
      username: map['username'],
      password: map['password'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'username': username,
      'password': password,
    };
  }
}