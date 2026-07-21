import 'package:api_client/api_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps common API status codes', () {
    const error = ApiException(
      kind: ApiErrorKind.unauthenticated,
      message: 'expired',
      statusCode: 401,
    );
    expect(error.statusCode, 401);
    expect(error.kind, ApiErrorKind.unauthenticated);
  });
}
