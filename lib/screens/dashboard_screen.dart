import 'package:flutter/material.dart';

// Imports the shared application colours to maintain
// consistent styling throughout the Know Your Rights app.
import '../theme/app_colors.dart';

// Imports reusable widgets used to build the Dashboard.
import '../widgets/rights_category_card.dart';
import '../widgets/app_bottom_navigation.dart';
import '../widgets/connectivity_status_card.dart';

// Imports the screens used for Dashboard navigation.
import 'my_notes_screen.dart';
import 'connectivity_screen.dart';
import 'explore_rights_screen.dart';

// Imports the Profile screen.
// This allows users to view their account information
// and access the logout functionality.
import 'profile_screen.dart';

// ======================================================
// KNOW YOUR RIGHTS - DASHBOARD SCREEN
// ======================================================
// The Dashboard is the main homepage displayed after
// the user successfully registers or logs in.
//
// It provides:
// 1. A welcome section and profile button.
// 2. An introduction to the application.
// 3. Four rights categories.
// 4. Bottom navigation.
// 5. Network connectivity information.
//
// StatelessWidget is used because the Dashboard itself
// does not manage changing data.
//
// Connectivity updates are handled separately by the
// reusable ConnectivityStatusCard widget.

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  // ----------------------------------------------------
  // 1. EXPLORE RIGHTS NAVIGATION
  // ----------------------------------------------------
  // Opens the Explore Rights screen when users select
  // a rights category or the Explore tab.
  //
  // The optional category parameter identifies which
  // rights category the user wants to explore.

  void _openExploreRights(
    BuildContext context, {
    String? category,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExploreRightsScreen(
          initialCategory: category,

          // Returns to Dashboard when Home is selected.
          onHomeTap: () {
            Navigator.pop(context);
          },

          // Opens My Notes when Notes is selected.
          onNotesTap: () {
            _openMyNotes(context);
          },
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // 2. MY NOTES NAVIGATION
  // ----------------------------------------------------
  // Opens the My Notes screen when users select
  // Notes from the bottom navigation bar.
  //
  // My Notes allows users to view, create and edit
  // their personal notes.

  void _openMyNotes(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MyNotesScreen(),
      ),
    );
  }

  // ----------------------------------------------------
  // 3. CONNECTIVITY STATUS NAVIGATION
  // ----------------------------------------------------
  // Opens the full Connectivity Status screen when
  // the user taps the Dashboard connectivity card.
  //
  // The Connectivity Status screen displays network
  // information and explains offline accessibility.

  void _openConnectivity(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ConnectivityScreen(),
      ),
    );
  }

  // ----------------------------------------------------
  // 4. PROFILE SCREEN NAVIGATION
  // ----------------------------------------------------
  // Opens the Profile screen when the user taps
  // the profile icon on the Dashboard.
  //
  // The Profile screen displays:
  // 1. The user's registered full name.
  // 2. The user's registered email address.
  // 3. The logout button.
  //
  // Navigator.push() places the Profile screen
  // on top of the existing Dashboard screen.

  void _openProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );
  }

  // ----------------------------------------------------
  // 5. BUILD MAIN DASHBOARD SCREEN
  // ----------------------------------------------------
  // Builds the Dashboard interface containing the
  // welcome section, introduction, rights categories,
  // connectivity card and bottom navigation.

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // Sets the Dashboard background using the
      // shared application colour palette.
      backgroundColor: AppColors.background,

      // ------------------------------------------------
      // 6. BOTTOM NAVIGATION BAR
      // ------------------------------------------------
      // AppBottomNavigation is a reusable widget
      // shared between the Dashboard and My Notes.
      //
      // currentIndex: 0 indicates that Home is the
      // currently selected navigation destination.

      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 0,

        // Handles navigation when users select an item
        // from the bottom navigation bar.
        onTap: (index) {

          // Index 0 represents the Home/Dashboard tab.
          // No navigation is needed because users
          // are already viewing the Dashboard.
          if (index == 0) {
            return;
          }

          // Index 1 represents Explore Rights.
          // Opens the Explore Rights screen.
          if (index == 1) {
            _openExploreRights(context);
          }

          // Index 2 represents My Notes.
          // Opens the My Notes screen.
          if (index == 2) {
            _openMyNotes(context);
          }
        },
      ),

      // ------------------------------------------------
      // 7. MAIN DASHBOARD CONTENT
      // ------------------------------------------------
      // SafeArea prevents Dashboard content from
      // overlapping the device's status bar and edges.

      body: SafeArea(
        child: SingleChildScrollView(

          // Adds spacing around the Dashboard content.
          padding: const EdgeInsets.fromLTRB(
            20,
            24,
            20,
            24,
          ),

          // Column arranges the Dashboard components
          // vertically from top to bottom.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Displays the welcome message and
              // functional profile navigation button.
              _buildWelcomeCard(context),

              const SizedBox(height: 20),

              // Displays introductory information
              // about the Know Your Rights application.
              _buildIntroCard(),

              const SizedBox(height: 28),

              // ------------------------------------
              // 8. RIGHTS CATEGORY SECTION HEADING
              // ------------------------------------
              // Introduces the four main rights
              // categories available in the application.

              const Text(
                'Explore Categories',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),

              const SizedBox(height: 12),

              // ------------------------------------
              // 9. FIRST CATEGORY ROW:
              // EMPLOYMENT AND CONSUMER
              // ------------------------------------
              // Displays two rights category cards
              // horizontally within the Dashboard.

              Row(
                children: [

                  // EMPLOYMENT RIGHTS CATEGORY
                  //
                  // Provides access to information
                  // about common workplace concerns.
                  Expanded(
                    child: RightsCategoryCard(
                      title: 'Employment',
                      subtitle: 'Workplace issues',
                      icon: Icons.work_outline,

                      // Sets the Employment category colour.
                      backgroundColor: const Color(0xFFE8D6C4),

                      // Opens the Employment category.
                      onTap: () {
                        _openExploreRights(
                          context,
                          category: 'Employment',
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 20),

                  // CONSUMER RIGHTS CATEGORY
                  //
                  // Provides access to information
                  // about purchases and refund issues.
                  Expanded(
                    child: RightsCategoryCard(
                      title: 'Consumer',
                      subtitle: 'Purchases & refunds',
                      icon: Icons.shopping_cart_outlined,

                      // Uses the shared Consumer category colour.
                      backgroundColor: AppColors.consumer,

                      // Opens the Consumer category.
                      onTap: () {
                        _openExploreRights(
                          context,
                          category: 'Consumer',
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ------------------------------------
              // 10. SECOND CATEGORY ROW:
              // DIGITAL AND HOUSING
              // ------------------------------------
              // Displays the remaining two rights
              // categories horizontally.

              Row(
                children: [

                  // DIGITAL RIGHTS CATEGORY
                  //
                  // Provides access to information
                  // about digital safety and privacy.
                  Expanded(
                    child: RightsCategoryCard(
                      title: 'Digital',
                      subtitle: 'Online safety',
                      icon: Icons.verified_user_outlined,

                      // Uses the shared Digital category colour.
                      backgroundColor: AppColors.digital,

                      // Opens the Digital category.
                      onTap: () {
                        _openExploreRights(
                          context,
                          category: 'Digital',
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 20),

                  // HOUSING RIGHTS CATEGORY
                  //
                  // Provides access to information
                  // about rental and tenancy concerns.
                  Expanded(
                    child: RightsCategoryCard(
                      title: 'Housing',
                      subtitle: 'Rent & tenancy',
                      icon: Icons.home_outlined,

                      // Uses the shared Housing category colour.
                      backgroundColor: AppColors.housing,

                      // Opens the Housing category.
                      onTap: () {
                        _openExploreRights(
                          context,
                          category: 'Housing',
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 26),

              // ------------------------------------
              // 11. CONNECTIVITY STATUS CARD
              // ------------------------------------
              // Displays the reusable ConnectivityStatusCard.
              //
              // The card receives network status updates
              // from the shared ConnectivityService.
              //
              // Tapping the card opens the full
              // Connectivity Status screen.

              ConnectivityStatusCard(
                onTap: () {
                  _openConnectivity(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // 12. DASHBOARD WELCOME CARD
  // ----------------------------------------------------
  // Creates the brown welcome card displayed at the
  // top of the Dashboard.
  //
  // It contains:
  // 1. Application name.
  // 2. Welcome message.
  // 3. Application tagline.
  // 4. Profile button.

  Widget _buildWelcomeCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      // Applies the brown background and rounded corners.
      decoration: BoxDecoration(
        color: AppColors.brown,
        borderRadius: BorderRadius.circular(20),
      ),

      // Row positions the welcome information
      // and profile button horizontally.
      child: Row(
        children: [

          // Expanded allows the welcome text to
          // use the remaining available width.
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Displays the application name.
                Text(
                  'KNOW YOUR RIGHTS',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                  ),
                ),

                SizedBox(height: 6),

                // Displays the main welcome message.
                Text(
                  'Hello, welcome!',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 6),

                // Displays the application tagline.
                Text(
                  'Understand your rights, '
                  'one step at a time.',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // ------------------------------------
          // 13. PROFILE BUTTON
          // ------------------------------------
          // CircleAvatar creates a circular background
          // around the profile button.
          //
          // IconButton allows users to open their
          // Account Information screen.

          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.cream,

            child: IconButton(
              tooltip: 'Profile',

              // Displays the profile icon.
              icon: const Icon(
                Icons.person_outline,
                color: AppColors.navy,
                size: 29,
              ),

              // Opens the Profile screen when tapped.
              // The Profile screen displays the user's
              // registered information and logout option.
              onPressed: () {
                _openProfile(context);
              },
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // 14. DASHBOARD INTRODUCTION CARD
  // ----------------------------------------------------
  // Creates the introductory summary card displayed
  // below the Dashboard welcome header.
  //
  // This section explains the application's purpose
  // and encourages users to explore common legal
  // issues in Malaysia.

  Widget _buildIntroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      // Applies the shared blue-grey background
      // and rounded corners.
      decoration: BoxDecoration(
        color: AppColors.blueGrey,
        borderRadius: BorderRadius.circular(18),
      ),

      // Row places the book icon beside
      // the introductory information.
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Book icon represents rights-related
          // information and learning resources.
          Icon(
            Icons.menu_book_outlined,
            size: 23,
          ),

          SizedBox(width: 8),

          // Expanded allows the description to wrap
          // naturally within the available screen width.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Displays the introduction heading.
                Text(
                  'Your rights, made simple',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 6),

                // Displays a brief explanation
                // of the application's purpose.
                Text(
                  'Explore common legal issues in Malaysia '
                  'and learn about possible next steps.',
                  style: TextStyle(
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}