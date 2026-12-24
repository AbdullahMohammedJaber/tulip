import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String name;
  final String email;
  final String phone;
  final String avatarAsset;
  final String? avatarPath;

  const UserModel({
    required this.name,
    required this.email,
    required this.phone,
    required this.avatarAsset,
    this.avatarPath,
  });

  factory UserModel.fromLoginResponse(Map<String, dynamic> json) {
    final firstName = json['firstName']?.toString().trim() ?? '';
    final lastName = json['lastName']?.toString().trim() ?? '';
    final fullName = json['fullName']?.toString().trim();
    final name =
        fullName != null && fullName.isNotEmpty
            ? fullName
            : [firstName, lastName].where((part) => part.isNotEmpty).join(' ');

    return UserModel(
      name: name.isNotEmpty ? name : json['email']?.toString() ?? '-',
      email: json['email']?.toString() ?? '-',
      phone: json['phoneNumber']?.toString() ?? json['phone']?.toString() ?? '',
      avatarAsset: 'assets/test/user.png',
    );
  }

  Map<String, dynamic> toStorageJson() {
    return {'fullName': name, 'email': email, 'phoneNumber': phone};
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? avatarAsset,
    String? avatarPath,
  }) {
    return UserModel(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      avatarPath: avatarPath ?? this.avatarPath,
    );
  }

  @override
  List<Object?> get props => [name, email, phone, avatarAsset, avatarPath];
}
