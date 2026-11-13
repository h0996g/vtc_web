import '../../domain/entities/verification_entity.dart';

/// Parses one entry of the distinct-users list returned by `GET /docs/admin`
/// (`{ id, firstName, lastName, email }` — names are nullable per the API).
class VerificationUserModel extends VerificationUser {
  const VerificationUserModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.email,
  });

  factory VerificationUserModel.fromJson(Map<String, dynamic> json) {
    return VerificationUserModel(
      id: json['id'] as String,
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
    );
  }
}
