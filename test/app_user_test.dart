import 'package:flutter_test/flutter_test.dart';
import 'package:know_your_rights/models/app_user.dart';

void main() {
  test('AppUser converts identity information to a map', () {
    const user = AppUser(
      fullName: 'Test User',
      email: 'test@example.com',
    );

    final map = user.toMap();

    expect(map['full_name'], 'Test User');
    expect(map['email'], 'test@example.com');
    expect(map.containsKey('user_id'), false);
  });

  test('AppUser creates a user object from a database map', () {
    final user = AppUser.fromMap({
      'user_id': 1,
      'full_name': 'Test User',
      'email': 'test@example.com',
    });

    expect(user.id, 1);
    expect(user.fullName, 'Test User');
    expect(user.email, 'test@example.com');
  });
}