// ============================================================
// KNOW YOUR RIGHTS - LOGIN SCREEN
// ============================================================

// Imports Flutter Material Design widgets.
// Used to create buttons, text fields, forms and screen layouts.
import 'package:flutter/material.dart';

// Imports the authentication service.
// Used to verify the user's email and password against the database.
import '../services/auth_service.dart';

// Imports the registration screen.
// Used to allow new users to create an account.
import 'register_screen.dart';

// Imports the dashboard screen.
// Used to navigate users after successful authentication.
import 'dashboard_screen.dart';

// StatefulWidget is used because the login screen contains
// changing information, such as user input and loading status.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

// Manages the login screen's data and user interactions.
class _LoginScreenState extends State<LoginScreen> {

  // Identifies and manages the login form.
  // Used to validate the email and password fields.
  final _formKey = GlobalKey<FormState>();

  // Stores the email entered by the user.
  final TextEditingController _emailController =
      TextEditingController();

  // Stores the password entered by the user.
  final TextEditingController _passwordController =
      TextEditingController();

  // Controls whether the password is visible or hidden.
  bool _obscurePassword = true;

  // Tracks whether authentication is currently processing.
  // Used to display a loading indicator and prevent repeated submissions.
  bool _isLoading = false;

  // Defines the colour palette used throughout the login screen.
  static const Color cream = Color(0xFFFFF8F0);
  static const Color navy = Color(0xFF183F60);
  static const Color blue = Color(0xFF659BC3);
  static const Color borderBlue = Color(0xFFCAD9E5);
  static const Color grey = Color(0xFF7C858D);
  static const Color white = Color(0xFFFFFDFC);

  // Releases the text controllers when the screen is removed.
  // Prevents unnecessary memory usage.
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Displays a SnackBar message.
  // Used to inform users about authentication errors or other feedback.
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
  // LOGIN AUTHENTICATION
  // ==========================================================

