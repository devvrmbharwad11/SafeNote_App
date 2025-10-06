class UserModel {
  final int? id;
  final String? name;
  final String? email;
  final int? number;

  UserModel({this.id, required this.name, this.email, this.number});

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'number': number,
  };

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      number: map['number'],
    );
  }
}