class UserProfile {
  const UserProfile({
    this.name = '',
    this.bio = '',
    this.gender = '',
    this.birthday = '',
    this.phone = '',
    this.email = '',
    this.username = '',
  });

  final String name;
  final String bio;
  final String gender;
  final String birthday;
  final String phone;
  final String email;
  final String username;

  UserProfile copyWith({
    String? name,
    String? bio,
    String? gender,
    String? birthday,
    String? phone,
    String? email,
    String? username,
  }) {
    return UserProfile(
      name: name ?? this.name,
      bio: bio ?? this.bio,
      gender: gender ?? this.gender,
      birthday: birthday ?? this.birthday,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      username: username ?? this.username,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'bio': bio,
        'gender': gender,
        'birthday': birthday,
        'phone': phone,
        'email': email,
        'username': username,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      gender: json['gender'] as String? ?? '',
      birthday: json['birthday'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      username: json['username'] as String? ?? '',
    );
  }
}
