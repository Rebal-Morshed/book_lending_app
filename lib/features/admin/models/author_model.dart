
class AuthorModel {
  final int id;
  final String name;
  final String? bio;

  const AuthorModel({
    required this.id,
    required this.name,
    this.bio,
  });

  // Convert API response into an AuthorModel
  factory AuthorModel.fromJson(Map<String, dynamic> json) {
    return AuthorModel(
      id: json['id'] as int,
      name: json['name'] as String,
      bio: json['bio'] as String?,
    );
  }

  // Convert author information into JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'bio': bio,
    };
  }
}
