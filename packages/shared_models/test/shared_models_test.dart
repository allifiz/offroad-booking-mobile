import 'package:flutter_test/flutter_test.dart';
import 'package:shared_models/shared_models.dart';

void main() {
  test('parses an API user', () {
    final user = User.fromJson({
      'id': 1,
      'name': 'Customer',
      'email': 'customer@example.com',
      'role': 'customer',
      'status': 'active',
    });

    expect(user.id, 1);
    expect(user.role, UserRole.customer);
  });
}
