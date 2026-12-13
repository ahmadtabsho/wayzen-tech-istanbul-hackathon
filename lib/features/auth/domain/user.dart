class AuthUser {
  final String id;
  final String name;
  final String surname;
  final String email;
  final String? username;
  final String? photo;
  final String? gender;
  final String? birthDate;

  AuthUser({
    required this.id,
    required this.name,
    required this.surname,
    required this.email,
    this.username,
    this.photo,
    this.gender,
    this.birthDate,
  });

  factory AuthUser.fromMap(Map<String, dynamic> m) {
    // Gender değerini normalize et (E/K -> Erkek/Kadın)
    String? normalizedGender;
    final genderValue = m['gender']?.toString();
    if (genderValue != null && genderValue.isNotEmpty) {
      if (genderValue == 'E' || genderValue.toLowerCase() == 'erkek') {
        normalizedGender = 'Erkek';
      } else if (genderValue == 'K' || genderValue.toLowerCase() == 'kadın') {
        normalizedGender = 'Kadın';
      } else if (genderValue.toLowerCase() == 'diğer') {
        normalizedGender = 'Diğer';
      } else {
        normalizedGender = genderValue;
      }
    }

    return AuthUser(
      id: m['id']?.toString() ?? '',
      name: m['name']?.toString() ?? '',
      surname: m['surname']?.toString() ?? '',
      email: m['email']?.toString() ?? '',
      username: m['username']?.toString(),
      photo: m['photo']?.toString(),
      gender: normalizedGender,
      birthDate: m['birth_date']?.toString(),
    );
  }

  String get fullName => '$name $surname'.trim();
  String get displayUsername => username ?? email.split('@').first;
}
