import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/auth/auth_failure.dart';
import 'package:pocketbase/pocketbase.dart';

void main() {
  String message(Object error, {String? badRequest}) =>
      AuthFailure.from(error, badRequest: badRequest).message;

  test('no connection', () {
    expect(message(ClientException()), AuthFailure.unreachable);
  });

  test('a plain 400 uses the caller-specific message', () {
    expect(
      message(
        ClientException(statusCode: 400),
        badRequest: AuthFailure.wrongCredentials,
      ),
      AuthFailure.wrongCredentials,
    );
  });

  test('a wrong current password is named as such', () {
    final error = ClientException(
      statusCode: 400,
      response: {
        'data': {
          'oldPassword': {'message': 'Missing or invalid old password.'},
        },
      },
    );
    expect(message(error), AuthFailure.wrongCurrentPassword);
  });

  test("other field errors pass on the server's words", () {
    final error = ClientException(
      statusCode: 400,
      response: {
        'data': {
          'newEmail': {'message': 'Invalid or already in use email.'},
        },
      },
    );
    expect(message(error), 'Invalid or already in use email.');
  });

  test('rate limits, ended sessions and server errors', () {
    expect(message(ClientException(statusCode: 429)), AuthFailure.tooManyAttempts);
    expect(message(ClientException(statusCode: 401)), contains('sign in again'));
    expect(message(ClientException(statusCode: 500)), contains('error 500'));
    expect(message(StateError('x')), contains('Something went wrong'));
  });

  test('an expired or used link says how to get a new one', () {
    final error = ClientException(
      statusCode: 400,
      response: {
        'data': {
          'token': {'code': 'validation_invalid_token', 'message': 'Invalid or expired token.'},
        },
      },
    );
    expect(message(error), AuthFailure.linkExpired);
  });
}
