import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../models/app_user.dart';
import 'database_helper.dart';

// ======================================================
// KNOW YOUR RIGHTS - AUTHENTICATION SERVICE
// ======================================================
// Manages user registration, login, password verification
// and the current authenticated user.
//
// All SQLite queries are handled by DatabaseHelper.

// Provides user-friendly authentication error messages.
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

// Derives a password hash in a background isolate.
// This prevents expensive password hashing from blocking
// the Flutter interface.

Future<String> _derivePasswordHash(
  ({String password, List<int> salt}) input,
) async {
  final algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 600000,
    bits: 256,
  );

  final secretKey = await algorithm.deriveKey(
    secretKey: SecretKey(utf8.encode(input.password)),
    nonce: input.salt,
  );

  final hashBytes = await secretKey.extractBytes();

  return base64Encode(hashBytes);
}

class AuthService {
  // ----------------------------------------------------
  // 1. SINGLETON INSTANCE
  // ----------------------------------------------------

  AuthService._();

  static final AuthService instance = AuthService._();

  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  // ----------------------------------------------------
  // 2. CURRENT USER SESSION
  // ----------------------------------------------------

  // Stores the currently authenticated user.
  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;

  bool get isLoggedIn => _currentUser != null;

  // Retrieves the ID of the currently authenticated user.
  // Prevents database operations without a valid session.

  int requireUserId() {
    final userId = _currentUser?.id;

    if (userId == null) {
      throw const AuthException('Please log in to access your personal notes.');
    }

    return userId;
  }

  //Instead of repeatedly checking whether the user is logged in throughout our screens, we can call one reusable method

  // ----------------------------------------------------
  // 3. GENERATE RANDOM PASSWORD SALT
  // ----------------------------------------------------

  List<int> _generateSalt() {
    final random = Random.secure();

    return List<int>.generate(16, (_) => random.nextInt(256));
  }

  // ----------------------------------------------------
  // 4. HASH PASSWORD
  // ----------------------------------------------------

  Future<String> _hashPassword(String password, List<int> salt) {
    return compute(_derivePasswordHash, (password: password, salt: salt));
  }

  // ----------------------------------------------------
  // 5. COMPARE PASSWORD HASHES
  // ----------------------------------------------------

  // Compares the generated hash with the stored hash.

  bool _hashesMatch(String first, String second) {
    final firstBytes = base64Decode(first);
    final secondBytes = base64Decode(second);

    if (firstBytes.length != secondBytes.length) {
      return false;
    }

    int difference = 0;

    for (int i = 0; i < firstBytes.length; i++) {
      difference |= firstBytes[i] ^ secondBytes[i];
    }

    return difference == 0;
  }

  // ----------------------------------------------------
  // 6. REGISTER NEW USER
  // ----------------------------------------------------

  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final normalizedName = fullName.trim();
    final normalizedEmail = email.trim().toLowerCase();

    // Validate the user's information.

    if (normalizedName.isEmpty) {
      throw const AuthException('Please enter your full name.');
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalizedEmail)) {
      throw const AuthException('Please enter a valid email address.');
    }

    if (password.length < 8) {
      throw const AuthException('Password must contain at least 8 characters.');
    }

    // Check whether the account already exists.

    final existingUser = await _databaseHelper.getUserByEmail(normalizedEmail);

    if (existingUser != null) {
      throw const AuthException('An account with this email already exists.');
    }

    // Generate a unique salt and password hash.

    final salt = _generateSalt();

    final passwordHash = await _hashPassword(password, salt);

    // Prepare the user's identity information.

    final newUser = AppUser(fullName: normalizedName, email: normalizedEmail);

    try {
      // Save the account in SQLite.

      final userId = await _databaseHelper.insertUser(
        newUser,
        passwordHash: passwordHash,
        passwordSalt: base64Encode(salt),
      );

      // Start the user's authenticated session.

      final registeredUser = AppUser(
        id: userId,
        fullName: normalizedName,
        email: normalizedEmail,
      );

      _currentUser = registeredUser;

      return registeredUser;
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw const AuthException('An account with this email already exists.');
      }

      rethrow;
    }
  }

  // ----------------------------------------------------
  // 7. LOGIN EXISTING USER
  // ----------------------------------------------------

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    // Retrieve the registered account from SQLite.

    final record = await _databaseHelper.getUserByEmail(normalizedEmail);

    if (record == null) {
      throw const AuthException('Incorrect email or password.');
    }

    // Retrieve the account's stored hash and salt.

    final storedHash = record['password_hash'] as String;

    final salt = base64Decode(record['password_salt'] as String);

    // Hash the entered password using the same salt.

    final enteredHash = await _hashPassword(password, salt);

    // Reject incorrect credentials.

    if (!_hashesMatch(storedHash, enteredHash)) {
      throw const AuthException('Incorrect email or password.');
    }

    // Start a session after successful verification.

    final user = AppUser.fromMap(record);

    _currentUser = user;

    return user;
  }

  // ----------------------------------------------------
  // 8. LOGOUT CURRENT USER
  // ----------------------------------------------------

  // Clears the current session without deleting
  // the user's registered account or personal notes.

  void logout() {
    _currentUser = null;
  }
}
