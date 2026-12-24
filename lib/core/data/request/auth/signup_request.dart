class SignupRequestModel {
  final String fName;

  final String phoneNumber;
  final String email;
  final String password;
  final String confirmPassword;

  SignupRequestModel({
    required this.fName,

    required this.phoneNumber,
    required this.email,
    required this.password,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() {
    return {
      'fullName': fName.trim(),
      'phoneNumber': phoneNumber.trim(),
      'email': email.trim(),
      'password': password,
    };
  }
}
