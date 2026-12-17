import 'package:flutter/material.dart';

// Import the authentication service.
// Used to retrieve the currently logged-in user's details
// and clear the authenticated session when logging out.
import '../services/auth_service.dart';

// Import the login screen.
// Used to redirect the user to Login after logout.
import 'login_screen.dart';

// ============================================================
// KNOW YOUR RIGHTS - PROFILE SCREEN
// ============================================================
// This screen displays the account information of the
// currently authenticated user.
//
// It allows users to:
// 1. View their registered full name.
// 2. View their registered email address.
// 3. Log out of their account.
//
// Account information is retrieved from AuthService.
// Logout clears the session without deleting the account
// or the user's personal notes.

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // ----------------------------------------------------------
  // 1. APPLICATION COLOUR PALETTE
  // ----------------------------------------------------------
  // Defines the colours used throughout the Profile screen.
  // These colours maintain consistency with the existing
  // Know Your Rights application design.

  static const Color cream = Color(0xFFFFF8F0);
  static const Color navy = Color(0xFF183F60);
  static const Color blue = Color(0xFF659BC3);
  static const Color brown = Color(0xFF987A65);

  // ----------------------------------------------------------
  // 2. REUSABLE ACCOUNT INFORMATION TILE
  // ----------------------------------------------------------
  // Creates a reusable interface component for displaying
  // individual pieces of account information.
  //
  // Parameters:
  // icon  - Represents the type of information.
  // title - Describes the information being displayed.
  // value - Displays the actual user information.
  //
  // This method avoids repeating the same UI code for
  // the user's name and email address.

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      // Adds spacing between account information tiles.
      margin: const EdgeInsets.only(bottom: 16),

      // Adds internal spacing around the information.
      padding: const EdgeInsets.all(16),

      // Applies the white background, rounded corners
      // and border to the information container.
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFCAD9E5),
        ),
      ),

      // Row positions the icon and information horizontally.
      child: Row(
        children: [
          // Displays an icon representing the information.
          Icon(
            icon,
            color: navy,
            size: 25,
          ),

          const SizedBox(width: 15),

          // Expanded allows the text to use the remaining width.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Displays the information heading.
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 5),

                // Displays the actual account information.
                Text(
                  value,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // 3. LOGOUT FUNCTION
  // ----------------------------------------------------------
  // Handles the logout process.
  //
  // Before logging out, the application displays a
  // confirmation dialog to prevent accidental logout.
  //
  // If the user confirms:
  // 1. AuthService clears the current user session.
  // 2. All previous navigation routes are removed.
  // 3. The user is redirected to the Login screen.
  //
  // The registered account and personal notes remain
  // stored in the SQLite database.

  Future<void> _logout(BuildContext context) async {

    // Display a confirmation dialog before logging out.
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          // Dialog heading.
          title: const Text('Log Out'),

          // Asks the user to confirm the action.
          content: const Text(
            'Are you sure you want to log out of your account?',
          ),

          // Provides Cancel and Log Out options.
          actions: [
            // Cancel closes the dialog without logging out.
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            // Confirms the logout operation.
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              // Applies the application's button colours.
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
              ),

              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    // Stops the logout process if the user cancels.
    if (confirm != true) return;

    // Checks whether the Profile screen is still active.
    if (!context.mounted) return;

    // Clears the currently authenticated user session.
    // This does not delete the registered account
    // or the user's saved personal notes.
    AuthService.instance.logout();

    // Removes all previous screens from the navigation stack.
    // This prevents the user from returning to the Dashboard
    // by pressing the device's Back button after logout.
    //
    // The Login screen becomes the new starting screen.
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),

      // Returning false removes every previous route.
      (route) => false,
    );
  }

  // ----------------------------------------------------------
  // 4. BUILD PROFILE SCREEN
  // ----------------------------------------------------------
  // Constructs the complete Profile interface.
  //
  // Retrieves the current authenticated user from AuthService
  // and displays the user's registered account information.

  @override
  Widget build(BuildContext context) {

    // Retrieves the currently logged-in user.
    // The currentUser property returns an AppUser object
    // containing the user's ID, full name and email.
    final user = AuthService.instance.currentUser;

    // Scaffold provides the basic screen structure,
    // including the AppBar and main body.
    return Scaffold(

      // Sets the Profile screen background colour.
      backgroundColor: cream,

      // ------------------------------------------------------
      // 5. PROFILE APP BAR
      // ------------------------------------------------------
      // Displays the screen title and Back navigation icon.
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,

        // Changes the Back icon colour.
        iconTheme: const IconThemeData(
          color: navy,
        ),

        title: const Text(
          'My Account',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // ------------------------------------------------------
      // 6. MAIN PROFILE CONTENT
      // ------------------------------------------------------
      // SafeArea prevents the content from overlapping
      // the device's system status bar and screen edges.
      body: SafeArea(
        child: SingleChildScrollView(

          // Adds spacing around the screen content.
          child: Padding(
            padding: const EdgeInsets.all(22),

            // Column arranges all profile components vertically.
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [

                const SizedBox(height: 20),

                // ------------------------------------------------
                // 7. USER PROFILE AVATAR
                // ------------------------------------------------
                // CircleAvatar displays a circular profile icon.
                // A default icon is used because the application
                // does not currently store profile photographs.
                const CircleAvatar(
                  radius: 48,
                  backgroundColor: Color(0xFFE5EEF5),
                  child: Icon(
                    Icons.person,
                    size: 55,
                    color: navy,
                  ),
                ),

                const SizedBox(height: 18),

                // ------------------------------------------------
                // 8. DISPLAY USER'S FULL NAME
                // ------------------------------------------------
                // Retrieves the full name from the authenticated
                // user's AppUser object.
                //
                // A default value is displayed if the information
                // is unavailable.
                Text(
                  user?.fullName ?? 'User',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                // Displays the Profile screen description.
                const Text(
                  'Account Information',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: blue,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 35),

                // ------------------------------------------------
                // 9. PERSONAL DETAILS SECTION
                // ------------------------------------------------
                // Introduces the section containing the user's
                // registered account information.
                const Text(
                  'Personal Details',
                  style: TextStyle(
                    color: navy,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 18),

                // Displays the registered full name.
                // The information is retrieved from AuthService.
                _buildInfoTile(
                  icon: Icons.person_outline,
                  title: 'Full Name',
                  value: user?.fullName ?? 'Not available',
                ),

                // Displays the registered email address.
                // This is the email used during registration.
                _buildInfoTile(
                  icon: Icons.email_outlined,
                  title: 'Email Address',
                  value: user?.email ?? 'Not available',
                ),

                const SizedBox(height: 25),

                // ------------------------------------------------
                // 10. LOGOUT BUTTON
                // ------------------------------------------------
                // Allows the authenticated user to log out.
                //
                // When pressed, the _logout() method displays
                // a confirmation dialog before clearing
                // the current authentication session.
                SizedBox(
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: () => _logout(context),

                    // Logout icon.
                    icon: const Icon(Icons.logout),

                    // Logout button label.
                    label: const Text(
                      'Log Out',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    // Defines the logout button appearance.
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navy,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ------------------------------------------------
                // 11. APPLICATION TAGLINE
                // ------------------------------------------------
                // Displays the application tagline at the
                // bottom of the Profile screen.
                const Text(
                  'Know Your Rights. Empower Yourself.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: brown,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}