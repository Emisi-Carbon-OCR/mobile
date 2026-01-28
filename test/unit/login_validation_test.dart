import 'package:flutter_test/flutter_test.dart';

bool isLoginValid(String email, String password) {
  return email.isNotEmpty && password.isNotEmpty;
}

void main() {
  test('Login valid jika email dan password terisi', () {
    final result = isLoginValid('user@mail.com', '123456');
    expect(result, true);
  });

  test('Login tidak valid jika email kosong', () {
    final result = isLoginValid('', '123456');
    expect(result, false);
  });

  test('Login tidak valid jika password kosong', () {
    final result = isLoginValid('user@mail.com', '');
    expect(result, false);
  });
}
