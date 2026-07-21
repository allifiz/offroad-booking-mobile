import 'package:flutter_test/flutter_test.dart';
import 'package:shared_models/shared_models.dart';

void main() {
  test('constructs an auth session', () {
    const session = AuthSession(
      accessToken: 'token',
      user: User(
        id: 1,
        name: 'Customer',
        email: 'customer@example.com',
        role: UserRole.customer,
        status: 'active',
      ),
    );
    expect(session.accessToken, 'token');
  });
}
