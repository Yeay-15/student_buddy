import '../l10n/app_strings.dart';

class UserProfile {
  final String fullName;
  final String email;

  /// Hanya untuk demo offline. Disimpan lokal tanpa enkripsi.
  final String password;

  const UserProfile({
    required this.fullName,
    required this.email,
    required this.password,
  });

  String get firstName {
    final t = fullName.trim();
    if (t.isEmpty) return S.t('common.student');
    return t.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts =
        fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return 'S';
    final list = parts.toList();
    if (list.length == 1) return list.first[0].toUpperCase();
    return (list.first[0] + list.last[0]).toUpperCase();
  }

  UserProfile copyWith({String? fullName, String? email, String? password}) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'password': password,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        fullName: json['fullName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        password: json['password'] as String? ?? '',
      );
}