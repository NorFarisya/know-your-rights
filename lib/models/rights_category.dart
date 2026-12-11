
// ======================================================
// KNOW UR RIGHTS - RIGHTS CATEGORY MODEL
// ======================================================
// This model represents a rights category stored
// in the local SQLite database.
//
// Each category can be associated with multiple
// personal notes.

class RightsCategory {
  // ----------------------------------------------------
  // 1. CATEGORY DATA ATTRIBUTES
  // ----------------------------------------------------

  // Unique identifier assigned by the SQLite database.
  final int? id;

  // Name of the rights category.
  final String name;

  // ----------------------------------------------------
  // 2. CATEGORY CONSTRUCTOR
  // ----------------------------------------------------

  const RightsCategory({
    this.id,
    required this.name,
  });

  // ----------------------------------------------------
  // 3. CONVERT OBJECT TO MAP
  // ----------------------------------------------------

  // Converts a RightsCategory object into a Map
  // suitable for SQLite database operations.

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'category_id': id,
      'name': name,
    };
  }

  // ----------------------------------------------------
  // 4. CONVERT MAP TO OBJECT
  // ----------------------------------------------------

  // Converts a database record into a RightsCategory
  // object for use in the application.

  factory RightsCategory.fromMap(Map<String, dynamic> map) {
    return RightsCategory(
      id: map['category_id'] as int,
      name: map['name'] as String,
    );
  }
}
