
import 'package:flutter/material.dart';

// Shared application colours.
import '../theme/app_colors.dart';

// Personal note model.
import '../models/personal_note.dart';

// SQLite database helper.
import '../services/database_helper.dart';

// Reusable UI components.
import '../widgets/app_bottom_navigation.dart';
import '../widgets/note_card.dart';
import '../widgets/note_action_button.dart';

// Screens used for navigation.
import 'dashboard_screen.dart';
import 'explore_rights_screen.dart';
import 'create_edit_note_screen.dart';

// ======================================================
// KNOW UR RIGHTS - MY NOTES SCREEN
// ======================================================
// This screen allows users to view, create and edit
// personal notes related to their rights and concerns.
//
// SQLite is used to store notes locally on the device.
// FutureBuilder retrieves and displays saved notes.
//
// StatefulWidget allows the notes list to refresh
// whenever a note is created or edited.

class MyNotesScreen extends StatefulWidget {
  const MyNotesScreen({super.key});

  @override
  State<MyNotesScreen> createState() => _MyNotesScreenState();
}

class _MyNotesScreenState extends State<MyNotesScreen> {

  // ----------------------------------------------------
  // 1. RETRIEVE NOTES FROM SQLITE
  // ----------------------------------------------------

  // Stores the Future used by FutureBuilder
  // to retrieve personal notes from SQLite.
  late Future<List<PersonalNote>> _notesFuture;

  @override
  void initState() {
    super.initState();

    // Load saved notes when the screen is opened.
    _notesFuture = DatabaseHelper.instance.getNotes();
  }

  // ----------------------------------------------------
  // 2. REFRESH NOTES LIST
  // ----------------------------------------------------

  // Retrieves the latest notes from SQLite
  // and updates the screen.
  void _refreshNotes() {
    if (!context.mounted) return;

    setState(() {
      _notesFuture = DatabaseHelper.instance.getNotes();
    });
  }

  // ----------------------------------------------------
  // 3. CREATE NEW NOTE
  // ----------------------------------------------------

  // Opens the Create Note screen.
  // The new note is saved directly into SQLite.

