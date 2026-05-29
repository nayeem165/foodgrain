class UserModel {
  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.farmLocation,
    this.preferredLanguage = 'en',
  });

  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final String? farmLocation;
  final String preferredLanguage;

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'displayName': displayName,
        'photoUrl': photoUrl,
        'farmLocation': farmLocation,
        'preferredLanguage': preferredLanguage,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        email: json['email'] as String,
        displayName: json['displayName'] as String? ?? '',
        photoUrl: json['photoUrl'] as String?,
        farmLocation: json['farmLocation'] as String?,
        preferredLanguage: json['preferredLanguage'] as String? ?? 'en',
      );
}
