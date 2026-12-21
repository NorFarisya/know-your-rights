import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:know_your_rights/models/personal_note.dart';
import 'package:know_your_rights/services/auth_service.dart';
import 'package:know_your_rights/services/database_helper.dart';

// ======================================================
// KNOW YOUR RIGHTS - BACKEND INTEGRATION TEST
// ======================================================
//
// Verifies the integration between AuthService,
// DatabaseHelper and the PersonalNote model.
//
// Tests registration, password verification, login,
// logout, CRUD operations and account separation.

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Authentication and user-specific CRUD integration', (
    tester,
  ) async {
    // ------------------------------------------------
    // 1. INITIALIZE TEST ENVIRONMENT
    // ------------------------------------------------

    // Prevent the test from running against the
    // application's normal database.

    expect(
      const bool.fromEnvironment('KYR_BACKEND_TEST'),
      isTrue,
      reason: 'Backend test database must be enabled.',
    );

    final auth = AuthService.instance;
    final database = DatabaseHelper.instance;

    // Generate unique test emails for each test run.
    // This avoids duplicate test account conflicts.

    final timestamp = DateTime.now().microsecondsSinceEpoch;

    final emailA = 'test-a-$timestamp@example.com';
    final emailB = 'test-b-$timestamp@example.com';

    const password = 'TestPassword123!';

    auth.logout();

    debugPrint('======================================');
    debugPrint('BACKEND INTEGRATION TEST STARTED');
    debugPrint('======================================');

    // ------------------------------------------------
    // 2. REGISTER USER A
    // ------------------------------------------------

    final userA = await auth.register(
      fullName: 'Test User A',
      email: emailA,
      password: password,
    );

    final userIdA = userA.id!;

    expect(auth.isLoggedIn, isTrue);
    expect(auth.currentUser?.id, userIdA);

    debugPrint('PASS: User A registered successfully');

    // ------------------------------------------------
    // 3. VERIFY PASSWORD STORAGE
    // ------------------------------------------------

    final accountA = await database.getUserByEmail(emailA);

    expect(accountA, isNotNull);

    // The stored password must not be plaintext.

    expect(accountA!['password_hash'], isNot(password));

    expect(accountA['password_salt'], isNotEmpty);

    debugPrint('PASS: Password hash and salt stored');

    // ------------------------------------------------
    // 4. REJECT DUPLICATE REGISTRATION
    // ------------------------------------------------

    await expectLater(
      auth.register(
        fullName: 'Duplicate User',
        email: emailA.toUpperCase(),
        password: password,
      ),
      throwsA(isA<AuthException>()),
    );

    debugPrint('PASS: Duplicate email rejected');

    // ------------------------------------------------
    // 5. LOGOUT AND REJECT INCORRECT PASSWORD
    // ------------------------------------------------

    auth.logout();

    expect(auth.isLoggedIn, isFalse);
    expect(auth.currentUser, isNull);

    await expectLater(
      auth.login(email: emailA, password: 'IncorrectPassword123!'),
      throwsA(isA<AuthException>()),
    );

    expect(auth.isLoggedIn, isFalse);

    debugPrint('PASS: Incorrect password rejected');

    // ------------------------------------------------
    // 6. LOGIN WITH CORRECT CREDENTIALS
    // ------------------------------------------------

    final loggedInUser = await auth.login(email: emailA, password: password);

    expect(loggedInUser.id, userIdA);
    expect(auth.requireUserId(), userIdA);

    debugPrint('PASS: Correct credentials accepted');

    // ------------------------------------------------
    // 7. RETRIEVE RIGHTS CATEGORY
    // ------------------------------------------------

    final categories = await database.getCategories();

    expect(categories.length, 4);

    final category = categories.firstWhere((item) => item.name == 'Employment');

    // ------------------------------------------------
    // 8. CREATE PERSONAL NOTE FOR USER A
    // ------------------------------------------------

    final noteA = PersonalNote(
      title: 'User A Test Note',
      category: category.name,
      categoryId: category.id,
      description: 'This note belongs to User A.',
    );

    final noteIdA = await database.insertNote(
      noteA,
      userId: auth.requireUserId(),
    );

    expect(noteIdA, greaterThan(0));

    debugPrint('PASS: User A note created');

    // ------------------------------------------------
    // 9. READ USER A'S PERSONAL NOTE
    // ------------------------------------------------

    final notesA = await database.getNotesForUser(auth.requireUserId());

    final savedNoteA = notesA.firstWhere((note) => note.id == noteIdA);

    expect(savedNoteA.title, noteA.title);
    expect(savedNoteA.description, noteA.description);
    expect(savedNoteA.userId, userIdA);

    debugPrint('PASS: User A note retrieved correctly');

    // ------------------------------------------------
    // 10. REGISTER USER B
    // ------------------------------------------------

    auth.logout();

    final userB = await auth.register(
      fullName: 'Test User B',
      email: emailB,
      password: password,
    );

    final userIdB = userB.id!;

    expect(userIdA, isNot(userIdB));

    debugPrint('PASS: User B registered successfully');

    // ------------------------------------------------
    // 11. VERIFY UNIQUE PASSWORD SALTS
    // ------------------------------------------------

    // Both users have the same test password,
    // but their salts and hashes should be different.

    final accountB = await database.getUserByEmail(emailB);

    expect(accountB, isNotNull);

    expect(accountB!['password_salt'], isNot(accountA['password_salt']));

    expect(accountB['password_hash'], isNot(accountA['password_hash']));

    debugPrint('PASS: Unique password salts verified');

    // ------------------------------------------------
    // 12. VERIFY ACCOUNT SEPARATION
    // ------------------------------------------------

    final notesB = await database.getNotesForUser(auth.requireUserId());

    expect(notesB, isEmpty);

    debugPrint('PASS: User B cannot read User A notes');

    // ------------------------------------------------
    // 13. PREVENT CROSS-ACCOUNT UPDATE
    // ------------------------------------------------

    final unauthorizedNote = PersonalNote(
      id: noteIdA,
      title: 'Unauthorized Update',
      category: category.name,
      categoryId: category.id,
      description: 'This update must be rejected.',
    );

    final unauthorizedUpdate = await database.updateNote(
      unauthorizedNote,
      userId: auth.requireUserId(),
    );

    expect(unauthorizedUpdate, 0);

    debugPrint('PASS: User B cannot update User A note');

    // ------------------------------------------------
    // 14. PREVENT CROSS-ACCOUNT DELETE
    // ------------------------------------------------

    final unauthorizedDelete = await database.deleteNote(
      noteIdA,
      userId: auth.requireUserId(),
    );

    expect(unauthorizedDelete, 0);

    debugPrint('PASS: User B cannot delete User A note');

    // ------------------------------------------------
    // 15. CREATE USER B'S PERSONAL NOTE
    // ------------------------------------------------

    final noteIdB = await database.insertNote(
      PersonalNote(
        title: 'User B Test Note',
        category: category.name,
        categoryId: category.id,
        description: 'This note belongs to User B.',
      ),
      userId: auth.requireUserId(),
    );

    final savedNotesB = await database.getNotesForUser(auth.requireUserId());

    expect(savedNotesB.length, 1);
    expect(savedNotesB.first.id, noteIdB);
    expect(savedNotesB.first.userId, userIdB);

    debugPrint('PASS: User B note saved separately');

    // ------------------------------------------------
    // 16. RETURN TO USER A ACCOUNT
    // ------------------------------------------------

    auth.logout();

    await auth.login(email: emailA, password: password);

    final retainedNotesA = await database.getNotesForUser(auth.requireUserId());

    expect(retainedNotesA.length, 1);
    expect(retainedNotesA.first.id, noteIdA);

    // Verify that User B did not modify User A's note.

    expect(retainedNotesA.first.title, noteA.title);

    debugPrint('PASS: User A notes retained after account switch');

    // ------------------------------------------------
    // 17. UPDATE USER A'S PERSONAL NOTE
    // ------------------------------------------------

    final updatedNote = PersonalNote(
      id: noteIdA,
      title: 'Updated User A Note',
      category: category.name,
      categoryId: category.id,
      description: 'The note has been updated.',
    );

    final updatedRows = await database.updateNote(
      updatedNote,
      userId: auth.requireUserId(),
    );

    expect(updatedRows, 1);

    final updatedNotes = await database.getNotesForUser(auth.requireUserId());

    expect(updatedNotes.first.title, updatedNote.title);

    expect(updatedNotes.first.description, updatedNote.description);

    debugPrint('PASS: Personal note updated');

    // ------------------------------------------------
    // 18. DELETE USER A'S PERSONAL NOTE
    // ------------------------------------------------

    final deletedRows = await database.deleteNote(
      noteIdA,
      userId: auth.requireUserId(),
    );

    expect(deletedRows, 1);

    final remainingNotes = await database.getNotesForUser(auth.requireUserId());

    expect(remainingNotes, isEmpty);

    debugPrint('PASS: Personal note deleted');

    // ------------------------------------------------
    // 19. VERIFY USER B'S NOTE REMAINS UNAFFECTED
    // ------------------------------------------------

    auth.logout();

    await auth.login(email: emailB, password: password);

    final finalNotesB = await database.getNotesForUser(auth.requireUserId());

    expect(finalNotesB.length, 1);
    expect(finalNotesB.first.id, noteIdB);

    debugPrint('PASS: User B note remains unaffected');

    // ------------------------------------------------
    // 20. VERIFY LOGOUT
    // ------------------------------------------------

    auth.logout();

    expect(auth.isLoggedIn, isFalse);
    expect(auth.currentUser, isNull);

    expect(() => auth.requireUserId(), throwsA(isA<AuthException>()));

    debugPrint('PASS: Logout and session clearing');

    debugPrint('======================================');
    debugPrint('ALL BACKEND INTEGRATION CHECKS PASSED');
    debugPrint('======================================');
  });
}