  Future<void> _createNote(BuildContext context) async {

    final newNote = await Navigator.push<PersonalNote>(
      context,
      MaterialPageRoute(
        builder: (_) => const CreateEditNoteScreen(),
      ),
    );

    if (!context.mounted || newNote == null) return;

    try {
      // Insert the new note into SQLite.
      await DatabaseHelper.instance.insertNote(newNote);

      if (!context.mounted) return;

      // Refresh the notes list from the database.
      _refreshNotes();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Note saved successfully!'),
        ),
      );

    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save note: $e'),
        ),
      );
    }
  }

  // ----------------------------------------------------
  // 4. EDIT EXISTING NOTE
  // ----------------------------------------------------

  // Opens the Edit Note screen with the selected
  // note's existing information.
  //
  // Updates the existing database record using
  // its unique ID. If the note is an example
  // without a database ID, it is inserted first.

  // ----------------------------------------------------
  // EDIT EXISTING NOTE
  // ----------------------------------------------------

  Future<void> _editNote(
    BuildContext context,
    PersonalNote note,
  ) async {

    final updatedNote = await Navigator.push<PersonalNote>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateEditNoteScreen(
          existingNote: note,
        ),
      ),
    );

    if (!context.mounted || updatedNote == null) return;

    try {

      if (updatedNote.id == null) {

        // Insert an example note into SQLite.
        await DatabaseHelper.instance.insertNote(updatedNote);

      } else {

        // Update the existing SQLite record.
        await DatabaseHelper.instance.updateNote(updatedNote);
      }

      if (!context.mounted) return;

      // Refresh the notes list.
      _refreshNotes();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Note updated successfully!'),
        ),
      );

    } catch (e) {

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update note: $e'),
        ),
      );
    }
  }


  // ----------------------------------------------------
  // DELETE NOTE FROM SQLITE
  // ----------------------------------------------------
  Future<void> _deleteNote(
    BuildContext context,
    PersonalNote note,
  ) async {

    // Ask for confirmation before deleting.
    final confirmDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Note?'),

          content: const Text(
            'Are you sure you want to delete this note? '
            'This action cannot be undone.',
          ),

          actions: [

            // Cancel deletion.
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            // Confirm deletion.
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmDelete != true) {
      return;
    }

    try {

      // Check whether the note has a database ID.
      if (note.id == null) {
        throw Exception('Note ID is missing.');
      }

      // Delete the selected note from SQLite.
      final deletedRows =
          await DatabaseHelper.instance.deleteNote(note.id!);

      if (!context.mounted) return;

      if (deletedRows == 0) {
        throw Exception('Note could not be found.');
      }

      // Refresh the notes list.
      _refreshNotes();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Note deleted successfully!'),
        ),
      );

    } catch (e) {

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete note: $e'),
        ),
      );
    }
  }


  // ----------------------------------------------------
  // 5. EXPLORE RIGHTS NAVIGATION
  // ----------------------------------------------------

  // Opens the Explore Rights screen.
  void _openExplore(BuildContext context) {

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExploreRightsScreen(

          // Home button returns to Dashboard.
          onHomeTap: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => const DashboardScreen(),
              ),
              (route) => false,
            );
          },

          // Notes button returns to My Notes.
          onNotesTap: () {
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // 6. NOTE CATEGORY BACKGROUND COLOURS
  // ----------------------------------------------------

  Color _categoryBackground(String category) {

    switch (category) {

      case 'Employment':
        return AppColors.employment;

      case 'Consumer':
        return AppColors.consumer;

      case 'Digital':
        return AppColors.digital;

      case 'Housing':
        return AppColors.housing;

      default:
        return AppColors.blueGrey;
    }
  }

  // ----------------------------------------------------
  // 7. NOTE CATEGORY TEXT COLOURS
  // ----------------------------------------------------

  Color _categoryTextColor(String category) {

    switch (category) {

      case 'Employment':
        return AppColors.brown;

      case 'Consumer':
        return AppColors.online;

      default:
        return AppColors.navy;
    }
  }

  // ----------------------------------------------------
  // 8. BUILD MAIN MY NOTES SCREEN
  // ----------------------------------------------------

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,

      // ------------------------------------------------
      // 9. BOTTOM NAVIGATION BAR
      // ------------------------------------------------

      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 2,

        onTap: (index) {

          // HOME - Return to Dashboard.
          if (index == 0) {

            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => const DashboardScreen(),
              ),
              (route) => false,
            );
          }

          // EXPLORE - Open Explore Rights.
          else if (index == 1) {
            _openExplore(context);
          }
        },
      ),

      // ------------------------------------------------
      // 10. MAIN SCREEN CONTENT
      // ------------------------------------------------

      body: SafeArea(
        child: SingleChildScrollView(

          padding: const EdgeInsets.fromLTRB(
            20, 24, 20, 24,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              // My Notes header.
              _buildHeader(),

              const SizedBox(height: 28),

              // ----------------------------------------
              // 11. SAVED NOTES SECTION
              // ----------------------------------------

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                children: [

                  const Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      Text(
                        'Saved Notes',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                      ),

                      SizedBox(height: 5),

                      Text(
                        'Your personal notes',
                        style: TextStyle(
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  // Create Note button.
                  NoteActionButton(
                    onPressed: () => _createNote(context),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ----------------------------------------
              // 12. RETRIEVE NOTES USING FUTUREBUILDER
              // ----------------------------------------

              FutureBuilder<List<PersonalNote>>(

                // Retrieve notes directly from SQLite.
                future: _notesFuture,

                builder: (context, snapshot) {

                  // Show loading indicator.
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {

                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  // Handle database retrieval errors.
                  if (snapshot.hasError) {

                    return const Center(
                      child: Text(
                        'Unable to load notes. Please try again.',
                        style: TextStyle(
                          color: AppColors.navy,
                          fontSize: 13,
                        ),
                      ),
                    );
                  }

                  // Retrieve notes from SQLite.
                  final savedNotes = snapshot.data ?? [];

                  // ------------------------------------
                  // 13. EMPTY NOTES MESSAGE
                  // ------------------------------------

                  if (savedNotes.isEmpty) {

                    return const Padding(
                      padding: EdgeInsets.all(24),

                      child: Center(
                        child: Text(
                          'No notes yet. Tap + to create one.',
                          style: TextStyle(
                            color: AppColors.navy,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }

                  // ------------------------------------
                  // 14. DISPLAY SAVED NOTES
                  // ------------------------------------

                  return ListView.separated(

                    shrinkWrap: true,

                    physics:
                        const NeverScrollableScrollPhysics(),

                    itemCount: savedNotes.length,

                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 22),

                    itemBuilder: (context, index) {

                      // Retrieve each note from SQLite.
                      final note = savedNotes[index];

                      return NoteCard(

                        // Display note category.
                        category: note.category,

                        // Display note information.
                        title: note.title,
                        description: note.description,

                        // Apply category background colour.
                        categoryColor:
                            _categoryBackground(note.category),

                        // Apply category text colour.
                        textColor:
                            _categoryTextColor(note.category),

                        // Identify example notes.
                        isExample: note.isExample,

                        // Edit selected note.
                        onEdit: () {
                          _editNote(context, note);
                        },

                        onDelete: () {
                          _deleteNote(context, note);
                        },
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 28),

              // ----------------------------------------
              // 15. SQLITE STORAGE INFORMATION
              // ----------------------------------------

              _buildInformationCard(),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // 16. MY NOTES HEADER
  // ----------------------------------------------------

  Widget _buildHeader() {

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: AppColors.brown,
        borderRadius: BorderRadius.circular(18),
      ),

      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Icon(
            Icons.edit_note,
            color: AppColors.white,
            size: 27,
          ),

          SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Text(
                  'My Notes',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),

                SizedBox(height: 6),

                Text(
                  'Keep your thoughts and concerns '
                  'in one place.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // 17. SQLITE STORAGE INFORMATION CARD
  // ----------------------------------------------------

  // Explains that personal notes are stored locally
  // using the SQLite database.

  Widget _buildInformationCard() {

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: AppColors.blueGrey,
        borderRadius: BorderRadius.circular(12),
      ),

      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Icon(
            Icons.info_outline,
            size: 21,
            color: AppColors.navy,
          ),

          SizedBox(width: 9),

          Expanded(
            child: Text(
              'Your personal notes are stored locally '
              'on this device using SQLite, even after '
              'the application is closed.',

              style: TextStyle(
                fontSize: 12,
                color: AppColors.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
