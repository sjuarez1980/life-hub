import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/auth/auth_state.dart';

void main() {
  Account account(String name) => Account(
    id: 'user00000000001',
    email: 'steve@example.com',
    name: name,
    serverUrl: 'https://x',
  );

  test('first name is the first word of the account name', () {
    expect(account('Steve Juarez').firstName, 'Steve');
    expect(account('  Whitney  ').firstName, 'Whitney');
    expect(account('Mary   Ann Smith').firstName, 'Mary');
  });

  test('no name gives no first name (never the email)', () {
    expect(account('').firstName, isNull);
    expect(account('   ').firstName, isNull);
    expect(account('').displayName, 'steve@example.com');
  });
}
