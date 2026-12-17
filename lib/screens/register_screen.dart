import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'dashboard_screen.dart';

// ============================================================
// KNOW YOUR RIGHTS - REGISTRATION SCREEN
// ============================================================

// StatefulWidget manages the registration form and user input.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

  // Identifies the registration form and handles validation.
  final _formKey = GlobalKey<FormState>();

  // Stores the full name entered by the user.
  final TextEditingController _nameController =
      TextEditingController();

  // Stores the email address entered by the user.
  final TextEditingController _emailController =
      TextEditingController();

  // Stores the password entered by the user.
  final TextEditingController _passwordController =
      TextEditingController();

  // Stores the password confirmation.
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // Controls password visibility.
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Tracks whether registration is processing.
  // Used to display a loading indicator and prevent repeated submissions.
  bool _isLoading = false;

  // Defines the registration screen colour palette.
  static const Color cream = Color(0xFFFFF8F0);
  static const Color navy = Color(0xFF183F60);
  static const Color blue = Color(0xFF659BC3);
  static const Color borderBlue = Color(0xFFCAD9E5);
  static const Color grey = Color(0xFF7C858D);
  static const Color white = Color(0xFFFFFDFC);

  // Releases text controllers when the screen is removed.
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Displays messages to inform users about registration results.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: navy,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================================
  // USER REGISTRATION AND AUTHENTICATION
  // ==========================================================

  // Validates the form and registers a new user through AuthService.
  Future<void> _register() async {

    // Stops registration if any form validation fails.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Activates the loading indicator.
    setState(() {
      _isLoading = true;
    });

    try {

      // Sends the user's details to the authentication service.
      // AuthService handles:
      // 1. Email validation.
      // 2. Minimum 8-character password requirement.
      // 3. Duplicate email checking.
      // 4. Password hashing and salt generation.
      // 5. Saving the account into the SQLite database.
      // 6. Creating the authenticated user session.

      await AuthService.instance.register(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      // Checks whether this screen is still active.
      if (!mounted) return;

      // Displays a successful registration message.
      _showMessage('Account created successfully!');

      // Opens the dashboard only after successful registration.
      // Removes the previous registration screen from navigation.
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const DashboardScreen(),
        ),
        (route) => false,
      );

    } catch (e) {

      // Checks whether the screen is still active.
      if (!mounted) return;

      // Displays errors returned by AuthService.
      // Examples:
      // - Account already exists.
      // - Invalid email address.
      // - Password must contain at least 8 characters.
      _showMessage(e.toString());

    } finally {

      // Stops the loading indicator after registration finishes.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ==========================================================
  // REUSABLE INPUT FIELD DESIGN
  // ==========================================================

  // Creates consistent decorations for registration input fields.
  InputDecoration _fieldDecoration(
    String hint,
    IconData icon,
  ) {
    return InputDecoration(

      // Displays placeholder text.
      hintText: hint,

      hintStyle: const TextStyle(
        color: grey,
        fontSize: 14,
      ),

      // Displays an icon at the beginning of the field.
      prefixIcon: Icon(icon, color: navy),

      // Defines the input field background.
      filled: true,
      fillColor: white,

      // Adds spacing inside the input field.
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),

      // Defines the normal border.
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: borderBlue),
      ),

      // Defines the border when the field is selected.
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(
          color: blue,
          width: 1.7,
        ),
      ),

      // Displays a red border when validation fails.
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  // ==========================================================
  // REUSABLE PASSWORD FIELD
  // ==========================================================

  // Creates password fields with visibility controls and validation.
  Widget _passwordField({
    required String hint,
    required bool obscure,
    required VoidCallback toggle,
    required TextEditingController controller,
    required String? Function(String?) validator,
  }) {
    return TextFormField(

      // Connects the field to its controller.
      controller: controller,

      // Hides password characters when enabled.
      obscureText: obscure,

      decoration: _fieldDecoration(
        hint,
        Icons.lock_outline_rounded,
      ).copyWith(

        // Adds the show/hide password button.
        suffixIcon: IconButton(
          onPressed: toggle,

          icon: Icon(
            obscure
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: navy,
          ),
        ),
      ),

      // Applies the validation rules.
      validator: validator,
    );
  }

  // ==========================================================
  // REGISTRATION SCREEN USER INTERFACE
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),

            // Allows the registration form to scroll on smaller screens.
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 25,
                vertical: 12,
              ),

              // Connects the fields to the form validation system.
              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    // Back button returns to the previous screen.
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: _isLoading
                            ? null
                            : () {
                                Navigator.pop(context);
                              },
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: navy,
                        ),
                      ),
                    ),

                    // Displays the application logo.
                    Image.asset(
                      'lib/images/logo.png',
                      height: 78,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(height: 10),

                    // Displays the registration illustration.
                    Image.asset(
                      'lib/images/register_illustration.png',
                      height: 220,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(height: 5),

                    // Main registration heading.
                    const Text(
                      'Create Account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: navy,
                      ),
                    ),

                    const SizedBox(height: 7),

                    // Registration subtitle.
                    const Text(
                      'Join us and start exploring your rights.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontStyle: FontStyle.italic,
                        color: blue,
                      ),
                    ),

                    const SizedBox(height: 27),

                    // FULL NAME FIELD

                    const Text(
                      'Full Name',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: navy,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 9),

                    TextFormField(
                      controller: _nameController,

                      // Capitalises the first letter of each word.
                      textCapitalization: TextCapitalization.words,

                      decoration: _fieldDecoration(
                        'Enter your full name',
                        Icons.person_outline_rounded,
                      ),

                      // Checks whether the name is provided.
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your full name.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    // EMAIL ADDRESS FIELD

                    const Text(
                      'Email Address',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: navy,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 9),

                    TextFormField(
                      controller: _emailController,

                      // Opens an email-friendly keyboard.
                      keyboardType: TextInputType.emailAddress,

                      decoration: _fieldDecoration(
                        'Enter your email address',
                        Icons.email_outlined,
                      ),

                      // Validates the email address format.
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your email address.';
                        }

                        if (!RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        ).hasMatch(value.trim())) {
                          return 'Please enter a valid email.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    // PASSWORD FIELD

                    const Text(
                      'Password',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: navy,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 9),

                    _passwordField(
                      hint: 'Create a password',
                      obscure: _obscurePassword,
                      controller: _passwordController,

                      // Changes password visibility.
                      toggle: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },

                      // Requires a minimum of 8 characters.
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please create a password.';
                        }

                        if (value.length < 8) {
                          return 'Password must contain at least 8 characters.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    // CONFIRM PASSWORD FIELD

                    const Text(
                      'Confirm Password',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: navy,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 9),

                    _passwordField(
                      hint: 'Confirm your password',
                      obscure: _obscureConfirmPassword,
                      controller: _confirmPasswordController,

                      // Changes confirmation password visibility.
                      toggle: () {
                        setState(() {
                          _obscureConfirmPassword =
                              !_obscureConfirmPassword;
                        });
                      },

                      // Checks whether both passwords match.
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please confirm your password.';
                        }

                        if (value != _passwordController.text) {
                          return 'Passwords do not match.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 25),

                    // ==================================================
                    // CREATE ACCOUNT BUTTON
                    // ==================================================

                    SizedBox(
                      height: 57,
                      child: ElevatedButton(

                        // Prevents repeated submissions while loading.
                        // Calls the registration function when pressed.
                        onPressed: _isLoading ? null : _register,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: navy,
                          foregroundColor: Colors.white,

                          disabledBackgroundColor:
                              navy.withValues(alpha: 0.7),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(19),
                          ),
                        ),

                        // Displays a loading indicator during registration.
                        // Otherwise, displays the Create Account button.
                        child: _isLoading
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Create Account',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 17),
                                  Icon(Icons.arrow_forward_rounded),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 27),

                    // ==================================================
                    // LOGIN NAVIGATION
                    // ==================================================

                    // Provides navigation for existing users.
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          const Text(
                            'Already have an account? ',
                            style: TextStyle(color: grey),
                          ),

                          GestureDetector(
                            onTap: _isLoading
                                ? null
                                : () {
                                    Navigator.pop(context);
                                  },

                            child: const Text(
                              'Log In',
                              style: TextStyle(
                                color: navy,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Displays the application tagline.
                    const Text(
                      'Know Your Rights. Empower Yourself.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: navy,
                        fontStyle: FontStyle.italic,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}