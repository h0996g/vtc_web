import 'package:flutter_test/flutter_test.dart';
import 'package:vtc_web/features/auth/data/models/admin_model.dart';

void main() {
  group('AdminModel.fromJson', () {
    test('parses a full profile', () {
      final admin = AdminModel.fromJson({
        'id': 'a1',
        'email': 'admin@vtc.dz',
        'firstName': 'Admin',
        'lastName': 'User',
        'role': 'ADMIN',
      });

      expect(admin.fullName, 'Admin User');
    });

    // An admin created with `create-admin` and no --first/--last has null
    // names in the database; the profile endpoint returns them as null.
    test('accepts null first and last names', () {
      final admin = AdminModel.fromJson({
        'id': 'a1',
        'email': 'admin@example.com',
        'firstName': null,
        'lastName': null,
        'role': 'ADMIN',
        'phoneNumber': '+213555000001',
      });

      expect(admin.firstName, '');
      expect(admin.lastName, '');
      expect(admin.fullName, '');
      expect(admin.email, 'admin@example.com');
    });
  });
}