  // Handles the login process by validating the form
  // and checking the user's credentials through AuthService.
  Future<void> _login() async {

    // Checks whether the entered email and password are valid.
    // Stops the login process if the form contains validation errors.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Changes the loading status to true.
    // This displays a loading indicator on the login button.
    setState(() {
      _isLoading = true;
    });

    try {

      // Calls the existing AuthService to authenticate the user.
      // The entered email and password are passed to the backend.
      await AuthService.instance.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      // Checks whether this screen is still active
      // before performing navigation.
      if (!mounted) return;

      // Replaces the login screen with the dashboard.
      // This happens only after successful authentication.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const DashboardScreen(),
        ),
      );

    } catch (e) {

      // Checks whether the screen is still active.
      if (!mounted) return;

      // Displays the authentication error.
      // For example, incorrect email or password.
      _showMessage(e.toString());

    } finally {

      // Resets the loading status after authentication finishes.
      // Ensures the login button becomes available again.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ==========================================================
  // INPUT FIELD DESIGN
  // ==========================================================

  // Creates reusable input field decorations.
  // Keeps the email and password fields visually consistent.
  InputDecoration _fieldDecoration(
    String hint,
    IconData icon,
  ) {
    return InputDecoration(

      // Displays placeholder text inside the input field.
      hintText: hint,

      hintStyle: const TextStyle(
        color: grey,
        fontSize: 14,
      ),

      // Displays an icon at the beginning of the input field.
      prefixIcon: Icon(icon, color: navy),

      // Applies the input field background colour.
      filled: true,
      fillColor: white,

      // Adds internal spacing around the input text.
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 19,
      ),

      // Defines the border when the field is not selected.
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: borderBlue),
      ),

      // Changes the border when the user selects the field.
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(
          color: blue,
          width: 1.7,
        ),
      ),

      // Displays a red border when the input contains an error.
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),

      // Maintains the error border when an invalid field is selected.
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  // ==========================================================
  // LOGIN SCREEN USER INTERFACE
  // ==========================================================

  // Builds and displays the complete login screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // Sets the background colour of the login screen.
      backgroundColor: cream,

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(

            // Limits the screen width for a consistent layout.
            constraints: const BoxConstraints(maxWidth: 430),

            // Allows the screen to scroll on smaller devices.
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 25,
                vertical: 12,
              ),

              // Connects the input fields to the form validation system.
              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    // Provides a back button to return to the previous screen.
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () {
                          Navigator.maybePop(context);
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

                    const SizedBox(height: 12),

                    // Displays the login illustration.
                    Image.asset(
                      'lib/images/login_illustration.png',
                      height: 230,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(height: 5),

                    // Displays the main login heading.
                    const Text(
                      'Welcome Back!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: navy,
                      ),
                    ),

                    const SizedBox(height: 7),

                    // Displays a welcome message below the heading.
                    const Text(
                      'Your journey to awareness continues.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontStyle: FontStyle.italic,
                        color: blue,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Displays the email address label.
                    const Text(
                      'Email Address',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: navy,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 9),

                    // Allows users to enter their registered email address.
                    TextFormField(
                      controller: _emailController,

                      // Opens an email-friendly keyboard.
                      keyboardType: TextInputType.emailAddress,

                      // Applies the reusable email field decoration.
                      decoration: _fieldDecoration(
                        'Enter your email address',
                        Icons.email_outlined,
                      ),

                      // Validates the email address before authentication.
                      validator: (value) {

                        // Checks whether the email field is empty.
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your email address.';
                        }

                        // Checks whether the email follows a valid format.
                        if (!RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        ).hasMatch(value.trim())) {
                          return 'Please enter a valid email.';
                        }

                        // Returns null when the email passes validation.
                        return null;
                      },
                    ),

                    const SizedBox(height: 22),

                    // Displays the password label.
                    const Text(
                      'Password',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: navy,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 9),

                    // Allows users to enter their account password.
                    TextFormField(
                      controller: _passwordController,

                      // Hides password characters for privacy.
                      obscureText: _obscurePassword,

                      // Applies password field decoration.
                      decoration: _fieldDecoration(
                        'Enter your password',
                        Icons.lock_outline_rounded,
                      ).copyWith(

                        // Adds a button to show or hide the password.
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscurePassword =
                                  !_obscurePassword;
                            });
                          },

                          // Changes the icon according to password visibility.
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: navy,
                          ),
                        ),
                      ),

                      // Validates the password field.
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password.';
                        }

                        return null;
                      },
                    ),

                    // Displays the Forgot Password option.
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {

                          // Informs users that password recovery
                          // has not yet been implemented.
                          _showMessage(
                            'Password recovery will be added later.',
                          );
                        },
                        child: const Text(
                          'Forgot Password?',
                          style: TextStyle(
                            color: navy,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // ==================================================
                    // LOGIN BUTTON WITH LOADING INDICATOR
                    // ==================================================

                    SizedBox(
                      height: 57,
                      child: ElevatedButton(

                        // Disables the button while authentication is running.
                        // Calls the login function when the button is pressed.
                        onPressed: _isLoading ? null : _login,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: navy,
                          foregroundColor: Colors.white,

                          // Changes the button colour while disabled.
                          disabledBackgroundColor:
                              navy.withOpacity(0.7),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(19),
                          ),
                        ),

                        // Displays a loading indicator during authentication.
                        // Otherwise, displays the normal login button.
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
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Log In',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 17),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                  ),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ==================================================
                    // REGISTRATION NAVIGATION
                    // ==================================================

                    // Provides a link for users who do not have an account.
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: [

                          const Text(
                            "Don't have an account? ",
                            style: TextStyle(color: grey),
                          ),

                          // Navigates users to the registration screen.
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const RegisterScreen(),
                                ),
                              );
                            },
                            child: const Text(
                              'Create Now',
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

                    // Displays the application's tagline.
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