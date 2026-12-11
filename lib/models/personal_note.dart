
// ======================================================
// KNOW UR RIGHTS - PERSONAL NOTE MODEL
// ======================================================
// This model defines the structure of a personal note
// used in the Know Ur Rights application.
//
// For Practical 2, the model supports SQLite storage
// through toMap() and fromMap() methods.

class PersonalNote {
  // ----------------------------------------------------
  // 1. NOTE DATA ATTRIBUTES
  // ----------------------------------------------------

  // Unique identifier assigned by the SQLite database.
  // Null when a new note has not been saved yet.
  final int? id;

  // Stores the title entered by the user.
  final String title;

  // Stores the category name for display in the UI.
  final String category;

  // Foreign key referencing the categories table.
  final int? categoryId;

  // Stores the detailed description of the user's concern.
  final String description;

  // Identifies whether the note is an example note.
  final bool isExample;

  // ----------------------------------------------------
  // 2. PERSONAL NOTE CONSTRUCTOR
  // ----------------------------------------------------

  const PersonalNote({
    this.id,
    required this.title,
    required this.category,
    this.categoryId,
    required this.description,
    this.isExample = false,
  });

  // ----------------------------------------------------
  // 3. CONVERT OBJECT TO MAP
  // ----------------------------------------------------

  // Converts a PersonalNote object into a Map that
  // can be inserted or updated in the SQLite database.

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'note_id': id,
      'title': title,
      'description': description,
      'category_id': categoryId,
      'is_example': isExample ? 1 : 0,
    };
  }

  // ----------------------------------------------------
  // 4. CONVERT MAP TO OBJECT
  // ----------------------------------------------------

  // Converts a record retrieved from SQLite into
  // a PersonalNote object for use in the application.

  factory PersonalNote.fromMap(Map<String, dynamic> map) {
    return PersonalNote(
      id: map['note_id'] as int,
      title: map['title'] as String,
      category: map['category_name'] as String,
      categoryId: map['category_id'] as int,
      description: map['description'] as String,
      isExample: map['is_example'] == 1,
    );
  }
}
