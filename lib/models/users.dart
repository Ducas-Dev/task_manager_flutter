
class User {
  final int? id;
  final String nom;
  final String prenom;
  final String email;
  final String password;
  final String username;
  final String? photo;


  User({
    this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.password,
    required this.username,
    this.photo,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'password': password,
      'username': username,
      'photo': photo,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      nom: map['nom'] as String,
      prenom: map['prenom'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      username: map['username'] as String,
      photo: map['photo'] as String?,
    );
  }

  User copyWith({
    int? id,
    String? nom,
    String? prenom,
    String? email,
    String? password,
    String? username,
    String? photo,
    
  }) {
    return User(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      email: email ?? this.email,
      password: password ?? this.password,
      username: username ?? this.username,
      photo: photo ?? this.photo,
    );
  }
}