// ======================================================
// KNOW YOUR RIGHTS - APP USER MODEL
// ======================================================
// This model represents a registered user in the
// Know Your Rights application.
//
// It stores the user's identity information and supports
// conversion between Dart objects and SQLite records.
//
// Password hashing and verification are handled separately
// by the authentication service.

class AppUser {
  // 1. USER DATA ATTRIBUTES

  // Unique database ID assigned to each registered user.
  // Nullable because a new user has not yet been assigned
  // an ID before insertion into the database.
  final int? id;

  // Stores the registered user's full name.
  final String fullName;

  // Stores the registered user's email address.
  final String email;

  
  // 2. APP USER CONSTRUCTOR

  const AppUser({this.id, required this.fullName, required this.email});

  
  // 3. CONVERT USER OBJECT TO DATABASE MAP
  

  // Converts the user's identity information into a map
  // that can be used by SQLite database operations.

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'user_id': id,
      'full_name': fullName,
      'email': email,
    };
  }

  
  // 4. CONVERT DATABASE MAP TO USER OBJECT

  // Converts a retrieved SQLite record into an AppUser
  // object that can be used throughout the application.

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['user_id'] as int,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
    );
  }
}
