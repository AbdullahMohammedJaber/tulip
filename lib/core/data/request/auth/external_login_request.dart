class ExternalLoginRequestModel {
  final String provider;
  final String idToken;

  ExternalLoginRequestModel({required this.provider, required this.idToken});

  Map<String, dynamic> toJson() {
    return {'provider': provider, 'idToken': idToken};
  }
}
